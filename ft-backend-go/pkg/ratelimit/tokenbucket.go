// Package ratelimit implements a Redis-backed token-bucket / fixed-window
// rate limiter.
//
// 修复 PROJECT_REVIEW.md 问题6: 验证码端点无频率限制，导致短信轰炸 + 费用耗尽。
// 建议规则（在 internal/sms 中按场景配置）：
//   - 同一手机号/邮箱：60s 内只能发 1 次
//   - 同一手机号/邮箱：每天上限 10 次
//   - 同一 IP：每天上限 100 次
package ratelimit

import (
	"context"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

// TokenBucket is a fixed-window Redis limiter. Each (key, window) pair is a
// counter; the first request in a window sets a TTL equal to the window.
// This is simpler than a sliding window and good enough for vcode throttling.
type TokenBucket struct {
	rdb *redis.Client
}

// New returns a Redis-backed limiter.
func New(rdb *redis.Client) *TokenBucket {
	return &TokenBucket{rdb: rdb}
}

// Allow returns true if the request under (key, window) is within limit.
// It increments a Redis counter with the window as TTL.
func (tb *TokenBucket) Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error) {
	if tb == nil || tb.rdb == nil {
		// No Redis configured → fail open (caller logs).
		return true, nil
	}
	redisKey := fmt.Sprintf("rl:%s", key)

	// INCR with EXPIRE on first increment (atomic via pipeline).
	pipe := tb.rdb.TxPipeline()
	incr := pipe.Incr(ctx, redisKey)
	pipe.Expire(ctx, redisKey, window)
	if _, err := pipe.Exec(ctx); err != nil {
		return true, err // fail open
	}
	return incr.Val() <= int64(limit), nil
}

// Reset clears the counter for key (used after a successful login).
func (tb *TokenBucket) Reset(ctx context.Context, key string) error {
	if tb == nil || tb.rdb == nil {
		return nil
	}
	return tb.rdb.Del(ctx, "rl:"+key).Err()
}

// SMSRateLimits bundles the throttling rules for verification codes.
// 修复问题6: 同号 60s/1 次、日 10 次、同 IP 日 100 次。
type SMSRateLimits struct {
	PerTargetCooldown time.Duration // e.g. 60s
	PerTargetDaily    int           // e.g. 10
	PerIPDaily        int           // e.g. 100
}
