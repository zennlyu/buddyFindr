package user

import (
	"context"

	"errors"
	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/FurTrax/ft-backend-go/internal/secpass"
)

// fakeRepo is an in-memory user.Repository for service tests.
type fakeRepo struct {
	byID     map[int64]*UserProfile
	hashes   map[int64]string // stored bcrypt hash
	pwdCalls map[int64]string // last stored hash via UpdatePassword
	fcmCalls map[int64]FCMTokenParams
	deleted  map[int64]bool
	wifi     map[int64]UpdateWifiParams
	hotspot  map[int64]UpdateHotspotParams
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		byID: map[int64]*UserProfile{}, hashes: map[int64]string{},
		pwdCalls: map[int64]string{}, fcmCalls: map[int64]FCMTokenParams{}, deleted: map[int64]bool{},
		wifi:    map[int64]UpdateWifiParams{},
		hotspot: map[int64]UpdateHotspotParams{},
	}
}

func (r *fakeRepo) GetByID(_ context.Context, id int64) (*UserProfile, error) {
	p, ok := r.byID[id]
	if !ok {
		return nil, ErrNotFound
	}
	return p, nil
}
func (r *fakeRepo) UpdateProfile(_ context.Context, id int64, _ UpdateProfileParams) (*UserProfile, error) {
	return r.byID[id], nil
}
func (r *fakeRepo) UpdatePassword(_ context.Context, id int64, hashed string) error {
	r.pwdCalls[id] = hashed
	r.hashes[id] = hashed
	if p, ok := r.byID[id]; ok {
		p.HasPwd = true
	}
	return nil
}
func (r *fakeRepo) GetPasswordHash(_ context.Context, id int64) (*string, error) {
	h, ok := r.hashes[id]
	if !ok {
		return nil, nil
	}
	return &h, nil
}
func (r *fakeRepo) UpsertFCMToken(_ context.Context, id int64, p FCMTokenParams) error {
	r.fcmCalls[id] = p
	return nil
}
func (r *fakeRepo) Delete(_ context.Context, id int64) error {
	r.deleted[id] = true
	return nil
}
func (r *fakeRepo) UpdateWifi(_ context.Context, id int64, p UpdateWifiParams) error {
	r.wifi[id] = p
	return nil
}
func (r *fakeRepo) UpdateHotspot(_ context.Context, id int64, p UpdateHotspotParams) error {
	r.hotspot[id] = p
	return nil
}

// fakeVCodeChecker is a stub user.VCodeChecker for DeleteAccount tests.
type fakeVCodeChecker struct {
	valid map[string]string // target -> expected code
}

func (f *fakeVCodeChecker) CheckAndConsume(_ context.Context, target, code string) error {
	if f.valid[target] == code {
		return nil
	}
	return errors.New("invalid code")
}

// newTestService wires a real bcrypt hasher + fake repo.
func newTestService(t *testing.T) (Service, *fakeRepo) {
	t.Helper()
	repo := newFakeRepo()
	return NewService(repo), repo
}

// newTestServiceWithVCode wires a real bcrypt hasher + fake repo + vcode checker.
func newTestServiceWithVCode(t *testing.T, vcode VCodeChecker) (Service, *fakeRepo) {
	t.Helper()
	repo := newFakeRepo()
	return NewServiceWithVCode(repo, vcode), repo
}

// TestUpdatePassword_VerifiesOldThenHashesNew: the service verifies the old
// password with bcrypt before storing the new (also bcrypt-hashed) one.
// 修复问题: change-password uses bcrypt.CompareHashAndPassword.
func TestUpdatePassword_VerifiesOldThenHashesNew(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 7
	repo.byID[uid] = &UserProfile{ID: uid, Email: "u@example.com", HasPwd: true}

	// Seed a bcrypt hash for the old password.
	h := secpass.New()
	oldHash, err := h.Hash("old-pwd-123")
	require.NoError(t, err)
	repo.hashes[uid] = oldHash

	// Wrong old password → rejected, no update.
	err = svc.UpdatePassword(context.Background(), uid, uid, "wrong-old", "new-pwd-456")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidCredentials)
	assert.Empty(t, repo.pwdCalls[uid], "no update on wrong old password")

	// Correct old password → new hash stored.
	require.NoError(t, svc.UpdatePassword(context.Background(), uid, uid, "old-pwd-123", "new-pwd-456"))
	stored := repo.pwdCalls[uid]
	require.NotEmpty(t, stored)
	assert.NotEqual(t, "new-pwd-456", stored, "stored value must be a hash, not plaintext")
	// The new hash verifies against the new password.
	require.NoError(t, h.Verify(stored, "new-pwd-456"))
}

