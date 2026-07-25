// Package social implements follow / block between pets.
package social

import (
	"context"
)

// Follow represents a follow relationship.
type Follow struct {
	PetID       int64   `json:"pet_id"`
	FriendPetID int64   `json:"friend_pet_id"`
	UserID      int64   `json:"userid"`
	UserName    string  `json:"user_name"`
	Name        string  `json:"name"`
	Avt         string  `json:"avt"`
	Breed       string  `json:"breed"`
	Lo          float64 `json:"lo"`
	La          float64 `json:"la"`
}

// Block represents a block relationship.
type Block struct {
	PetID        int64  `json:"pet_id"`
	BlockedPetID int64  `json:"friend_pet_id"`
	UserID       int64  `json:"userid"`
	UserName     string `json:"user_name"`
	Name         string `json:"name"`
	Avt          string `json:"avt"`
}

// Repository is the storage interface.
type Repository interface {
	Follow(ctx context.Context, petID, friendPetID int64) error
	Unfollow(ctx context.Context, petID, friendPetID int64) error
	ListFollowing(ctx context.Context, petID int64) ([]*Follow, error)
	ListFollowers(ctx context.Context, petID int64) ([]*Follow, error)
	Block(ctx context.Context, petID, blockedPetID int64) error
	Unblock(ctx context.Context, petID, blockedPetID int64) error
	ListBlocked(ctx context.Context, petID int64) ([]*Block, error)
}

// Service is the social business-logic interface.
type Service interface {
	Follow(ctx context.Context, petID, friendPetID int64) error
	Unfollow(ctx context.Context, petID, friendPetID int64) error
	ListFollowing(ctx context.Context, petID int64) ([]*Follow, error)
	ListFollowers(ctx context.Context, petID int64) ([]*Follow, error)
	Block(ctx context.Context, petID, blockedPetID int64) error
	Unblock(ctx context.Context, petID, blockedPetID int64) error
	ListBlocked(ctx context.Context, petID int64) ([]*Block, error)
}

// service implements Service.
type service struct {
	repo Repository
}

// NewService constructs a social Service.
func NewService(repo Repository) Service {
	return &service{repo: repo}
}

func (s *service) Follow(ctx context.Context, petID, friendPetID int64) error {
	if petID == friendPetID {
		return ErrSelfTarget
	}
	return s.repo.Follow(ctx, petID, friendPetID)
}

func (s *service) Unfollow(ctx context.Context, petID, friendPetID int64) error {
	return s.repo.Unfollow(ctx, petID, friendPetID)
}

func (s *service) ListFollowing(ctx context.Context, petID int64) ([]*Follow, error) {
	return s.repo.ListFollowing(ctx, petID)
}

func (s *service) ListFollowers(ctx context.Context, petID int64) ([]*Follow, error) {
	return s.repo.ListFollowers(ctx, petID)
}

func (s *service) Block(ctx context.Context, petID, blockedPetID int64) error {
	if petID == blockedPetID {
		return ErrSelfTarget
	}
	return s.repo.Block(ctx, petID, blockedPetID)
}

func (s *service) Unblock(ctx context.Context, petID, blockedPetID int64) error {
	return s.repo.Unblock(ctx, petID, blockedPetID)
}

func (s *service) ListBlocked(ctx context.Context, petID int64) ([]*Block, error) {
	return s.repo.ListBlocked(ctx, petID)
}
