package auth

import (
	"github.com/FurTrax/ft-backend-go/internal/secpass"
)

// PasswordHasher hashes and verifies passwords.
// 修复 PROJECT_REVIEW.md: 密码 bcrypt 哈希 + 校验。
// register / reset_user_pwd 时 Hash；login / change password 时 Verify。
type PasswordHasher interface {
	Hash(plaintext string) (string, error)
	Verify(hashed, plaintext string) error
}

// bcryptHasher adapts secpass.Hasher to the auth.PasswordHasher interface.
// It maps secpass.ErrMismatch to auth.ErrInvalidCredentials so callers can
// use errors.Is against the auth sentinel.
type bcryptHasher struct {
	inner secpass.Hasher
}

// NewBcryptHasher returns a bcrypt-backed PasswordHasher.
func NewBcryptHasher() PasswordHasher {
	return &bcryptHasher{inner: secpass.New()}
}

// Hash returns a bcrypt hash of the plaintext password.
func (h *bcryptHasher) Hash(plaintext string) (string, error) {
	return h.inner.Hash(plaintext)
}

// Verify returns nil if plaintext matches the bcrypt hash; any failure is
// reported as ErrInvalidCredentials (so callers see a single authz error).
func (h *bcryptHasher) Verify(hashed, plaintext string) error {
	if err := h.inner.Verify(hashed, plaintext); err != nil {
		return ErrInvalidCredentials
	}
	return nil
}
