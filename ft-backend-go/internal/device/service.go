// Package device implements collar (项圈) management: binding, mode, visibility,
// snapshots, buzzer, wifi/hotspot, battery, reset, and unbind.
package device

import (
	"context"
)

// Collar is the device domain model.
type Collar struct {
	CID        string   `json:"cid"`
	UserID     int64    `json:"-"`
	PetID      string   `json:"pet_id"`
	Mode       int      `json:"mode"`
	Battery    *int     `json:"battery"`
	Visible    int      `json:"visible"`
	Registered int      `json:"registered"`
	Network    *int     `json:"network"`
	Version    string   `json:"version"`
	Wifis      []string `json:"wifis"`
	Hotspots   []string `json:"hotspots"`
	BoundAt    int64    `json:"ts"`
	Online     bool     `json:"online"`
}

// BindParams is the input for POST /v1/collar.
type BindParams struct {
	CID    string `json:"cid" validate:"required"`
	UserID string `json:"userid" validate:"required"`
	PetID  string `json:"pet_id"`
}

// Repository is the storage interface.
type Repository interface {
	Bind(ctx context.Context, params BindParams) (*Collar, error)
	GetByCID(ctx context.Context, cid string) (*Collar, error)
	ListByUser(ctx context.Context, userID int64) ([]*Collar, error)
	SetMode(ctx context.Context, cid string, mode int) error
	SetVisible(ctx context.Context, cid string, visible int) error
	UpdateBattery(ctx context.Context, cid string, battery int) error
	Unbind(ctx context.Context, cid string) error

	// GPS / track / pics / neighbours (L5 additions).
	GetLatestGps(ctx context.Context, petID int64) (*GpsPoint, error)
	ListTrack(ctx context.Context, petID int64, sinceTS int64) ([]*TrackPoint, error)
	InsertPic(ctx context.Context, picID string, userID int64, cid string, path string, lo, la float64, ts int64) (*Pic, error)
	GetPic(ctx context.Context, picID string) (*Pic, error)
	DeletePic(ctx context.Context, userID int64, picID string) error
	ListPics(ctx context.Context, q PicQuery) ([]*Pic, error)
	ListNeighbours(ctx context.Context, q NeighbourQuery) ([]*Neighbour, error)
}

// VCodeChecker verifies a one-time code (for device unbind). Implemented by
// internal/sms.Service so device does not depend on sms directly.
type VCodeChecker interface {
	CheckAndConsume(ctx context.Context, target, code string) error
}

// UserLookup returns the email/phone target for a userID (used to verify
// vcode on unbind). Implemented by an adapter over user.Service.
type UserLookup interface {
	ContactTarget(ctx context.Context, userID int64) (string, error)
}

// Service is the device business-logic interface.
type Service interface {
	Bind(ctx context.Context, params BindParams) (*Collar, error)
	Get(ctx context.Context, cid string) (*Collar, error)
	ListByUser(ctx context.Context, userID int64) ([]*Collar, error)
	SetMode(ctx context.Context, userID int64, cid string, mode int) error
	SetVisible(ctx context.Context, userID int64, cid string, visible int) error
	Snapshot(ctx context.Context, userID int64, cid string, picType, flash int) (string, error)
	Buzz(ctx context.Context, userID int64, cid string, open int) error
	Hotspot(ctx context.Context, userID int64, cid string, hotspotType int, hotspots []Hotspot) error
	UpdateBattery(ctx context.Context, cid string, battery int) error
	Reset(ctx context.Context, userID int64, cid string) error
	Unbind(ctx context.Context, userID int64, cid string, vcode string) error

	// GPS / track / pics / neighbours (L5).
	GetPetGps(ctx context.Context, petID int64) (*PetGps, error)
	GetTrack(ctx context.Context, petID int64, durationHours int) ([]*TrackPoint, error)
	GetPic(ctx context.Context, requesterID int64, picID string) (*Pic, error)
	DeletePic(ctx context.Context, userID int64, picID string) error
	ListPics(ctx context.Context, q PicQuery) ([]*Pic, error)
	ListNeighbours(ctx context.Context, q NeighbourQuery) ([]*Neighbour, error)
}

// Hotspot is a wifi/hotspot credential entry.
type Hotspot struct {
	Name string `json:"name" validate:"required"`
	SSID string `json:"ssid" validate:"required"`
	Pwd  string `json:"pwd"`
}

// service implements Service.
type service struct {
	repo   Repository
	vcode  VCodeChecker
	lookup UserLookup
}

// NewService constructs a device Service.
func NewService(repo Repository) Service {
	return &service{repo: repo}
}

// NewServiceWithVCode constructs a device Service wired with a VCodeChecker
// and UserLookup so Unbind can verify the vcode against the caller's
// email/phone before deleting the collar (修复问题1).
func NewServiceWithVCode(repo Repository, vcode VCodeChecker, lookup UserLookup) Service {
	return &service{repo: repo, vcode: vcode, lookup: lookup}
}

func (s *service) Bind(ctx context.Context, params BindParams) (*Collar, error) {
	return s.repo.Bind(ctx, params)
}

func (s *service) Get(ctx context.Context, cid string) (*Collar, error) {
	return s.repo.GetByCID(ctx, cid)
}

