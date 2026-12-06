package lostpet

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface.
//
// 修复问题14: every geo query filters status='LOST' so found/returned pets
// are never surfaced by the nearby endpoint.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed lost-pet repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) Create(ctx context.Context, userID int64, params PublishParams) (*LostPet, error) {
	lp := &LostPet{UserID: userID, Status: StatusLost}
	var photos []string
	err := r.pool.QueryRow(ctx,
		`INSERT INTO lost_pets (pet_id, user_id, owner, zone, phone, email, avt, name, photos,
		                        title, info, reward, lost_ts, geom, status, share_track)
		 VALUES ($1, $2, NULLIF($3,''), NULLIF($4,''), NULLIF($5,''), NULLIF($6,''), NULLIF($7,''),
		         NULLIF($8,''), $9, NULLIF($10,''), NULLIF($11,''), $12, $13,
		         ST_MakePoint($14, $15)::geography, 'LOST', 1)
		 RETURNING id, pet_id, owner, zone, phone, email, avt, name, photos, title, info,
		               reward, lost_ts, ST_X(geom::geometry), ST_Y(geom::geometry), status`,
		params.PetID, userID, params.Owner, params.Zone, params.Phone, params.Email,
		params.Avt, params.Name, params.Photos, params.Title, params.Info, params.Reward,
		params.LostTS, params.Lo, params.La,
	).Scan(&lp.ID, &lp.PetID, &lp.Owner, &lp.Zone, &lp.Phone, &lp.Email, &lp.Avt, &lp.Name,
		&photos, &lp.Title, &lp.Info, &lp.Reward, &lp.LostTS, &lp.Lo, &lp.La, &lp.Status)
	if err != nil {
		return nil, fmt.Errorf("create lost pet: %w", err)
	}
	lp.Photos = photos
	return lp, nil
}

func (r *pgRepo) GetByPetID(ctx context.Context, petID int64) (*LostPet, error) {
	lp := &LostPet{}
	var photos []string
	err := r.pool.QueryRow(ctx,
		`SELECT id, pet_id, owner, zone, phone, email, avt, name, photos, title, info,
		        reward, lost_ts, ST_X(geom::geometry), ST_Y(geom::geometry), status
		 FROM lost_pets WHERE pet_id = $1 AND status = 'LOST'`, petID,
	).Scan(&lp.ID, &lp.PetID, &lp.Owner, &lp.Zone, &lp.Phone, &lp.Email, &lp.Avt, &lp.Name,
		&photos, &lp.Title, &lp.Info, &lp.Reward, &lp.LostTS, &lp.Lo, &lp.La, &lp.Status)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get lost pet: %w", err)
	}
	lp.Photos = photos
	return lp, nil
}

