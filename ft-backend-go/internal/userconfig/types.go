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
