package auth

import (
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

// jwtClaims is the private claims struct. userID is the ONLY identity
// carried in the token — never hardcoded (修复问题1). A random jti makes each
// issued token unique even when generated in the same second (refresh-token
// rotation produces a distinct token string).
type jwtClaims struct {
	UserID string `json:"userid"`
	jwt.RegisteredClaims
}

// JWTManager signs and verifies access/refresh tokens.
type JWTManager struct {
	secret     []byte
	accessTTL  time.Duration
	refreshTTL time.Duration
	issuer     string
}

// NewJWTManager constructs a manager. secret MUST come from env (问题4).
func NewJWTManager(cfg JWTConfig) *JWTManager {
	return &JWTManager{
		secret:     []byte(cfg.Secret),
		accessTTL:  cfg.AccessTTL,
		refreshTTL: cfg.RefreshTTL,
		issuer:     cfg.Issuer,
	}
}

// newJTI returns a 16-byte random hex string used as the JWT ID. This ensures
// each issued token is unique (refresh rotation yields a distinct token).
func newJTI() string {
	b := make([]byte, 16)
	if _, err := rand.Read(b); err != nil {
		// rand.Read failing is catastrophic; fall back to time-based entropy.
		return fmt.Sprintf("%x", time.Now().UnixNano())
	}
	return hex.EncodeToString(b)
}

// IssueAccessToken signs a short-lived access token for userID.
func (m *JWTManager) IssueAccessToken(userID string) (string, error) {
	if userID == "" {
		return "", errors.New("userID must not be empty")
	}
	now := time.Now()
	claims := jwtClaims{
		UserID: userID,
		RegisteredClaims: jwt.RegisteredClaims{
			ID:        newJTI(),
			Issuer:    m.issuer,
			Subject:   userID,
			IssuedAt:  jwt.NewNumericDate(now),
			ExpiresAt: jwt.NewNumericDate(now.Add(m.accessTTL)),
			NotBefore: jwt.NewNumericDate(now),
		},
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return token.SignedString(m.secret)
}

// IssueRefreshToken signs a long-lived refresh token for userID.
func (m *JWTManager) IssueRefreshToken(userID string) (string, error) {
	if userID == "" {
		return "", errors.New("userID must not be empty")
	}
	now := time.Now()
	claims := jwtClaims{
		UserID: userID,
		RegisteredClaims: jwt.RegisteredClaims{
			ID:        newJTI(),
			Issuer:    m.issuer,
			Subject:   userID,
			IssuedAt:  jwt.NewNumericDate(now),
			ExpiresAt: jwt.NewNumericDate(now.Add(m.refreshTTL)),
			NotBefore: jwt.NewNumericDate(now),
		},
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return token.SignedString(m.secret)
}

// VerifyAccessToken validates an access JWT and returns the embedded userID.
// 修复问题1: 这是真实 userID 的唯一来源；handler 不再硬编码 1。
func (m *JWTManager) VerifyAccessToken(tokenStr string) (string, error) {
	return m.parse(tokenStr)
}

// VerifyRefreshToken validates a refresh JWT and returns the embedded userID.
func (m *JWTManager) VerifyRefreshToken(tokenStr string) (string, error) {
	return m.parse(tokenStr)
}

func (m *JWTManager) parse(tokenStr string) (string, error) {
	if tokenStr == "" {
		return "", ErrTokenInvalid
	}
	claims := &jwtClaims{}
	token, err := jwt.ParseWithClaims(tokenStr, claims, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method: %v", t.Header["alg"])
		}
		return m.secret, nil
	})
	if err != nil {
		if errors.Is(err, jwt.ErrTokenExpired) {
			return "", ErrTokenExpired
		}
		return "", ErrTokenInvalid
	}
	if !token.Valid {
		return "", ErrTokenInvalid
	}
	if claims.UserID == "" {
		return "", ErrTokenInvalid
	}
	return claims.UserID, nil
}
