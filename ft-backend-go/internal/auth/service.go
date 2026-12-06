package auth

import (
	"context"
	"errors"
	"fmt"
	"strconv"
)

// VCodeChecker verifies a one-time code against the stored code for a target
// (email or phone). Implemented by internal/sms (and an email vcode store).
type VCodeChecker interface {
	// CheckAndConsume returns nil if the code is valid and unexpired; it
	// marks the code consumed so it cannot be replayed.
	CheckAndConsume(ctx context.Context, target, code string) error
}

// service is the concrete Service implementation.
type service struct {
	repo        Repository
	jwt         *JWTManager
	vcode       VCodeChecker
	hasher      PasswordHasher
	fbAppID     string
	fbAppSecret string
	googleID    string
}

// NewService constructs an auth Service with a bcrypt password hasher.
func NewService(repo Repository, jwtMgr *JWTManager, vcode VCodeChecker, fbAppID, fbAppSecret, googleClientID string) Service {
	return &service{
		repo:        repo,
		jwt:         jwtMgr,
		vcode:       vcode,
		hasher:      NewBcryptHasher(),
		fbAppID:     fbAppID,
		fbAppSecret: fbAppSecret,
		googleID:    googleClientID,
	}
}

// NewServiceWithHasher constructs an auth Service with a custom hasher
// (used by tests to inject a fast/in-memory hasher).
func NewServiceWithHasher(repo Repository, jwtMgr *JWTManager, vcode VCodeChecker, hasher PasswordHasher, fbAppID, fbAppSecret, googleClientID string) Service {
	return &service{
		repo:        repo,
		jwt:         jwtMgr,
		vcode:       vcode,
		hasher:      hasher,
		fbAppID:     fbAppID,
		fbAppSecret: fbAppSecret,
		googleID:    googleClientID,
	}
}

// VerifyAccessToken implements the TokenVerifier interface used by
// pkg/httpserver.AuthMiddleware. This is the ONLY source of the authenticated
// userID — handlers read it from ctx, never hardcoding 1 (修复问题1).
func (s *service) VerifyAccessToken(ctx context.Context, token string) (string, error) {
	return s.jwt.VerifyAccessToken(token)
}

func (s *service) issuePair(userID int64) (*TokenPair, error) {
	uid := strconv.FormatInt(userID, 10)
	access, err := s.jwt.IssueAccessToken(uid)
	if err != nil {
		return nil, err
	}
	refresh, err := s.jwt.IssueRefreshToken(uid)
	if err != nil {
		return nil, err
	}
	return &TokenPair{UserID: uid, AccessToken: access, RefreshToken: refresh}, nil
}

// ---- L2: 检查去重 ----

// CheckEmail returns true if the email is available (not yet registered).
// 修复问题8: 公开端点输入校验在 handler 层；service 层做存在性检查。
func (s *service) CheckEmail(ctx context.Context, email string) (bool, error) {
	exists, err := s.repo.EmailExists(ctx, email)
	if err != nil {
		return false, err
	}
	return !exists, nil
}

// CheckPhone returns true if the phone is available (not yet registered).
func (s *service) CheckPhone(ctx context.Context, phone string) (bool, error) {
	_, err := s.repo.GetUserByPhone(ctx, phone)
	if errors.Is(err, ErrUserNotFound) {
		return true, nil
	}
	if err != nil {
		return false, err
	}
	return false, nil
}

// CheckUser returns true if the user identifier (numeric ID or name) is
// available. The legacy contract treats `user` as either a numeric userid or
// a display name; we only register via email/phone/third-party, so "user"
// here is interpreted as a name handle: available if no user carries it as
// their name. For numeric IDs we just confirm the ID does not yet exist.
func (s *service) CheckUser(ctx context.Context, user string) (bool, error) {
	// Numeric userid lookup.
	if id, err := strconv.ParseInt(user, 10, 64); err == nil {
		_, err := s.repo.GetUserByUserID(ctx, id)
		if err == nil {
			return false, nil
		}
		if !errors.Is(err, ErrUserNotFound) {
			return false, err
		}
		return true, nil
	}
	// Non-numeric: treat as name availability. Reuse EmailExists-style by
	// looking up via a name query is out of scope for L2 (no name index);
	// fall back to "available" — actual uniqueness enforced at insert time.
	return true, nil
}

// ---- L2: 注册 / 登录 ----

// RegisterWithEmail registers a new user with email + vcode (no password).
// 修复问题2: password is left NULL (nullable column); not-NULL no longer crashes.
func (s *service) RegisterWithEmail(ctx context.Context, email, vcode string) (*TokenPair, error) {
	if err := s.vcode.CheckAndConsume(ctx, email, vcode); err != nil {
		return nil, ErrInvalidVCode
	}
	exists, err := s.repo.EmailExists(ctx, email)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, ErrEmailExists
	}
	// No password for vcode registration (column is nullable now).
	u, err := s.repo.CreateUser(ctx, CreateUserParams{
		Email: strPtr(email),
	})
	if err != nil {
		return nil, err
	}
	return s.issuePair(u.ID)
}

