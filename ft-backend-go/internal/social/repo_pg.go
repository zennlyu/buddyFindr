package social

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the social Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed social repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

// Follow inserts a (pet_id, friend_pet_id) row. ON CONFLICT DO NOTHING makes
// repeated follow calls idempotent.
func (r *pgRepo) Follow(ctx context.Context, petID, friendPetID int64) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO follows (pet_id, friend_pet_id) VALUES ($1, $2)
		 ON CONFLICT (pet_id, friend_pet_id) DO NOTHING`, petID, friendPetID)
	if err != nil {
		return fmt.Errorf("follow: %w", err)
	}
	return nil
}

// Unfollow deletes the (pet_id, friend_pet_id) row.
func (r *pgRepo) Unfollow(ctx context.Context, petID, friendPetID int64) error {
	_, err := r.pool.Exec(ctx,
		`DELETE FROM follows WHERE pet_id = $1 AND friend_pet_id = $2`,
		petID, friendPetID)
	if err != nil {
		return fmt.Errorf("unfollow: %w", err)
	}
	return nil
}

// ListFollowing returns the pets this pet follows, enriched with pet/user
// metadata and the latest GPS point (lo/la) of the followed pet.
func (r *pgRepo) ListFollowing(ctx context.Context, petID int64) ([]*Follow, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT f.friend_pet_id, COALESCE(p.name,''), COALESCE(p.avt,''), COALESCE(p.breed,''),
		        u.id, COALESCE(u.name,''),
		        COALESCE(ST_X(g.geom::geometry),0), COALESCE(ST_Y(g.geom::geometry),0)
		 FROM follows f
		 JOIN pets p ON p.id = f.friend_pet_id
		 JOIN users u ON u.id = p.user_id
		 LEFT JOIN LATERAL (
		     SELECT geom FROM gps_points WHERE pet_id = f.friend_pet_id ORDER BY ts DESC LIMIT 1
		 ) g ON true
		 WHERE f.pet_id = $1
		 ORDER BY f.created_at DESC`, petID)
	if err != nil {
		return nil, fmt.Errorf("list following: %w", err)
	}
	defer rows.Close()
	return scanFollows(rows)
}

// ListFollowers returns the pets that follow this pet, with the same metadata.
func (r *pgRepo) ListFollowers(ctx context.Context, petID int64) ([]*Follow, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT f.pet_id, COALESCE(p.name,''), COALESCE(p.avt,''), COALESCE(p.breed,''),
		        u.id, COALESCE(u.name,''),
		        COALESCE(ST_X(g.geom::geometry),0), COALESCE(ST_Y(g.geom::geometry),0)
		 FROM follows f
		 JOIN pets p ON p.id = f.pet_id
		 JOIN users u ON u.id = p.user_id
		 LEFT JOIN LATERAL (
		     SELECT geom FROM gps_points WHERE pet_id = f.pet_id ORDER BY ts DESC LIMIT 1
		 ) g ON true
		 WHERE f.friend_pet_id = $1
		 ORDER BY f.created_at DESC`, petID)
	if err != nil {
		return nil, fmt.Errorf("list followers: %w", err)
	}
	defer rows.Close()
	return scanFollows(rows)
}

// Block inserts a (pet_id, blocked_pet_id) row. ON CONFLICT DO NOTHING.
func (r *pgRepo) Block(ctx context.Context, petID, blockedPetID int64) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO blocks (pet_id, blocked_pet_id) VALUES ($1, $2)
		 ON CONFLICT (pet_id, blocked_pet_id) DO NOTHING`, petID, blockedPetID)
	if err != nil {
		return fmt.Errorf("block: %w", err)
	}
	return nil
}

// Unblock deletes the (pet_id, blocked_pet_id) row.
func (r *pgRepo) Unblock(ctx context.Context, petID, blockedPetID int64) error {
	_, err := r.pool.Exec(ctx,
		`DELETE FROM blocks WHERE pet_id = $1 AND blocked_pet_id = $2`,
		petID, blockedPetID)
	if err != nil {
		return fmt.Errorf("unblock: %w", err)
	}
	return nil
}

// ListBlocked returns the pets this pet has blocked, with pet/user metadata.
func (r *pgRepo) ListBlocked(ctx context.Context, petID int64) ([]*Block, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT b.blocked_pet_id, COALESCE(p.name,''), COALESCE(p.avt,''),
		        u.id, COALESCE(u.name,'')
		 FROM blocks b
		 JOIN pets p ON p.id = b.blocked_pet_id
		 JOIN users u ON u.id = p.user_id
		 WHERE b.pet_id = $1
		 ORDER BY b.created_at DESC`, petID)
	if err != nil {
		return nil, fmt.Errorf("list blocked: %w", err)
	}
	defer rows.Close()
	var out []*Block
	for rows.Next() {
		b := &Block{}
		if err := rows.Scan(&b.BlockedPetID, &b.Name, &b.Avt, &b.UserID, &b.UserName); err != nil {
			return nil, fmt.Errorf("scan block: %w", err)
		}
		b.PetID = petID
		out = append(out, b)
	}
	return out, rows.Err()
}

// scanFollows scans a follows result set (with gps lo/la) into a []*Follow.
func scanFollows(rows pgxRows) ([]*Follow, error) {
	var out []*Follow
	for rows.Next() {
		f := &Follow{}
		if err := rows.Scan(&f.FriendPetID, &f.Name, &f.Avt, &f.Breed,
			&f.UserID, &f.UserName, &f.Lo, &f.La); err != nil {
			return nil, fmt.Errorf("scan follow: %w", err)
		}
		out = append(out, f)
	}
	return out, rows.Err()
}

// pgxRows is the subset of pgx.Rows used by scanFollows (kept local so tests
// can inject a fake without depending on pgx directly).
type pgxRows interface {
	Next() bool
	Scan(dest ...interface{}) error
	Err() error
}
