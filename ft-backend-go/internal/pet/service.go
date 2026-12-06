// Package pet implements pet CRUD.
// Each pet belongs to a user; handlers read the authenticated userID from ctx
// (修复问题1) and scope queries by it.
package pet

import (
	"context"
)

// Pet is the pet domain model.
type Pet struct {
	ID       int64    `json:"pet_id"`
	UserID   int64    `json:"-"`
	Name     string   `json:"name"`
	Avt      string   `json:"avt"`
	Birthday string   `json:"birthday"`
	Gender   int      `json:"gender"`
	Breed    string   `json:"breed"`
	Weight   float64  `json:"weight"`
	Cert     string   `json:"cert"`
	Family   int      `json:"family"`
	Photos   []string `json:"photos"`
	Status   string   `json:"status"`
}

// CreatePetParams is the input for POST /v1/pet.
type CreatePetParams struct {
	Name     string   `json:"name" validate:"required"`
	Avt      string   `json:"avt"`
	Birthday string   `json:"birthday"`
	Gender   int      `json:"gender" validate:"min=1,max=4"`
	Breed    string   `json:"breed"`
	Weight   float64  `json:"weight"`
	Cert     string   `json:"cert"`
	Family   int      `json:"family" validate:"oneof=0 1"`
	Photos   []string `json:"photos"`
}

// Repository is the storage interface.
type Repository interface {
	Create(ctx context.Context, userID int64, params CreatePetParams) (*Pet, error)
	GetByID(ctx context.Context, id int64) (*Pet, error)
	ListByUser(ctx context.Context, userID int64) ([]*Pet, error)
	Update(ctx context.Context, id int64, params CreatePetParams) (*Pet, error)
	UpdateStatus(ctx context.Context, id int64, status string) error
	Delete(ctx context.Context, id int64) error
}

// VCodeChecker verifies a one-time code (for pet deletion).
type VCodeChecker interface {
	CheckAndConsume(ctx context.Context, target, code string) error
}

// UserLookup resolves the caller's email/phone for code verification.
type UserLookup interface {
	ContactTarget(ctx context.Context, userID int64) (string, error)
}

// Service is the pet business-logic interface.
type Service interface {
	Create(ctx context.Context, userID int64, params CreatePetParams) (*Pet, error)
	Get(ctx context.Context, id int64) (*Pet, error)
	ListByUser(ctx context.Context, userID int64) ([]*Pet, error)
	Update(ctx context.Context, userID, petID int64, params CreatePetParams) (*Pet, error)
	UpdateStatus(ctx context.Context, userID, petID int64, status string) error
	Delete(ctx context.Context, userID, petID int64, vcode string) error
	// VerifyOwnership returns nil if petID belongs to userID (修复问题1).
	// Used by lostpet.Publish to confirm the pet belongs to the caller before
	// publishing a lost record for it.
	VerifyOwnership(ctx context.Context, userID, petID int64) error
}

// service implements Service.
type service struct {
	repo   Repository
	vcode  VCodeChecker
	lookup UserLookup
}

// NewService constructs a pet Service.
func NewService(repo Repository) Service {
	return &service{repo: repo}
}

// NewServiceWithVCode enables confirmation-code verification on delete.
func NewServiceWithVCode(repo Repository, vcode VCodeChecker, lookup UserLookup) Service {
	return &service{repo: repo, vcode: vcode, lookup: lookup}
}

func (s *service) Create(ctx context.Context, userID int64, params CreatePetParams) (*Pet, error) {
	return s.repo.Create(ctx, userID, params)
}

func (s *service) Get(ctx context.Context, id int64) (*Pet, error) {
	return s.repo.GetByID(ctx, id)
}

func (s *service) ListByUser(ctx context.Context, userID int64) ([]*Pet, error) {
	return s.repo.ListByUser(ctx, userID)
}

// Update enforces ownership: the pet must belong to userID before mutating.
// 修复问题1/7: ownership check using real ctx userID.
func (s *service) Update(ctx context.Context, userID, petID int64, params CreatePetParams) (*Pet, error) {
	existing, err := s.repo.GetByID(ctx, petID)
	if err != nil {
		return nil, err
	}
	if existing.UserID != userID {
		return nil, ErrForbidden
	}
	return s.repo.Update(ctx, petID, params)
}

func (s *service) UpdateStatus(ctx context.Context, userID, petID int64, status string) error {
	existing, err := s.repo.GetByID(ctx, petID)
	if err != nil {
		return err
	}
	if existing.UserID != userID {
		return ErrForbidden
	}
	return s.repo.UpdateStatus(ctx, petID, status)
}

func (s *service) Delete(ctx context.Context, userID, petID int64, vcode string) error {
	existing, err := s.repo.GetByID(ctx, petID)
	if err != nil {
		return err
	}
	if existing.UserID != userID {
		return ErrForbidden
	}
	if vcode == "" || s.vcode == nil || s.lookup == nil {
		return ErrInvalidVCode
	}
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
	return s.repo.Delete(ctx, petID)
}

// VerifyOwnership returns nil if petID belongs to userID.
// 修复问题1: cross-module ownership check used by lostpet.Publish.
func (s *service) VerifyOwnership(ctx context.Context, userID, petID int64) error {
	existing, err := s.repo.GetByID(ctx, petID)
	if err != nil {
		return err
	}
	if existing.UserID != userID {
		return ErrForbidden
	}
	return nil
}
