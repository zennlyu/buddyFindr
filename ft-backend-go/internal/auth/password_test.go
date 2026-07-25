package auth

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestBcryptHasher_HashAndVerify covers the happy path: a hashed password
// verifies successfully against the original plaintext.
// 修复 PROJECT_REVIEW.md: 密码 bcrypt 哈希 + 校验。
func TestBcryptHasher_HashAndVerify(t *testing.T) {
	h := NewBcryptHasher()

	const pwd = "correct horse battery staple"
	hashed, err := h.Hash(pwd)
	require.NoError(t, err)
	require.NotEmpty(t, hashed)
	assert.NotEqual(t, pwd, hashed, "hash must not equal plaintext")

	// Correct password verifies.
	require.NoError(t, h.Verify(hashed, pwd))
}

// TestBcryptHasher_RejectsWrongPassword ensures a wrong password fails.
func TestBcryptHasher_RejectsWrongPassword(t *testing.T) {
	h := NewBcryptHasher()
	hashed, err := h.Hash("secret-right")
	require.NoError(t, err)

	err = h.Verify(hashed, "secret-wrong")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidCredentials)
}

// TestBcryptHasher_RejectsEmpty ensures empty passwords/hashes never verify.
func TestBcryptHasher_RejectsEmpty(t *testing.T) {
	h := NewBcryptHasher()
	_, err := h.Hash("")
	require.Error(t, err)

	require.ErrorIs(t, h.Verify("", "x"), ErrInvalidCredentials)
	require.ErrorIs(t, h.Verify("x", ""), ErrInvalidCredentials)
}

// TestBcryptHasher_Salts ensures two hashes of the same password differ
// (bcrypt uses a random salt per hash).
func TestBcryptHasher_Salts(t *testing.T) {
	h := NewBcryptHasher()
	const pwd = "same-password"
	h1, _ := h.Hash(pwd)
	h2, _ := h.Hash(pwd)
	assert.NotEqual(t, h1, h2, "each hash must use a fresh salt")
	// Both still verify.
	require.NoError(t, h.Verify(h1, pwd))
	require.NoError(t, h.Verify(h2, pwd))
}