func (s *service) ListByUser(ctx context.Context, userID int64) ([]*Collar, error) {
	return s.repo.ListByUser(ctx, userID)
}

// checkOwner verifies the collar belongs to userID before mutation (修复问题1).
func (s *service) checkOwner(ctx context.Context, userID int64, cid string) (*Collar, error) {
	c, err := s.repo.GetByCID(ctx, cid)
	if err != nil {
		return nil, err
	}
	if c.UserID != userID {
		return nil, ErrForbidden
	}
	return c, nil
}

func (s *service) SetMode(ctx context.Context, userID int64, cid string, mode int) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	return s.repo.SetMode(ctx, cid, mode)
}

func (s *service) SetVisible(ctx context.Context, userID int64, cid string, visible int) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	return s.repo.SetVisible(ctx, cid, visible)
}

// Snapshot issues a take-photo command. The pic_id is generated server-side
// (UUID) and persisted as a pics row; the actual capture is dispatched to the
// device via the notify WS by the caller. Returns the pic_id.
func (s *service) Snapshot(ctx context.Context, userID int64, cid string, picType, flash int) (string, error) {
	c, err := s.checkOwner(ctx, userID, cid)
	if err != nil {
		return "", err
	}
	// picID generated by repo (UUID); persisted immediately so GET /v1/pic/{pic_id}
	// works even before the device uploads the bytes. The path is a placeholder
	// the device overwrites once it uploads the captured image.
	picID := newPicID()
	pic, err := s.repo.InsertPic(ctx, picID, userID, c.CID, "", 0, 0, nowEpoch())
	if err != nil {
		return "", err
	}
	_ = pic // device command dispatch happens at the handler/notify layer.
	return picID, nil
}

func (s *service) Buzz(ctx context.Context, userID int64, cid string, open int) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	// Device command dispatch happens at the notify layer (caller).
	return nil
}

func (s *service) Hotspot(ctx context.Context, userID int64, cid string, hotspotType int, hotspots []Hotspot) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	// Device command dispatch happens at the notify layer (caller).
	return nil
}

func (s *service) UpdateBattery(ctx context.Context, cid string, battery int) error {
	return s.repo.UpdateBattery(ctx, cid, battery)
}

func (s *service) Reset(ctx context.Context, userID int64, cid string) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	// Device command dispatch happens at the notify layer (caller).
	return nil
}

// Unbind verifies the vcode against the caller's email/phone AND confirms the
// collar belongs to the caller before deleting (修复问题1: ownership + vcode).
func (s *service) Unbind(ctx context.Context, userID int64, cid string, vcode string) error {
	if _, err := s.checkOwner(ctx, userID, cid); err != nil {
		return err
	}
	if vcode == "" {
		return ErrInvalidVCode
	}
	// When a VCodeChecker + UserLookup are wired, verify the code against the
	// user's email/phone before deletion. Otherwise reject (defensive).
	if s.vcode != nil && s.lookup != nil {
		target, err := s.lookup.ContactTarget(ctx, userID)
		if err != nil {
			return err
		}
		if target == "" {
			return ErrInvalidVCode
		}
		if err := s.vcode.CheckAndConsume(ctx, target, vcode); err != nil {
			return ErrInvalidVCode
		}
	} else {
		return ErrInvalidVCode
	}
	return s.repo.Unbind(ctx, cid)
}

// GetPetGps returns the pet summary + latest collar GPS reading.
func (s *service) GetPetGps(ctx context.Context, petID int64) (*PetGps, error) {
	gps, err := s.repo.GetLatestGps(ctx, petID)
	if err != nil {
		return nil, err
	}
	out := &PetGps{Pet: PetSummary{PetID: itoa(petID)}}
	if gps != nil {
		out.Gps = &GpsInfo{
			CID: gps.CID, Longitude: gps.Longitude, Latitude: gps.Latitude,
			Status: gps.Status, Mode: gps.Mode,
		}
	}
	return out, nil
}

// GetTrack returns the track points for the last durationHours (default 24).
func (s *service) GetTrack(ctx context.Context, petID int64, durationHours int) ([]*TrackPoint, error) {
	if durationHours <= 0 {
		durationHours = 24
	}
	since := nowEpoch() - int64(durationHours)*3600
	return s.repo.ListTrack(ctx, petID, since)
}

func (s *service) GetPic(ctx context.Context, requesterID int64, picID string) (*Pic, error) {
	pic, err := s.repo.GetPic(ctx, picID)
	if err != nil {
		return nil, err
	}
	if pic.UserID != requesterID {
		return nil, ErrForbidden
	}
	return pic, nil
}

func (s *service) DeletePic(ctx context.Context, userID int64, picID string) error {
	return s.repo.DeletePic(ctx, userID, picID)
}

func (s *service) ListPics(ctx context.Context, q PicQuery) ([]*Pic, error) {
	if q.PageNum <= 0 {
		q.PageNum = 1
	}
	if q.PageSize <= 0 || q.PageSize > 100 {
		q.PageSize = 10
	}
	return s.repo.ListPics(ctx, q)
}

func (s *service) ListNeighbours(ctx context.Context, q NeighbourQuery) ([]*Neighbour, error) {
	if q.Radius <= 0 {
		q.Radius = 5
	}
	return s.repo.ListNeighbours(ctx, q)
}
