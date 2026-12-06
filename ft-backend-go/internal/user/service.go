// Package user implements user profile management.
//
// 修复 PROJECT_REVIEW.md 问题7: GET /v1/user/{userid} 任何登录用户都能查任意用户
// 的 email/手机号/生日。本模块校验 path userid == ctx userID，否则返回 403；
// 或对外只返回公开字段（name, avt），隐藏 email/phone/birthday。
package user

import (
	"context"

	"github.com/FurTrax/ft-backend-go/internal/secpass"
	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// UserProfile is the public-safe user representation returned by GET /v1/user.
type UserProfile struct {
	ID       int64  `json:"userid"`
	Name     string `json:"name"`
	Avt      string `json:"avt"`
	Phone    string `json:"phone,omitempty"`    // only returned to self
	Email    string `json:"email,omitempty"`    // only returned to self
	Birthday string `json:"birthday,omitempty"` // only returned to self
	Zone     string `json:"zone,omitempty"`     // only returned to self
	HasPwd   bool   `json:"has_pwd"`
}

// UpdateProfileParams is the input for PUT /v1/user/{userid}.
type UpdateProfileParams struct {
	Name     *string `json:"name" validate:"omitempty,max=64"`
	Avt      *string `json:"avt"`
	Phone    *string `json:"phone"`
	Email    *string `json:"email" validate:"omitempty,email"`
	Birthday *string `json:"birthday"`
	Zone     *string `json:"zone"`
}

// Hotspot is a single wifi/hotspot credential entry (matches the
// UpdateWifiRequest/UpdateHotspotRequest schema).
type Hotspot struct {
	Name string `json:"name"`
	SSID string `json:"ssid"`
	Pwd  string `json:"pwd"`
}

// UpdateWifiParams is the input for PUT /v1/user/{userid}/wifi.
// Wifis is capped at 3 entries; each call overwrites the previous list.
// CID, when non-empty, marks a collar that is already provisioned and
// should NOT be synced the new wifi config.
type UpdateWifiParams struct {
	Wifis []Hotspot `json:"wifis"`
	CID   string    `json:"cid"`
}

// UpdateHotspotParams is the input for PUT /v1/user/{userid}/hotspot.
// Hotspots is capped at 3 entries; each call overwrites the previous list.
type UpdateHotspotParams struct {
	Hotspots []Hotspot `json:"hotspots"`
}

// Repository is the storage interface for the user module.
type Repository interface {
	GetByID(ctx context.Context, id int64) (*UserProfile, error)
	UpdateProfile(ctx context.Context, id int64, params UpdateProfileParams) (*UserProfile, error)
	UpdatePassword(ctx context.Context, id int64, hashed string) error
	// GetPasswordHash returns the stored bcrypt hash for the user (nil if no
	// password is set). Used by UpdatePassword to verify the old password.
	GetPasswordHash(ctx context.Context, id int64) (*string, error)
	// UpsertFCMToken inserts or updates the FCM token for (userID, pid).
	// Implements PUT /v1/fcm_token against the devices table.
	UpsertFCMToken(ctx context.Context, userID int64, params FCMTokenParams) error
	Delete(ctx context.Context, id int64) error
	// UpdateWifi overwrites the user's collars' wifi list (max 3).
	// When cid is empty, all of the user's collars are updated; otherwise only
	// the named collar is skipped (already provisioned).
	UpdateWifi(ctx context.Context, userID int64, params UpdateWifiParams) error
	// UpdateHotspot overwrites the user's collars' hotspot list (max 3).
	UpdateHotspot(ctx context.Context, userID int64, params UpdateHotspotParams) error
}

// FCMTokenParams is the input for PUT /v1/fcm_token.
type FCMTokenParams struct {
	PID      string // device unique id
	Platform int    // 1: android; 2: ios
	Token    string // FCM token
}

// VCodeChecker verifies a one-time code against the stored code for a
// target (email or phone). Implemented by internal/sms.
type VCodeChecker interface {
	CheckAndConsume(ctx context.Context, target, code string) error
}

// Service is the user business-logic interface.
type Service interface {
	// GetProfile returns the full profile if requesterID == targetID,
	// otherwise a redacted public profile (问题7: 隐藏 email/phone/birthday).
	GetProfile(ctx context.Context, requesterID, targetID int64) (*UserProfile, error)
	UpdateProfile(ctx context.Context, requesterID, targetID int64, params UpdateProfileParams) (*UserProfile, error)
	// UpdatePassword verifies the old password (bcrypt compare) before
	// storing a freshly-hashed new password.
	UpdatePassword(ctx context.Context, requesterID, targetID int64, oldPwd, newPwd string) error
	// UpdateFCMToken upserts the device's FCM token (PUT /v1/fcm_token).
	UpdateFCMToken(ctx context.Context, userID int64, params FCMTokenParams) error
	// DeleteAccount verifies the vcode against the user's email/phone before
	// deleting the account and all owned resources (cascade).
	DeleteAccount(ctx context.Context, requesterID, targetID int64, vcode string) error
	// ContactTarget returns the email (preferred) or phone used for one-time
	// codes, or "" when the account has neither.
	ContactTarget(ctx context.Context, userID int64) (string, error)
	// UpdateWifi overwrites the user's collars' wifi list (PUT /v1/user/{userid}/wifi).
	// 修复问题1: handler 校验 userid == ctx.userID; service caps at 3 entries.
	UpdateWifi(ctx context.Context, requesterID, targetID int64, params UpdateWifiParams) error
	// UpdateHotspot overwrites the user's collars' hotspot list (PUT /v1/user/{userid}/hotspot).
	UpdateHotspot(ctx context.Context, requesterID, targetID int64, params UpdateHotspotParams) error
}

// service implements Service.
type service struct {
	repo   Repository
	hasher secpass.Hasher
	vcode  VCodeChecker // optional; when nil, vcode is not enforced
}

// NewService constructs a user Service with a bcrypt hasher.
func NewService(repo Repository) Service {
	return &service{repo: repo, hasher: secpass.New()}
}

// NewServiceWithHasher constructs a user Service with a custom hasher (tests).
func NewServiceWithHasher(repo Repository, hasher secpass.Hasher) Service {
	return &service{repo: repo, hasher: hasher}
}

// NewServiceWithVCode constructs a user Service wired with a VCodeChecker so
// DeleteAccount can verify the verification code before deletion.
func NewServiceWithVCode(repo Repository, vcode VCodeChecker) Service {
	return &service{repo: repo, hasher: secpass.New(), vcode: vcode}
}

// NewServiceWithHasherAndVCode constructs a user Service with a custom hasher
// AND a VCodeChecker. Tests use this to inject a fast plaintext hasher while
// still wiring the vcode store for DeleteAccount verification.
func NewServiceWithHasherAndVCode(repo Repository, hasher secpass.Hasher, vcode VCodeChecker) Service {
	return &service{repo: repo, hasher: hasher, vcode: vcode}
}

// GetProfile returns the full profile for the owner, or a redacted one for others.
// 修复问题7: 防止隐私泄露。
func (s *service) GetProfile(ctx context.Context, requesterID, targetID int64) (*UserProfile, error) {
	prof, err := s.repo.GetByID(ctx, targetID)
	if err != nil {
		return nil, err
	}
	if requesterID != targetID {
		// Redact sensitive fields for non-self viewers.
		prof.Email = ""
		prof.Phone = ""
		prof.Birthday = ""
		prof.Zone = ""
		prof.HasPwd = false
	}
	return prof, nil
}

func (s *service) UpdateProfile(ctx context.Context, requesterID, targetID int64,
	params UpdateProfileParams) (*UserProfile, error) {
	if requesterID != targetID {
		return nil, httpserver.ErrForbidden
	}
	return s.repo.UpdateProfile(ctx, targetID, params)
}

// UpdatePassword verifies the old password against the stored bcrypt hash
// before storing the new (also bcrypt-hashed) password.
// 修复问题: 使用 bcrypt.CompareHashAndPassword 校验旧密码。
func (s *service) UpdatePassword(ctx context.Context, requesterID, targetID int64,
	oldPwd, newPwd string) error {
	if requesterID != targetID {
		return httpserver.ErrForbidden
	}
	stored, err := s.repo.GetPasswordHash(ctx, targetID)
	if err != nil {
		return err
	}
	if stored == nil || *stored == "" {
		// No password set yet — cannot verify old; reject unless caller goes
		// through the reset_user_pwd flow.
		return ErrNoPassword
	}
	if err := s.hasher.Verify(*stored, oldPwd); err != nil {
		return ErrInvalidCredentials
	}
	hashed, err := s.hasher.Hash(newPwd)
	if err != nil {
		return err
	}
	return s.repo.UpdatePassword(ctx, targetID, hashed)
}

// DeleteAccount verifies the vcode against the user's email/phone before
// deleting the account. Cascade deletes owned resources (pets, lost_pets,
// collars, devices, collections, ...).
// 修复问题: 校验 vcode 后才删除；handler 已校验 userid == ctx.userID。
// ContactTarget implements the device/user vcode lookup.
func (s *service) ContactTarget(ctx context.Context, userID int64) (string, error) {
	profile, err := s.repo.GetByID(ctx, userID)
	if err != nil {
		return "", err
	}
	if profile.Email != "" {
		return profile.Email, nil
	}
	if profile.Phone != "" {
		return profile.Phone, nil
	}
	return "", nil
}

func (s *service) DeleteAccount(ctx context.Context, requesterID, targetID int64, vcode string) error {
	if requesterID != targetID {
		return httpserver.ErrForbidden
	}
	if vcode == "" {
		return ErrInvalidVCode
	}
	// When a VCodeChecker is wired, verify the code against the user's
	// email/phone target before deletion. Otherwise reject (defensive).
	if s.vcode != nil {
		prof, err := s.repo.GetByID(ctx, targetID)
		if err != nil {
			return err
		}
		target := prof.Email
		if target == "" {
			target = prof.Phone
		}
		if target == "" {
			return ErrInvalidVCode
		}
		if err := s.vcode.CheckAndConsume(ctx, target, vcode); err != nil {
			return ErrInvalidVCode
		}
	} else {
		// No vcode store wired — refuse to delete to avoid mass deletion
		// without verification. Tests inject a VCodeChecker.
		return ErrInvalidVCode
	}
	return s.repo.Delete(ctx, targetID)
}

// UpdateFCMToken upserts the FCM token for the authenticated user's device.
func (s *service) UpdateFCMToken(ctx context.Context, userID int64, params FCMTokenParams) error {
	return s.repo.UpsertFCMToken(ctx, userID, params)
}

// UpdateWifi overwrites the user's collars' wifi list (max 3 entries).
// 修复问题: 最多 3 个，每次执行覆盖；cid 非空表示该 cid 已配网，不同步。
func (s *service) UpdateWifi(ctx context.Context, requesterID, targetID int64, params UpdateWifiParams) error {
	if requesterID != targetID {
		return httpserver.ErrForbidden
	}
	if len(params.Wifis) > 3 {
		return ErrTooManyEntries
	}
	return s.repo.UpdateWifi(ctx, targetID, params)
}

// UpdateHotspot overwrites the user's collars' hotspot list (max 3 entries).
func (s *service) UpdateHotspot(ctx context.Context, requesterID, targetID int64, params UpdateHotspotParams) error {
	if requesterID != targetID {
		return httpserver.ErrForbidden
	}
	if len(params.Hotspots) > 3 {
		return ErrTooManyEntries
	}
	return s.repo.UpdateHotspot(ctx, targetID, params)
}

// Errors.
var (
	// These are HTTP-ready sentinels: the mapping the handler used to do inline
	// now lives on the value itself.
	ErrNoPassword         = httpserver.ErrUnauthorized
	ErrInvalidCredentials = httpserver.ErrUnauthorized
	ErrInvalidVCode       = httpserver.ErrUnauthorized
	ErrTooManyEntries     = httpserver.ErrBadRequest
)
