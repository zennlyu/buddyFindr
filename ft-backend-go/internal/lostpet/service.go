// Package lostpet implements lost-pet publishing and nearby geo queries.
//
// 修复 PROJECT_REVIEW.md 问题14: getNearbyLostPets 不过滤状态，返回所有记录。
// 本模块查询一律带 status='LOST' 过滤；走失找回后置 status='RETURNED'。
//
// Geo queries use PostGIS ST_DWithin (see pkg/postgres/queries/lost_pets.sql).
package lostpet

import (
	"context"
)

// LostPet is the lost-pet domain model.
type LostPet struct {
	ID         int64    `json:"-"`
	PetID      int64    `json:"pet_id"`
	UserID     int64    `json:"userid"`
	Owner      string   `json:"owner"`
	Zone       string   `json:"zone"`
	Phone      string   `json:"phone"`
	Email      string   `json:"email"`
	Avt        string   `json:"avt"`
	Name       string   `json:"name"`
	Photos     []string `json:"photos"`
	Title      string   `json:"title"`
	Info       string   `json:"info"`
	Reward     float64  `json:"reward"`
	LostTS     int64    `json:"lost_ts"`
	Lo         float64  `json:"lo"`
	La         float64  `json:"la"`
	Status     string   `json:"status"`
	ShareTrack int      `json:"share_track"`
	Distance   float64  `json:"distance,omitempty"` // km, populated by nearby queries
}

// PublishParams is the input for POST /v1/lost.
type PublishParams struct {
	PetID  int64    `json:"pet_id" validate:"required"`
	Owner  string   `json:"owner"`
	Zone   string   `json:"zone"`
	Phone  string   `json:"phone"`
	Email  string   `json:"email" validate:"omitempty,email"`
	Avt    string   `json:"avt"`
	Name   string   `json:"name"`
	Photos []string `json:"photos"`
	Title  string   `json:"title"`
	Info   string   `json:"info"`
	Reward float64  `json:"reward"`
	LostTS int64    `json:"lost_ts" validate:"required"`
	Lo     float64  `json:"lo" validate:"required"`
	La     float64  `json:"la" validate:"required"`
}

// NearbyParams filters the nearby lost-pets query.
type NearbyParams struct {
	Lo     float64
	La     float64
	Radius float64 // km
	Limit  int
	Offset int
}

// Status constants (修复问题14).
const (
	StatusLost     = "LOST"
	StatusFound    = "FOUND"
	StatusReturned = "RETURNED"
)

// Repository is the storage interface. Geo queries use PostGIS ST_DWithin.
type Repository interface {
	Create(ctx context.Context, userID int64, params PublishParams) (*LostPet, error)
	GetByPetID(ctx context.Context, petID int64) (*LostPet, error)
	Delete(ctx context.Context, userID, petID int64) error
	ListByUser(ctx context.Context, userID int64) ([]*LostPet, error)
	// ListNearby uses ST_DWithin + distance; status filter is 'LOST' (问题14).
	ListNearby(ctx context.Context, params NearbyParams) ([]*LostPet, error)

	// Lost-collection operations (POST/DELETE/GET /v1/lost_collection).
	Collect(ctx context.Context, userID, petID int64) error
	Uncollect(ctx context.Context, userID, petID int64) error
	// ListCollections returns the collected lost-pet records for a user,
	// each annotated with the distance (km) from the viewer's location.
	ListCollections(ctx context.Context, userID int64, lo, la float64, limit, offset int) ([]*LostPet, error)
	// SetStatus marks the owner's lost record as LOST/RETURNED.
	SetStatus(ctx context.Context, userID, petID int64, status string) error
}

