package auth

import (
	"context"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory Repository for auth service tests.
type fakeRepo struct {
	users      map[int64]*User // by id
	byEmail    map[string]int64
	byPhone    map[string]int64
	byThird    map[string]int64 // key = channel:sub
	nextID     int64
	pwdUpdates map[int64]string
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		users:      map[int64]*User{},
		byEmail:    map[string]int64{},
		byPhone:    map[string]int64{},
		byThird:    map[string]int64{},
		nextID:     100,
		pwdUpdates: map[int64]string{},
	}
}

func (r *fakeRepo) GetUserByPhone(_ context.Context, fullPhone string) (*User, error) {
	id, ok := r.byPhone[fullPhone]
	if !ok {
		return nil, ErrUserNotFound
	}
	return r.users[id], nil
}
func (r *fakeRepo) GetUserByEmail(_ context.Context, email string) (*User, error) {
	id, ok := r.byEmail[email]
	if !ok {
		return nil, ErrUserNotFound
	}
	return r.users[id], nil
}
func (r *fakeRepo) GetUserByThirdParty(_ context.Context, channel int, sub string) (*User, error) {
	id, ok := r.byThird[key(channel, sub)]
	if !ok {
		return nil, ErrUserNotFound
	}
	return r.users[id], nil
}
func (r *fakeRepo) GetUserByUserID(_ context.Context, id int64) (*User, error) {
	u, ok := r.users[id]
	if !ok {
		return nil, ErrUserNotFound
	}
	return u, nil
}
func (r *fakeRepo) EmailExists(_ context.Context, email string) (bool, error) {
	_, ok := r.byEmail[email]
	return ok, nil
}
func (r *fakeRepo) CreateUser(_ context.Context, params CreateUserParams) (*User, error) {
	r.nextID++
	id := r.nextID
	u := &User{ID: id, Email: params.Email, Phone: params.Phone, Password: params.Password,
		HasPwd: params.Password != nil, ThirdPartyID: params.ThirdPartyID, ThirdPartyChannel: params.ThirdPartyChannel}
	r.users[id] = u
	if params.Email != nil {
		r.byEmail[*params.Email] = id
	}
	if params.Phone != nil {
		r.byPhone[*params.Phone] = id
	}
	if params.ThirdPartyID != nil && params.ThirdPartyChannel != nil {
		r.byThird[key(*params.ThirdPartyChannel, *params.ThirdPartyID)] = id
	}
	return u, nil
}
func (r *fakeRepo) UpdateUserPassword(_ context.Context, userID int64, hashed string) error {
	r.pwdUpdates[userID] = hashed
	u, ok := r.users[userID]
	if ok {
		u.Password = &hashed
		u.HasPwd = true
	}
	return nil
}

func key(channel int, sub string) string { return string(rune('0'+channel)) + ":" + sub }

// fakeVCode is a controllable VCodeChecker. It accepts exactly one valid code
// per target and consumes it on success.
type fakeVCode struct {
	mu    sync.Mutex
	valid map[string]string
}

func newFakeVCode() *fakeVCode { return &fakeVCode{valid: map[string]string{}} }

func (f *fakeVCode) store(target, code string) { f.valid[target] = code }

func (f *fakeVCode) CheckAndConsume(_ context.Context, target, code string) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	want, ok := f.valid[target]
	if !ok || want != code {
		return ErrInvalidVCode
	}
	delete(f.valid, target)
	return nil
}

// newTestService wires a real bcrypt hasher + JWT manager + fake repo + vcode.
func newTestService(t *testing.T) (*service, *fakeRepo, *fakeVCode, *JWTManager) {
	t.Helper()
	repo := newFakeRepo()
	vc := newFakeVCode()
	jwt := NewJWTManager(JWTConfig{
		Secret:    "test-secret-key-with-enough-length-for-hmac-sha256",
		AccessTTL: 2 * time.Hour, RefreshTTL: 720 * time.Hour, Issuer: "furtrax-test",
	})
	svc := NewService(repo, jwt, vc, "fb-app-id", "fb-app-secret", "google-client-id").(*service)
	return svc, repo, vc, jwt
}