func (r *pgRepo) Delete(ctx context.Context, userID, petID int64) error {
	ct, err := r.pool.Exec(ctx,
		`DELETE FROM lost_pets WHERE pet_id = $1 AND user_id = $2`, petID, userID)
	if err != nil {
		return fmt.Errorf("delete lost pet: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// SetStatus updates the lost record's status, scoped to its owner.
func (r *pgRepo) SetStatus(ctx context.Context, userID, petID int64, status string) error {
	tag, err := r.pool.Exec(ctx,
		`UPDATE lost_pets SET status = $3 WHERE user_id = $1 AND pet_id = $2`,
		userID, petID, status)
	if err != nil {
		return fmt.Errorf("set lost pet status: %w", err)
	}
	if tag.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

func (r *pgRepo) ListByUser(ctx context.Context, userID int64) ([]*LostPet, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT id, pet_id, owner, zone, phone, email, avt, name, photos, title, info,
		        reward, lost_ts, ST_X(geom::geometry), ST_Y(geom::geometry), status
		 FROM lost_pets WHERE user_id = $1 AND status = 'LOST' ORDER BY lost_ts DESC`, userID)
	if err != nil {
		return nil, fmt.Errorf("list lost pets: %w", err)
	}
	defer rows.Close()
	return scanLostPetsNoDistance(rows)
}

// ListNearby runs the PostGIS ST_DWithin geo query.
// 修复问题14: filters status='LOST' so found/returned pets never appear.
// 返回的 distance 字段单位为 km（ST_Distance 返回米，除以 1000）。
func (r *pgRepo) ListNearby(ctx context.Context, params NearbyParams) ([]*LostPet, error) {
	radiusMeters := params.Radius * 1000 // km → m
	limit := params.Limit
	if limit <= 0 {
		limit = 50
	}
	rows, err := r.pool.Query(ctx,
		`SELECT id, pet_id, owner, zone, phone, email, avt, name, photos, title, info,
		        reward, lost_ts, ST_X(geom::geometry), ST_Y(geom::geometry), status,
		        ST_Distance(geom, ST_MakePoint($1, $2)::geography) / 1000.0
		 FROM lost_pets
		 WHERE status = 'LOST' AND ST_DWithin(geom, ST_MakePoint($1, $2)::geography, $3)
		 ORDER BY ST_Distance(geom, ST_MakePoint($1, $2)::geography) ASC
		 LIMIT $4 OFFSET $5`,
		params.Lo, params.La, radiusMeters, limit, params.Offset)
	if err != nil {
		return nil, fmt.Errorf("list nearby lost pets: %w", err)
	}
	defer rows.Close()
	return scanLostPets(rows)
}

// scanLostPets scans a multi-row result into a slice.
func scanLostPets(rows pgx.Rows) ([]*LostPet, error) {
	var out []*LostPet
	for rows.Next() {
		lp := &LostPet{}
		var photos []string
		if err := rows.Scan(&lp.ID, &lp.PetID, &lp.Owner, &lp.Zone, &lp.Phone, &lp.Email,
			&lp.Avt, &lp.Name, &photos, &lp.Title, &lp.Info, &lp.Reward, &lp.LostTS,
			&lp.Lo, &lp.La, &lp.Status, &lp.Distance); err != nil {
			return nil, fmt.Errorf("scan lost pet: %w", err)
		}
		lp.Photos = photos
		out = append(out, lp)
	}
	return out, rows.Err()
}

// scanLostPetsNoDistance scans rows that do NOT include the distance column
// (used by GetByPetID / ListByUser where distance is not computed).
func scanLostPetsNoDistance(rows pgx.Rows) ([]*LostPet, error) {
	var out []*LostPet
	for rows.Next() {
		lp := &LostPet{}
		var photos []string
		if err := rows.Scan(&lp.ID, &lp.PetID, &lp.Owner, &lp.Zone, &lp.Phone, &lp.Email,
			&lp.Avt, &lp.Name, &photos, &lp.Title, &lp.Info, &lp.Reward, &lp.LostTS,
			&lp.Lo, &lp.La, &lp.Status); err != nil {
			return nil, fmt.Errorf("scan lost pet: %w", err)
		}
		lp.Photos = photos
		out = append(out, lp)
	}
	return out, rows.Err()
}

// Collect inserts a (userID, petID) row into lost_collections.
// Uses ON CONFLICT DO NOTHING so re-collecting is idempotent.
func (r *pgRepo) Collect(ctx context.Context, userID, petID int64) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO lost_collections (user_id, pet_id) VALUES ($1, $2)
		 ON CONFLICT (user_id, pet_id) DO NOTHING`,
		userID, petID)
	if err != nil {
		return fmt.Errorf("collect lost pet: %w", err)
	}
	return nil
}

// Uncollect removes a (userID, petID) row from lost_collections.
func (r *pgRepo) Uncollect(ctx context.Context, userID, petID int64) error {
	ct, err := r.pool.Exec(ctx,
		`DELETE FROM lost_collections WHERE user_id = $1 AND pet_id = $2`,
		userID, petID)
	if err != nil {
		return fmt.Errorf("uncollect lost pet: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// ListCollections returns the user's collected lost-pet records, each
// annotated with the distance (km) from the viewer's location.
// Only status='LOST' records are returned (修复问题14).
func (r *pgRepo) ListCollections(ctx context.Context, userID int64, lo, la float64, limit, offset int) ([]*LostPet, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT lp.id, lp.pet_id, lp.owner, lp.zone, lp.phone, lp.email, lp.avt, lp.name,
		        lp.photos, lp.title, lp.info, lp.reward, lp.lost_ts,
		        ST_X(lp.geom::geometry), ST_Y(lp.geom::geometry), lp.status,
		        ST_Distance(lp.geom, ST_MakePoint($2, $3)::geography) / 1000.0
		 FROM lost_collections lc
		 JOIN lost_pets lp ON lp.pet_id = lc.pet_id
		 WHERE lc.user_id = $1 AND lp.status = 'LOST'
		 ORDER BY lc.created_at DESC
		 LIMIT $4 OFFSET $5`,
		userID, lo, la, limit, offset)
	if err != nil {
		return nil, fmt.Errorf("list collected lost pets: %w", err)
	}
	defer rows.Close()
	return scanLostPets(rows)
}