// Service is the lost-pet business-logic interface.
type Service interface {
	Publish(ctx context.Context, userID int64, params PublishParams) (*LostPet, error)
	Get(ctx context.Context, petID int64) (*LostPet, error)
	Delete(ctx context.Context, userID, petID int64) error
	ListByUser(ctx context.Context, userID int64) ([]*LostPet, error)
	ListNearby(ctx context.Context, params NearbyParams) ([]*LostPet, error)

	// Collect / Uncollect / ListCollections operate on the authenticated
	// user's saved lost-pet list. 修复问题1: 校验 userid == ctx.userID.
	Collect(ctx context.Context, userID, petID int64) error
	Uncollect(ctx context.Context, userID, petID int64) error
	ListCollections(ctx context.Context, userID int64, lo, la float64, limit, offset int) ([]*LostPet, error)
	// SetStatus marks the owner's lost record as LOST/RETURNED.
	SetStatus(ctx context.Context, userID, petID int64, status string) error
}

// service implements Service.
type service struct {
	repo   Repository
	petVer PetVerifier // optional; when nil, ownership is not enforced
}

// NewService constructs a lost-pet Service.
func NewService(repo Repository) Service {
	return &service{repo: repo}
}

// NewServiceWithPetVerifier constructs a lost-pet Service that verifies pet
// ownership before publishing (修复问题1: 越权防护).
func NewServiceWithPetVerifier(repo Repository, petVer PetVerifier) Service {
	return &service{repo: repo, petVer: petVer}
}

func (s *service) Publish(ctx context.Context, userID int64, params PublishParams) (*LostPet, error) {
	// 修复问题1: 校验 pet_id 属于当前登录用户，否则任何登录用户都能为
	// 他人宠物发布丢失信息。
	if s.petVer != nil {
		if err := s.petVer.VerifyOwnership(ctx, userID, params.PetID); err != nil {
			return nil, ErrForbidden
		}
	}
	return s.repo.Create(ctx, userID, params)
}

func (s *service) Get(ctx context.Context, petID int64) (*LostPet, error) {
	return s.repo.GetByPetID(ctx, petID)
}

func (s *service) Delete(ctx context.Context, userID, petID int64) error {
	return s.repo.Delete(ctx, userID, petID)
}

func (s *service) SetStatus(ctx context.Context, userID, petID int64, status string) error {
	if status != StatusLost && status != StatusReturned {
		return ErrInvalidStatus
	}
	return s.repo.SetStatus(ctx, userID, petID, status)
}

func (s *service) ListByUser(ctx context.Context, userID int64) ([]*LostPet, error) {
	return s.repo.ListByUser(ctx, userID)
}

// ListNearby delegates to the repository; the SQL filters status='LOST'.
// 修复问题14: 不再返回已找回的记录。
func (s *service) ListNearby(ctx context.Context, params NearbyParams) ([]*LostPet, error) {
	if params.Radius <= 0 {
		params.Radius = 5 // default 5 km
	}
	if params.Limit <= 0 {
		params.Limit = 50
	}
	return s.repo.ListNearby(ctx, params)
}

// Collect saves a lost-pet record into the user's collection.
// 修复问题1: 校验 userid == ctx.userID 由 handler 完成；这里只持久化。
func (s *service) Collect(ctx context.Context, userID, petID int64) error {
	if userID == 0 || petID == 0 {
		return ErrForbidden
	}
	return s.repo.Collect(ctx, userID, petID)
}

func (s *service) Uncollect(ctx context.Context, userID, petID int64) error {
	if userID == 0 || petID == 0 {
		return ErrForbidden
	}
	return s.repo.Uncollect(ctx, userID, petID)
}

func (s *service) ListCollections(ctx context.Context, userID int64, lo, la float64, limit, offset int) ([]*LostPet, error) {
	if limit <= 0 {
		limit = 10
	}
	return s.repo.ListCollections(ctx, userID, lo, la, limit, offset)
}

// PetVerifier checks that a pet belongs to a given user (cross-module
// ownership check, 修复问题1). Implemented by an adapter over the pet module
// so lostpet does not import pet directly (avoids import cycles).
type PetVerifier interface {
	// VerifyOwnership returns nil if petID belongs to userID.
	VerifyOwnership(ctx context.Context, userID, petID int64) error
}
