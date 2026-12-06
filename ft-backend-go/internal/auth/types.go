package auth

import (
	"context"
	"errors"
	"net/http"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// ---- Domain types ----

// User is the subset of the user record the auth module needs.
type User struct {
	ID                int64
	Name              *string
	Email             *string
	Phone             *string
	Password          *string // 修复问题2: nullable; nil 表示未设密码
	HasPwd            bool
	Zone              *string
	ThirdPartyID      *string
	ThirdPartyChannel *int
}

// TokenPair is the access + refresh JWT pair returned by login/register.
type TokenPair struct {
	UserID       string `json:"userid"`
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
}

// ThirdPartyChannel enumerates supported third-party login providers.
type ThirdPartyChannel int

const (
	ChannelFacebook ThirdPartyChannel = 1
	ChannelGoogle   ThirdPartyChannel = 2
)

// ---- Repository interface (filled by sqlc-generated code) ----

// Repository is the storage interface the auth service depends on.
// Implemented by an adapter over sqlc queries; defined here to keep the
// service testable without a DB.
type Repository interface {
	GetUserByPhone(ctx context.Context, fullPhone string) (*User, error)
	GetUserByEmail(ctx context.Context, email string) (*User, error)
	GetUserByThirdParty(ctx context.Context, channel int, thirdPartyID string) (*User, error)
	GetUserByUserID(ctx context.Context, userID int64) (*User, error)
	CreateUser(ctx context.Context, params CreateUserParams) (*User, error)
	UpdateUserPassword(ctx context.Context, userID int64, hashed string) error
	// EmailExists / UserIDExists return true if the value is already taken.
	// 修复问题1/8: check_email / check_user 去重。
	EmailExists(ctx context.Context, email string) (bool, error)
}

// CreateUserParams captures the fields needed to create a user.
type CreateUserParams struct {
	Email             *string
	Phone             *string
	Password          *string
	Zone              *string
	Name              *string
	ThirdPartyID      *string
	ThirdPartyChannel *int
}

// ---- Service interface ----

// Service is the auth business-logic interface.
type Service interface {
	// 修复问题1: 这是唯一的 userID 来源；middleware 调用它注入 ctx。
	VerifyAccessToken(ctx context.Context, token string) (userID string, err error)

	// L2 — 检查去重（无需 access_token）
	CheckEmail(ctx context.Context, email string) (bool, error)
	CheckPhone(ctx context.Context, phone string) (bool, error)
	CheckUser(ctx context.Context, user string) (bool, error)

	// L2 — 注册/登录（无需 access_token）
	RegisterWithEmail(ctx context.Context, email, vcode string) (*TokenPair, error)
	LoginWithVCode(ctx context.Context, email, vcode string) (*TokenPair, error)
	LoginWithPassword(ctx context.Context, userOrEmail, pwd string) (*TokenPair, error)
	LoginWithPhone(ctx context.Context, zone, phone, vcode string) (*TokenPair, error)
	LoginWithThirdParty(ctx context.Context, channel ThirdPartyChannel, accessToken, avt, pid string) (*TokenPair, error)

	// L2 — 密码重置（无需 access_token，需 vcode 校验）
	ResetPassword(ctx context.Context, email, vcode, newPwd string) error

	// L2 — 刷新 token（无需 access_token，需 refresh_token）
	Refresh(ctx context.Context, userID, refreshToken string) (*TokenPair, error)
}

// ---- Errors ----

var (
	// HTTP-ready sentinels for errors that leave the auth service.
	ErrInvalidCredentials = httpserver.ErrUnauthorized
	ErrInvalidVCode       = httpserver.NewAppError(http.StatusBadRequest, "INVALID_VCODE", "invalid verification code", nil)
	ErrEmailExists        = httpserver.NewAppError(http.StatusBadRequest, "EMAIL_EXISTS", "email already registered", nil)
	ErrTokenExpired       = httpserver.ErrUnauthorized
	ErrTokenInvalid       = httpserver.ErrUnauthorized
	// ErrUserNotFound is internal control flow, never returned to clients.
	ErrUserNotFound = errors.New("user not found")
)

// ---- JWT config ----

// JWTConfig holds the secrets and TTLs. Secrets come from env (问题4).
type JWTConfig struct {
	Secret     string        // JWT_SECRET (env)
	AccessTTL  time.Duration // e.g. 2h
	RefreshTTL time.Duration // e.g. 720h
	Issuer     string
}