// TestUpdatePassword_NoPasswordSet: when the account has no password, the
// change flow is rejected (caller must use reset_user_pwd).
func TestUpdatePassword_NoPasswordSet(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 8
	repo.byID[uid] = &UserProfile{ID: uid, HasPwd: false}
	// repo.hashes[uid] intentionally absent → GetPasswordHash returns nil.

	err := svc.UpdatePassword(context.Background(), uid, uid, "anything", "new-pwd")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrNoPassword)
}

// TestGetProfile_RedactsForOthers: a non-self viewer gets name+avt only;
// email/phone/birthday/zone/has_pwd are redacted. 修复问题7.
func TestGetProfile_RedactsForOthers(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 9
	repo.byID[uid] = &UserProfile{
		ID: uid, Name: "Alice", Avt: "/avt/9.jpg",
		Email: "alice@example.com", Phone: "+8613500000000",
		Birthday: "2000-01-01", Zone: "+86", HasPwd: true,
	}

	// Self sees everything.
	prof, err := svc.GetProfile(context.Background(), uid, uid)
	require.NoError(t, err)
	assert.Equal(t, "alice@example.com", prof.Email)
	assert.Equal(t, "+8613500000000", prof.Phone)
	assert.Equal(t, "2000-01-01", prof.Birthday)
	assert.True(t, prof.HasPwd)

	// Other viewer sees redacted profile.
	prof, err = svc.GetProfile(context.Background(), uid+1, uid)
	require.NoError(t, err)
	assert.Equal(t, "Alice", prof.Name)
	assert.Equal(t, "/avt/9.jpg", prof.Avt)
	assert.Empty(t, prof.Email, "email must be redacted for non-self")
	assert.Empty(t, prof.Phone, "phone must be redacted for non-self")
	assert.Empty(t, prof.Birthday, "birthday must be redacted for non-self")
	assert.Empty(t, prof.Zone, "zone must be redacted for non-self")
	assert.False(t, prof.HasPwd, "has_pwd must be redacted for non-self")
}

// TestUpdateFCMToken_Delegates: the service forwards the FCM token to the repo.
func TestUpdateFCMToken_Delegates(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 10
	params := FCMTokenParams{PID: "device-1", Platform: 2, Token: "fcm-token-abc"}
	require.NoError(t, svc.UpdateFCMToken(context.Background(), uid, params))
	assert.Equal(t, params, repo.fcmCalls[uid])
}

// TestUpdateWifi_RejectsMoreThanThree: the service caps the wifi list at 3
// entries (修复问题: 最多三个，每次执行时覆盖).
func TestUpdateWifi_RejectsMoreThanThree(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 11
	params := UpdateWifiParams{
		Wifis: []Hotspot{
			{Name: "a", SSID: "a", Pwd: "a"},
			{Name: "b", SSID: "b", Pwd: "b"},
			{Name: "c", SSID: "c", Pwd: "c"},
			{Name: "d", SSID: "d", Pwd: "d"},
		},
	}
	err := svc.UpdateWifi(context.Background(), uid, uid, params)
	assert.ErrorIs(t, err, ErrTooManyEntries)
	assert.Empty(t, repo.wifi[uid], "repo must not be called on validation failure")
}

// TestUpdateWifi_AllowsThree: exactly 3 entries is the upper bound and allowed.
func TestUpdateWifi_AllowsThree(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 12
	params := UpdateWifiParams{
		Wifis: []Hotspot{
			{Name: "a", SSID: "a", Pwd: "a"},
			{Name: "b", SSID: "b", Pwd: "b"},
			{Name: "c", SSID: "c", Pwd: "c"},
		},
		CID: "collar-1",
	}
	require.NoError(t, svc.UpdateWifi(context.Background(), uid, uid, params))
	assert.Equal(t, params, repo.wifi[uid])
}

// TestUpdateHotspot_RejectsMoreThanThree: hotspot list is capped at 3.
func TestUpdateHotspot_RejectsMoreThanThree(t *testing.T) {
	svc, repo := newTestService(t)
	const uid int64 = 13
	params := UpdateHotspotParams{
		Hotspots: []Hotspot{
			{Name: "a", SSID: "a", Pwd: "a"},
			{Name: "b", SSID: "b", Pwd: "b"},
			{Name: "c", SSID: "c", Pwd: "c"},
			{Name: "d", SSID: "d", Pwd: "d"},
		},
	}
	err := svc.UpdateHotspot(context.Background(), uid, uid, params)
	assert.ErrorIs(t, err, ErrTooManyEntries)
	assert.Empty(t, repo.hotspot[uid])
}