// TestRegisterWithEmail_HappyPath: a fresh email + valid vcode registers a
// new passwordless user and returns a JWT pair carrying the new userID.
// 修复问题2: register path leaves password NULL.
func TestRegisterWithEmail_HappyPath(t *testing.T) {
	svc, repo, vc, _ := newTestService(t)
	vc.store("new@example.com", "123456")

	pair, err := svc.RegisterWithEmail(context.Background(), "new@example.com", "123456")
	require.NoError(t, err)
	require.NotEmpty(t, pair.AccessToken)
	require.NotEmpty(t, pair.RefreshToken)
	assert.NotEmpty(t, pair.UserID)

	// The user was created with no password (passwordless registration).
	u := repo.users[atoi64(pair.UserID)]
	require.NotNil(t, u)
	assert.Nil(t, u.Password, "register-with-email must not set a password")
	assert.False(t, u.HasPwd)
}

// TestRegisterWithEmail_DuplicateRejected: an already-registered email is
// rejected with ErrEmailExists and does not consume the vcode.
func TestRegisterWithEmail_DuplicateRejected(t *testing.T) {
	svc, repo, vc, _ := newTestService(t)
	email := "dup@example.com"
	_, _ = repo.CreateUser(context.Background(), CreateUserParams{Email: strPtr(email)})
	vc.store(email, "123456")

	_, err := svc.RegisterWithEmail(context.Background(), email, "123456")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrEmailExists)
}

// TestRegisterWithEmail_BadVCode: an invalid vcode is rejected and no user
// is created.
func TestRegisterWithEmail_BadVCode(t *testing.T) {
	svc, repo, vc, _ := newTestService(t)
	vc.store("bad@example.com", "123456")

	_, err := svc.RegisterWithEmail(context.Background(), "bad@example.com", "999999")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidVCode)
	assert.Empty(t, repo.byEmail)
}

// TestLoginWithPassword_Bcrypt: a registered-then-password-set user can log
// in with the correct password and is rejected with the wrong one.
// 修复问题: login uses bcrypt.CompareHashAndPassword.
func TestLoginWithPassword_Bcrypt(t *testing.T) {
	svc, repo, _, _ := newTestService(t)
	email := "pwd@example.com"
	u, _ := repo.CreateUser(context.Background(), CreateUserParams{Email: strPtr(email)})
	hashed, err := svc.hasher.Hash("correct-horse")
	require.NoError(t, err)
	u.Password = &hashed
	u.HasPwd = true

	// Wrong password.
	_, err = svc.LoginWithPassword(context.Background(), email, "wrong")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidCredentials)

	// Correct password.
	pair, err := svc.LoginWithPassword(context.Background(), email, "correct-horse")
	require.NoError(t, err)
	assert.Equal(t, u.ID, atoi64(pair.UserID))
	assert.NotEmpty(t, pair.AccessToken)
}

// TestLoginWithPassword_NoPasswordSet: an account without a password cannot
// log in via the password flow.
func TestLoginWithPassword_NoPasswordSet(t *testing.T) {
	svc, repo, _, _ := newTestService(t)
	email := "nopwd@example.com"
	repo.byEmail[email] = 1
	repo.users[1] = &User{ID: 1, Email: strPtr(email), Password: nil}

	_, err := svc.LoginWithPassword(context.Background(), email, "anything")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidCredentials)
}

