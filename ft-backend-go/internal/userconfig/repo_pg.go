package userconfig

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface for
// user configuration (lang/measure/push prefs). The zones/breeds/avatars
// lookups live in their own modules (internal/{zone,breed,avatar}).
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed config repository. The list
// methods (ListAvatars/ListBreeds/ListZones) are NOT supported here — mount
// the dedicated avatar/breed/zone handlers for those endpoints.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

// GetUserConfig loads a user's app configuration.
func (r *pgRepo) GetUserConfig(ctx context.Context, userID int64) (*UserConfig, error) {
	cfg := &UserConfig{}
	err := r.pool.QueryRow(ctx,
		`SELECT COALESCE(lang,'en_US'), COALESCE(measure,1), COALESCE(recv_offical,1), COALESCE(recv_chat,1)
		 FROM users WHERE id = $1`, userID,
	).Scan(&cfg.Lang, &cfg.Measure, &cfg.RecvOffical, &cfg.RecvChat)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get user config: %w", err)
	}
	return cfg, nil
}

// UpdateUserConfig persists the user's app configuration.
func (r *pgRepo) UpdateUserConfig(ctx context.Context, userID int64, cfg UserConfig) error {
	ct, err := r.pool.Exec(ctx,
		`UPDATE users
		    SET lang = $2, measure = $3, recv_offical = $4, recv_chat = $5, updated_at = now()
		  WHERE id = $1`,
		userID, cfg.Lang, cfg.Measure, cfg.RecvOffical, cfg.RecvChat)
	if err != nil {
		return fmt.Errorf("update user config: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// The list endpoints are owned by internal/{avatar,breed,zone}. These stubs
// exist only so pgRepo satisfies the Repository interface for callers that
// still reference them; they should not be routed.
func (r *pgRepo) ListAvatars(ctx context.Context) ([]*Avatar, error) {
	return nil, errors.New("avatars served by internal/avatar module")
}
func (r *pgRepo) ListBreeds(ctx context.Context, lang string) (map[int][]*Breed, error) {
	return nil, errors.New("breeds served by internal/breed module")
}
func (r *pgRepo) ListZones(ctx context.Context) ([]*Zone, error) {
	return nil, errors.New("zones served by internal/zone module")
}

// ErrNotFound is returned when the user does not exist.
var ErrNotFound = errors.New("config not found")