// TestDeleteAccount_RejectsEmptyVCode: an empty vcode is rejected.
func TestDeleteAccount_RejectsEmptyVCode(t *testing.T) {
	vcode := &fakeVCodeChecker{valid: map[string]string{"u@example.com": "123456"}}
	svc, repo := newTestServiceWithVCode(t, vcode)
	const uid int64 = 14
	repo.byID[uid] = &UserProfile{ID: uid, Email: "u@example.com"}

	err := svc.DeleteAccount(context.Background(), uid, uid, "")
	assert.ErrorIs(t, err, ErrInvalidVCode)
	assert.False(t, repo.deleted[uid], "user must not be deleted on empty vcode")
}

// TestDeleteAccount_RejectsWrongVCode: a wrong vcode is rejected.
func TestDeleteAccount_RejectsWrongVCode(t *testing.T) {
	vcode := &fakeVCodeChecker{valid: map[string]string{"u@example.com": "123456"}}
	svc, repo := newTestServiceWithVCode(t, vcode)
	const uid int64 = 15
	repo.byID[uid] = &UserProfile{ID: uid, Email: "u@example.com"}

	err := svc.DeleteAccount(context.Background(), uid, uid, "000000")
	assert.ErrorIs(t, err, ErrInvalidVCode)
	assert.False(t, repo.deleted[uid])
}

// TestDeleteAccount_DeletesOnValidVCode: a correct vcode (consumed) deletes
// the account and cascades via the repo.
func TestDeleteAccount_DeletesOnValidVCode(t *testing.T) {
	vcode := &fakeVCodeChecker{valid: map[string]string{"u@example.com": "123456"}}
	svc, repo := newTestServiceWithVCode(t, vcode)
	const uid int64 = 16
	repo.byID[uid] = &UserProfile{ID: uid, Email: "u@example.com"}

	require.NoError(t, svc.DeleteAccount(context.Background(), uid, uid, "123456"))
	assert.True(t, repo.deleted[uid])
}

// TestDeleteAccount_NoVCodeCheckerWired: without a VCodeChecker the service
// refuses to delete (defensive — no mass deletion without verification).
func TestDeleteAccount_NoVCodeCheckerWired(t *testing.T) {
	svc, repo := newTestService(t) // no vcode checker
	const uid int64 = 17
	repo.byID[uid] = &UserProfile{ID: uid, Email: "u@example.com"}

	err := svc.DeleteAccount(context.Background(), uid, uid, "any")
	assert.ErrorIs(t, err, ErrInvalidVCode)
	assert.False(t, repo.deleted[uid])
}

// TestDeleteAccount_FallsBackToPhone: when the user has no email, the vcode is
// checked against the phone target.
func TestDeleteAccount_FallsBackToPhone(t *testing.T) {
	vcode := &fakeVCodeChecker{valid: map[string]string{"+8613500000000": "654321"}}
	svc, repo := newTestServiceWithVCode(t, vcode)
	const uid int64 = 18
	repo.byID[uid] = &UserProfile{ID: uid, Phone: "+8613500000000"}

	require.NoError(t, svc.DeleteAccount(context.Background(), uid, uid, "654321"))
	assert.True(t, repo.deleted[uid])
}

func TestUpdateProfile_ServiceRejectsOtherUser(t *testing.T) {
	svc, _ := newTestService(t)
	_, err := svc.UpdateProfile(context.Background(), 1, 2, UpdateProfileParams{})
	assert.ErrorIs(t, err, httpserver.ErrForbidden)
}

func TestDeleteAccount_ServiceRejectsOtherUser(t *testing.T) {
	svc, _ := newTestService(t)
	err := svc.DeleteAccount(context.Background(), 1, 2, "123456")
	assert.ErrorIs(t, err, httpserver.ErrForbidden)
}

func TestUpdateWifi_ServiceRejectsOtherUser(t *testing.T) {
	svc, _ := newTestService(t)
	err := svc.UpdateWifi(context.Background(), 1, 2, UpdateWifiParams{})
	assert.ErrorIs(t, err, httpserver.ErrForbidden)
}

func TestUpdatePassword_ServiceRejectsOtherUser(t *testing.T) {
	svc, _ := newTestService(t)
	err := svc.UpdatePassword(context.Background(), 1, 2, "old", "new")
	assert.ErrorIs(t, err, httpserver.ErrForbidden)
}
