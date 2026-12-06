// Package sms implements Aliyun SMS sending with Redis-backed rate limiting
// and verification-code generation/storage.
//
// 修复 PROJECT_REVIEW.md 问题6: 验证码端点无频率限制，导致短信轰炸 + 费用耗尽。
// 限流规则（可配置）：
//   - 同一手机号/邮箱：60s 内只能发 1 次   (PerTargetCooldown)
//   - 同一手机号/邮箱：每天上限 10 次      (PerTargetDaily)
//   - 同一 IP：每天上限 100 次             (PerIPDaily)
package sms

import (
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"math/big"
	"net/http"
	"net/mail"
	"strings"
	"time"

	"github.com/redis/go-redis/v9"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"log/slog"
)

// AliyunConfig holds the Aliyun SMS credentials (from env; 问题4).
type AliyunConfig struct {
	AccessKeyID     string
	AccessKeySecret string
	SignName        string
	TemplateCode    string
}

// Limiter is the rate-limit interface (pkg/ratelimit.TokenBucket satisfies it).
type Limiter interface {
	Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error)
}

// RateLimits bundles the throttling rules. 修复问题6.
type RateLimits struct {
	PerTargetCooldown time.Duration // e.g. 60s
	PerTargetDaily    int           // e.g. 10
	PerIPDaily        int           // e.g. 100
}

// Sender abstracts the SMS provider (Aliyun by default).
type Sender interface {
	Send(ctx context.Context, fullPhone, code string) error
}

// EmailSender abstracts the email provider used to deliver email vcodes.
// The auth/vcode/* endpoints target an email rather than a phone, so the
// sms service dispatches to EmailSender when the target is an email address.
type EmailSender interface {
	Send(ctx context.Context, to, code string) error
}

// CodeStore stores and verifies vcodes with TTLs.
type CodeStore interface {
	// Store saves a code for target with a TTL.
	Store(ctx context.Context, target, code string, ttl time.Duration) error
	// CheckAndConsume validates the code and marks it consumed (no replay).
	CheckAndConsume(ctx context.Context, target, code string) error
}

// Service is the SMS business-logic interface.
type Service interface {
	// SendVCode sends a verification code with rate limiting (问题6).
	// target = full phone (zone+phone) or email; ip = client IP for IP throttling.
	// The service auto-detects email targets and dispatches via EmailSender.
	SendVCode(ctx context.Context, target, ip string) error
	// CheckAndConsume delegates to the code store (implements auth.VCodeChecker).
	CheckAndConsume(ctx context.Context, target, code string) error
}

// service implements Service.
type service struct {
	smsSender   Sender
	emailSender EmailSender
	codes       CodeStore
	limiter     Limiter
	limits      RateLimits
	codeTTL     time.Duration
	codeLen     int
	logger      *slog.Logger
}

// NewService constructs an SMS Service with an SMS sender. Email targets will
// fail (no EmailSender) — use NewServiceWithEmail for full support.
func NewService(sender Sender, codes CodeStore, limiter Limiter, limits RateLimits, logger *slog.Logger) Service {
	return &service{
		smsSender: sender,
		codes:     codes,
		limiter:   limiter,
		limits:    limits,
		codeTTL:   5 * time.Minute,
		codeLen:   6,
		logger:    logger,
	}
}

// NewServiceWithEmail constructs a Service that can deliver codes to both
// phone (via Sender) and email (via EmailSender).
func NewServiceWithEmail(sender Sender, emailSender EmailSender, codes CodeStore, limiter Limiter, limits RateLimits, logger *slog.Logger) Service {
	return &service{
		smsSender:   sender,
		emailSender: emailSender,
		codes:       codes,
		limiter:     limiter,
		limits:      limits,
		codeTTL:     5 * time.Minute,
		codeLen:     6,
		logger:      logger,
	}
}

