// Package config implements user configuration (lang/measure/push prefs),
// system avatars, breeds, and zones lookups.
package userconfig

import (
	"context"
)

// UserConfig is the per-user app configuration.
type UserConfig struct {
	Lang        string `json:"lang"`
	Measure     int    `json:"measure"`
	RecvOffical int    `json:"recv_offical"`
	RecvChat    int    `json:"recv_chat"`
}

// Avatar is a system avatar entry.
type Avatar struct {
	Category string `json:"categ"`
	Path     string `json:"avts"`
}

// Breed is a pet breed entry.
type Breed struct {
	ID     int64  `json:"id"`
	Family int    `json:"family"` // 0:猫; 1:狗
	Breed  string `json:"breed"`
}

// Zone is a supported phone zone.
type Zone struct {
	Zone string `json:"zone"`
	En   string `json:"en"`
	Zh   string `json:"zh"`
}

// Repository is the storage interface.
type Repository interface {
	GetUserConfig(ctx context.Context, userID int64) (*UserConfig, error)
	UpdateUserConfig(ctx context.Context, userID int64, cfg UserConfig) error
	ListAvatars(ctx context.Context) ([]*Avatar, error)
	ListBreeds(ctx context.Context, lang string) (map[int][]*Breed, error) // keyed by family
	ListZones(ctx context.Context) ([]*Zone, error)
}

// Service is the config business-logic interface.
type Service interface {
	GetUserConfig(ctx context.Context, userID int64) (*UserConfig, error)
	UpdateUserConfig(ctx context.Context, userID int64, cfg UserConfig) error
	ListAvatars(ctx context.Context) ([]*Avatar, error)
	ListBreeds(ctx context.Context, lang string) (map[int][]*Breed, error)
	ListZones(ctx context.Context) ([]*Zone, error)
}

// service implements Service.
type service struct {
	repo Repository
}

// NewService constructs a config Service.
func NewService(repo Repository) Service {
	return &service{repo: repo}
}

func (s *service) GetUserConfig(ctx context.Context, userID int64) (*UserConfig, error) {
	return s.repo.GetUserConfig(ctx, userID)
}

func (s *service) UpdateUserConfig(ctx context.Context, userID int64, cfg UserConfig) error {
	return s.repo.UpdateUserConfig(ctx, userID, cfg)
}

func (s *service) ListAvatars(ctx context.Context) ([]*Avatar, error) {
	return s.repo.ListAvatars(ctx)
}

func (s *service) ListBreeds(ctx context.Context, lang string) (map[int][]*Breed, error) {
	return s.repo.ListBreeds(ctx, lang)
}

func (s *service) ListZones(ctx context.Context) ([]*Zone, error) {
	return s.repo.ListZones(ctx)
}
