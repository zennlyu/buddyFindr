// Package secpass provides shared password hashing utilities used across the
// auth and user modules.
//
// 修复 PROJECT_REVIEW.md: 密码使用 bcrypt 哈希存储，绝不明文。
// - register / reset_user_pwd 时 Hash
// - login / change password 时 Verify
package secpass

import (
	"fmt"

	"golang.org/x/crypto/bcrypt"
)

// Hasher hashes and verifies passwords using bcrypt.
type Hasher interface {
	Hash(plaintext string) (string, error)
	Verify(hashed, plaintext string) error
}

// bcryptHasher is the production Hasher.
type bcryptHasher struct{}

// New returns a bcrypt-backed Hasher.
func New() Hasher {
	return &bcryptHasher{}
}

// Hash returns a bcrypt hash of the plaintext password.
func (bcryptHasher) Hash(plaintext string) (string, error) {
	if plaintext == "" {
		return "", fmt.Errorf("password must not be empty")
	}
	b, err := bcrypt.GenerateFromPassword([]byte(plaintext), bcrypt.DefaultCost)
	if err != nil {
		return "", fmt.Errorf("bcrypt hash: %w", err)
	}
	return string(b), nil
}

// Verify returns nil if plaintext matches the bcrypt hash. It does NOT
// distinguish "wrong password" from "malformed hash" — callers should treat
// any non-nil error as authentication failure.
func (bcryptHasher) Verify(hashed, plaintext string) error {
	if hashed == "" || plaintext == "" {
		return ErrMismatch
	}
	if err := bcrypt.CompareHashAndPassword([]byte(hashed), []byte(plaintext)); err != nil {
		return ErrMismatch
	}
	return nil
}