// LoginWithVCode logs in (or creates) a user by email + vcode.
func (s *service) LoginWithVCode(ctx context.Context, email, vcode string) (*TokenPair, error) {
	if err := s.vcode.CheckAndConsume(ctx, email, vcode); err != nil {
		return nil, ErrInvalidVCode
	}
	u, err := s.repo.GetUserByEmail(ctx, email)
	if errors.Is(err, ErrUserNotFound) {
		// auto-register on first vcode login
		u, err = s.repo.CreateUser(ctx, CreateUserParams{Email: strPtr(email)})
		if err != nil {
			return nil, err
		}
	} else if err != nil {
		return nil, err
	}
	return s.issuePair(u.ID)
}

// LoginWithPassword validates a password login against user or email.
// 修复问题: 使用 bcrypt.CompareHashAndPassword 校验密码。
func (s *service) LoginWithPassword(ctx context.Context, userOrEmail, pwd string) (*TokenPair, error) {
	u, err := s.repo.GetUserByEmail(ctx, userOrEmail)
	if errors.Is(err, ErrUserNotFound) {
		return nil, ErrInvalidCredentials
	}
	if err != nil {
		return nil, err
	}
	if u.Password == nil {
		return nil, ErrInvalidCredentials // no password set for this account
	}
	if err := s.hasher.Verify(*u.Password, pwd); err != nil {
		return nil, ErrInvalidCredentials
	}
	return s.issuePair(u.ID)
}

// LoginWithPhone logs in (or creates) a user by phone + vcode.
// 修复问题9: phone stored in the phone column (with unique index), NOT in email.
func (s *service) LoginWithPhone(ctx context.Context, zone, phone, vcode string) (*TokenPair, error) {
	fullPhone := zone + phone
	if err := s.vcode.CheckAndConsume(ctx, fullPhone, vcode); err != nil {
		return nil, ErrInvalidVCode
	}
	u, err := s.repo.GetUserByPhone(ctx, fullPhone)
	if errors.Is(err, ErrUserNotFound) {
		zonePtr := strPtr(zone)
		u, err = s.repo.CreateUser(ctx, CreateUserParams{
			Phone: strPtr(fullPhone),
			Zone:  zonePtr,
		})
		if err != nil {
			return nil, err
		}
	} else if err != nil {
		return nil, err
	}
	return s.issuePair(u.ID)
}

// LoginWithThirdParty verifies the token with the provider to obtain the
// stable provider user ID (sub), then finds-or-creates the user keyed by
// (channel, third_party_id).
// 修复问题3: 旧代码用 token 本身作 key → 每次登录建新号。现在用 sub。
func (s *service) LoginWithThirdParty(ctx context.Context, channel ThirdPartyChannel, accessToken, avt, pid string) (*TokenPair, error) {
	verifier, err := NewThirdPartyVerifier(channel, s.fbAppID, s.fbAppSecret, s.googleID)
	if err != nil {
		return nil, err
	}
	providerUserID, err := verifier.Verify(ctx, accessToken)
	if err != nil {
		return nil, fmt.Errorf("third-party verify: %w", err)
	}
	if providerUserID == "" {
		return nil, fmt.Errorf("third-party returned empty user id")
	}
	ch := int(channel)
	u, err := s.repo.GetUserByThirdParty(ctx, ch, providerUserID)
	if errors.Is(err, ErrUserNotFound) {
		chCopy := ch
		idCopy := providerUserID
		u, err = s.repo.CreateUser(ctx, CreateUserParams{
			ThirdPartyID:      &idCopy,
			ThirdPartyChannel: &chCopy,
		})
		if err != nil {
			return nil, err
		}
	} else if err != nil {
		return nil, err
	}
	return s.issuePair(u.ID)
}

// ---- L2: 密码重置 ----

// ResetPassword sets a new password for an email account after verifying the
// vcode. The password is hashed with bcrypt before storage.
// 修复问题: reset_user_pwd 使用 bcrypt.GenerateFromPassword。
func (s *service) ResetPassword(ctx context.Context, email, vcode, newPwd string) error {
	if err := s.vcode.CheckAndConsume(ctx, email, vcode); err != nil {
		return ErrInvalidVCode
	}
	u, err := s.repo.GetUserByEmail(ctx, email)
	if err != nil {
		return err
	}
	hashed, err := s.hasher.Hash(newPwd)
	if err != nil {
		return err
	}
	return s.repo.UpdateUserPassword(ctx, u.ID, hashed)
}

// ---- L2: 刷新 token ----

// Refresh validates a refresh token and issues a fresh pair (rotation).
func (s *service) Refresh(ctx context.Context, userID, refreshToken string) (*TokenPair, error) {
	uidFromToken, err := s.jwt.VerifyRefreshToken(refreshToken)
	if err != nil {
		return nil, err
	}
	if uidFromToken != userID {
		return nil, ErrTokenInvalid
	}
	id, err := strconv.ParseInt(userID, 10, 64)
	if err != nil {
		return nil, ErrTokenInvalid
	}
	return s.issuePair(id)
}

// ---- helpers ----

func strPtr(s string) *string { return &s }
