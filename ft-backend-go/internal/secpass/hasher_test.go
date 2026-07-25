package secpass

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestHasher_HashAndVerify: a hashed password verifies against the original.
// 修复 PROJECT_REVIEW.md: bcrypt 哈希 + 校验。
func TestHasher_HashAndVerify(t *testing.T) {
	h := New()
	const pwd = "correct horse battery staple"
	hashed, err := h.Hash(pwd)
	require.NoError(t, err)
	require.NotEmpty(t, hashed)
	assert.NotEqual(t, pwd, hashed)
	require.NoError(t, h.Verify(hashed, pwd))
}

// TestHasher_RejectsWrong.
func TestHasher_RejectsWrong(t *testing.T) {
	h := New()
	hashed, _ := h.Hash("right")
	err := h.Verify(hashed, "wrong")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrMismatch)
}

// TestHasher_EmptyRejected: empty plaintext or hash never verify.
func TestHasher_EmptyRejected(t *testing.T) {
	h := New()
	_, err := h.Hash("")
	require.Error(t, err)
	require.ErrorIs(t, h.Verify("", "x"), ErrMismatch)
	require.ErrorIs(t, h.Verify("x", ""), ErrMismatch)
}

// TestHasher_SaltsDiffer: two hashes of the same password differ.
func TestHasher_SaltsDiffer(t *testing.T) {
	h := New()
	h1, _ := h.Hash("same")
	h2, _ := h.Hash("same")
	assert.NotEqual(t, h1, h2)
	require.NoError(t, h.Verify(h1, "same"))
	require.NoError(t, h.Verify(h2, "same"))
}
