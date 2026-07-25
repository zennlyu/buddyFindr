package auth

import (
	"strings"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestJWTManager_IssueAndVerify covers the happy path: a token signed for a
// given userID round-trips through VerifyAccessToken returning the same userID.
//
// 修复 PROJECT_REVIEW.md 问题1、18: 验证 JWT 真实携带并解析 userID（绝非硬编码 1），
// 并为 JwtUtil 补单元测试（旧后端零测试）。
func TestJWTManager_IssueAndVerify(t *testing.T) {
	m := NewJWTManager(JWTConfig{
		Secret:     "test-secret-key-with-enough-length-for-hmac-sha256",
		AccessTTL:  2 * time.Hour,
		RefreshTTL: 720 * time.Hour,
		Issuer:     "furtrax-test",
	})

	const userID = "1469249563566018560"
	tok, err := m.IssueAccessToken(userID)
	require.NoError(t, err)
	require.NotEmpty(t, tok)

	// The userID must actually be encoded (not hardcoded to "1").
	parsed, err := m.VerifyAccessToken(tok)
	require.NoError(t, err)
	assert.Equal(t, userID, parsed, "VerifyAccessToken must return the real userID, never hardcoded 1")
	assert.NotEqual(t, "1", parsed, "must not regress to hardcoded userID=1")
}

// TestJWTManager_RejectsEmptyUserID ensures we never issue a token with no userID.
func TestJWTManager_RejectsEmptyUserID(t *testing.T) {
	m := NewJWTManager(JWTConfig{
		Secret:     "test-secret-key-with-enough-length-for-hmac-sha256",
		AccessTTL:  time.Hour,
		RefreshTTL: 24 * time.Hour,
		Issuer:     "furtrax-test",
	})
	_, err := m.IssueAccessToken("")
	require.Error(t, err)
}

// TestJWTManager_RejectsTamperedToken verifies a token with a modified payload
// is rejected (signature integrity).
func TestJWTManager_RejectsTamperedToken(t *testing.T) {
	secret := "test-secret-key-with-enough-length-for-hmac-sha256"
	m := NewJWTManager(JWTConfig{
		Secret: secret, AccessTTL: time.Hour, RefreshTTL: 24 * time.Hour, Issuer: "furtrax-test",
	})
	tok, err := m.IssueAccessToken("42")
	require.NoError(t, err)

	// Tamper: flip a char in the payload section.
	parts := strings.SplitN(tok, ".", 3)
	require.Len(t, parts, 3)
	parts[1] = parts[1] + "x"
	tampered := parts[0] + "." + parts[1] + "." + parts[2]

	_, err = m.VerifyAccessToken(tampered)
	require.Error(t, err, "tampered token must be rejected")
}

// TestJWTManager_ExpiredToken ensures an expired token returns ErrTokenExpired.
func TestJWTManager_ExpiredToken(t *testing.T) {
	m := NewJWTManager(JWTConfig{
		Secret:     "test-secret-key-with-enough-length-for-hmac-sha256",
		AccessTTL:  -1 * time.Second, // already expired
		RefreshTTL: 24 * time.Hour,
		Issuer:     "furtrax-test",
	})
	tok, err := m.IssueAccessToken("99")
	require.NoError(t, err)

	_, err = m.VerifyAccessToken(tok)
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrTokenExpired)
}

// TestJWTManager_DifferentSecrets ensures a token signed with one secret is
// rejected when verified with another (prevents key confusion).
func TestJWTManager_DifferentSecrets(t *testing.T) {
	m1 := NewJWTManager(JWTConfig{
		Secret:    "secret-one-with-enough-length-for-hmac-sha256-aaa",
		AccessTTL: time.Hour, RefreshTTL: 24 * time.Hour, Issuer: "furtrax-test",
	})
	m2 := NewJWTManager(JWTConfig{
		Secret:    "secret-two-with-enough-length-for-hmac-sha256-bbb",
		AccessTTL: time.Hour, RefreshTTL: 24 * time.Hour, Issuer: "furtrax-test",
	})
	tok, err := m1.IssueAccessToken("7")
	require.NoError(t, err)

	_, err = m2.VerifyAccessToken(tok)
	require.Error(t, err, "token signed with a different secret must be rejected")
}

// TestJWTManager_RefreshTokenRoundTrip ensures refresh tokens verify correctly.
func TestJWTManager_RefreshTokenRoundTrip(t *testing.T) {
	m := NewJWTManager(JWTConfig{
		Secret:     "test-secret-key-with-enough-length-for-hmac-sha256",
		AccessTTL:  time.Hour,
		RefreshTTL: 720 * time.Hour,
		Issuer:     "furtrax-test",
	})
	const userID = "555"
	tok, err := m.IssueRefreshToken(userID)
	require.NoError(t, err)

	parsed, err := m.VerifyRefreshToken(tok)
	require.NoError(t, err)
	assert.Equal(t, userID, parsed)
}