// SendVCode generates a 6-digit code, enforces all three rate limits, stores
// the code (Redis, 5min TTL), and dispatches via SMS or email depending on the
// target shape.
// 修复问题6: 同号 60s/1 次、日 10 次、同 IP 日 100 次.
func (s *service) SendVCode(ctx context.Context, target, ip string) error {
	if target == "" {
		return ErrInvalidTarget
	}
	// 1) Cooldown: same target 60s window, limit 1.
	if ok, err := s.limiter.Allow(ctx, "vcode:cd:"+target, 1, s.limits.PerTargetCooldown); err != nil {
		s.logger.Warn("rate limiter error (cooldown)", slog.Any("err", err))
	} else if !ok {
		return ErrCooldown
	}
	// 2) Daily per-target cap.
	if ok, err := s.limiter.Allow(ctx, "vcode:daily:"+target, s.limits.PerTargetDaily, 24*time.Hour); err != nil {
		s.logger.Warn("rate limiter error (daily target)", slog.Any("err", err))
	} else if !ok {
		return ErrDailyLimit
	}
	// 3) Daily per-IP cap.
	if ip != "" {
		if ok, err := s.limiter.Allow(ctx, "vcode:ip:"+ip, s.limits.PerIPDaily, 24*time.Hour); err != nil {
			s.logger.Warn("rate limiter error (daily ip)", slog.Any("err", err))
		} else if !ok {
			return ErrIPLimit
		}
	}

	code, err := generateCode(s.codeLen)
	if err != nil {
		return err
	}
	if err := s.codes.Store(ctx, target, code, s.codeTTL); err != nil {
		return err
	}

	// Dispatch by target shape: email vs phone.
	if isEmail(target) {
		if s.emailSender == nil {
			return ErrEmailSenderMissing
		}
		if err := s.emailSender.Send(ctx, target, code); err != nil {
			return err
		}
		return nil
	}
	if s.smsSender == nil {
		return ErrSMSSenderMissing
	}
	if err := s.smsSender.Send(ctx, target, code); err != nil {
		return err
	}
	return nil
}

// CheckAndConsume validates the code against the store (implements auth.VCodeChecker).
func (s *service) CheckAndConsume(ctx context.Context, target, code string) error {
	return s.codes.CheckAndConsume(ctx, target, code)
}

// generateCode returns a random n-digit numeric code (zero-padded).
func generateCode(n int) (string, error) {
	if n <= 0 {
		return "", errors.New("code length must be positive")
	}
	max := new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(n)), nil)
	num, err := rand.Int(rand.Reader, max)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%0*d", n, num), nil
}

// isEmail reports whether target looks like an email address.
func isEmail(target string) bool {
	if target == "" {
		return false
	}
	if !strings.Contains(target, "@") {
		return false
	}
	_, err := mail.ParseAddress(target)
	return err == nil
}

// RedisCodeStore implements CodeStore over Redis. Keys are namespaced as
// vcode:{target} with a 5-minute TTL.
type RedisCodeStore struct {
	rdb *redis.Client
}

// NewRedisCodeStore returns a Redis-backed code store.
func NewRedisCodeStore(rdb *redis.Client) *RedisCodeStore {
	return &RedisCodeStore{rdb: rdb}
}

func (s *RedisCodeStore) Store(ctx context.Context, target, code string, ttl time.Duration) error {
	return s.rdb.Set(ctx, "vcode:"+target, code, ttl).Err()
}

func (s *RedisCodeStore) CheckAndConsume(ctx context.Context, target, code string) error {
	stored, err := s.rdb.Get(ctx, "vcode:"+target).Result()
	if err != nil {
		return ErrInvalidVCode
	}
	if stored != code {
		return ErrInvalidVCode
	}
	// Consume: delete so it cannot be replayed.
	_ = s.rdb.Del(ctx, "vcode:"+target).Err()
	return nil
}

// Errors. HTTP-ready sentinels: the handler no longer guesses 429 for every
// failure (a missing email sender used to surface as rate limiting).
var (
	ErrCooldown      = httpserver.NewAppError(http.StatusTooManyRequests, "RATE_LIMITED", "verification code sent too recently; wait 60s", nil)
	ErrDailyLimit    = httpserver.NewAppError(http.StatusTooManyRequests, "RATE_LIMITED", "daily verification code limit reached for this target", nil)
	ErrIPLimit       = httpserver.NewAppError(http.StatusTooManyRequests, "RATE_LIMITED", "daily verification code limit reached for this IP", nil)
	ErrInvalidVCode  = httpserver.NewAppError(http.StatusBadRequest, "INVALID_VCODE", "invalid verification code", nil)
	ErrInvalidTarget = httpserver.NewAppError(
		http.StatusBadRequest, "INVALID_TARGET", "invalid verification code target", nil)
	ErrEmailSenderMissing = httpserver.NewAppError(
		http.StatusServiceUnavailable, "EMAIL_UNAVAILABLE", "email delivery is not configured", nil)
	ErrSMSSenderMissing = httpserver.NewAppError(
		http.StatusServiceUnavailable, "SMS_UNAVAILABLE", "sms delivery is not configured", nil)
)