// TestResetPassword_BcryptHash: reset stores a bcrypt hash (not plaintext)
// and the new password then works for login.
// 修复问题: reset_user_pwd uses bcrypt.GenerateFromPassword.
func TestResetPassword_BcryptHash(t *testing.T) {
	svc, repo, vc, _ := newTestService(t)
	email := "reset@example.com"
	u, _ := repo.CreateUser(context.Background(), CreateUserParams{Email: strPtr(email)})
	vc.store(email, "654321")

	require.NoError(t, svc.ResetPassword(context.Background(), email, "654321", "new-pwd-123"))

	stored := repo.pwdUpdates[u.ID]
	require.NotEmpty(t, stored)
	assert.NotEqual(t, "new-pwd-123", stored, "stored value must be a hash, not plaintext")
	assert.True(t, strings.HasPrefix(stored, "$2"), "bcrypt hashes start with $2")

	// The new password now logs in.
	_, err := svc.LoginWithPassword(context.Background(), email, "new-pwd-123")
	require.NoError(t, err)
}

// TestResetPassword_BadVCode: reset with a wrong vcode is rejected and the
// password is unchanged.
func TestResetPassword_BadVCode(t *testing.T) {
	svc, repo, vc, _ := newTestService(t)
	email := "reset2@example.com"
	u, _ := repo.CreateUser(context.Background(), CreateUserParams{Email: strPtr(email)})
	vc.store(email, "111111")

	err := svc.ResetPassword(context.Background(), email, "000000", "new-pwd")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidVCode)
	assert.Empty(t, repo.pwdUpdates[u.ID])
}

// TestCheckEmail_Availability mirrors availability of the email.
func TestCheckEmail_Availability(t *testing.T) {
	svc, repo, _, _ := newTestService(t)
	repo.byEmail["taken@example.com"] = 1

	ok, err := svc.CheckEmail(context.Background(), "taken@example.com")
	require.NoError(t, err)
	assert.False(t, ok, "taken email must report unavailable")

	ok, err = svc.CheckEmail(context.Background(), "free@example.com")
	require.NoError(t, err)
	assert.True(t, ok, "free email must report available")
}

// TestRefresh_Rotation: a refresh token issues a fresh access+refresh pair,
// and the new access token verifies to the same userID.
func TestRefresh_Rotation(t *testing.T) {
	svc, _, _, jwt := newTestService(t)
	uid := "424242"
	refresh, err := jwt.IssueRefreshToken(uid)
	require.NoError(t, err)

	pair, err := svc.Refresh(context.Background(), uid, refresh)
	require.NoError(t, err)
	assert.NotEmpty(t, pair.AccessToken)
	assert.NotEmpty(t, pair.RefreshToken)
	assert.NotEqual(t, refresh, pair.RefreshToken, "refresh token must rotate")

	parsed, err := jwt.VerifyAccessToken(pair.AccessToken)
	require.NoError(t, err)
	assert.Equal(t, uid, parsed)
}

// TestRefresh_UserIDMismatch: a refresh token carrying a different userID
// than the request body is rejected.
func TestRefresh_UserIDMismatch(t *testing.T) {
	svc, _, _, jwt := newTestService(t)
	refresh, err := jwt.IssueRefreshToken("111")
	require.NoError(t, err)

	_, err = svc.Refresh(context.Background(), "222", refresh)
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrTokenInvalid)
}

// TestVerifyAccessToken_FromMiddleware: the access token issued by login
// verifies back to the same userID (问题1: real userID, never hardcoded 1).
func TestVerifyAccessToken_FromMiddleware(t *testing.T) {
	svc, repo, _, _ := newTestService(t)
	email := "mw@example.com"
	u, _ := repo.CreateUser(context.Background(), CreateUserParams{Email: strPtr(email)})
	hashed, _ := svc.hasher.Hash("pw1234")
	u.Password = &hashed
	u.HasPwd = true

	pair, err := svc.LoginWithPassword(context.Background(), email, "pw1234")
	require.NoError(t, err)

	got, err := svc.VerifyAccessToken(context.Background(), pair.AccessToken)
	require.NoError(t, err)
	assert.Equal(t, u.ID, atoi64(got))
	assert.NotEqual(t, "1", got, "must not regress to hardcoded userID=1")
}

func atoi64(s string) int64 {
	var n int64
	for _, c := range s {
		n = n*10 + int64(c-'0')
	}
	return n
}
