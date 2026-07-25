package pet

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed pet repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) Create(ctx context.Context, userID int64, params CreatePetParams) (*Pet, error) {
	p := &Pet{UserID: userID}
	var photos []string
	err := r.pool.QueryRow(ctx,
		`INSERT INTO pets (user_id, name, avt, birthday, gender, breed, weight, cert, family, photos, status)
		 VALUES ($1, $2, $3, NULLIF($4,''), $5, $6, $7, $8, $9, $10, $11)
		 RETURNING id, name, avt, COALESCE(to_char(birthday,'YYYY-MM-DD'),''), gender, breed, weight, cert, family, photos, status`,
		userID, params.Name, nullableStr(params.Avt), params.Birthday, params.Gender,
		params.Breed, params.Weight, params.Cert, params.Family, params.Photos, "",
	).Scan(&p.ID, &p.Name, &p.Avt, &p.Birthday, &p.Gender, &p.Breed, &p.Weight, &p.Cert, &p.Family, &photos, &p.Status)
	if err != nil {
		return nil, fmt.Errorf("create pet: %w", err)
	}
	p.Photos = photos
	return p, nil
}

func (r *pgRepo) GetByID(ctx context.Context, id int64) (*Pet, error) {
	p := &Pet{}
	var photos []string
	err := r.pool.QueryRow(ctx,
		`SELECT id, user_id, COALESCE(name,''), COALESCE(avt,''),
		        COALESCE(to_char(birthday,'YYYY-MM-DD'),''), COALESCE(gender,0),
		        COALESCE(breed,''), COALESCE(weight,0), COALESCE(cert,''),
		        COALESCE(family,0), photos, COALESCE(status,'')
		 FROM pets WHERE id = $1`, id,
	).Scan(&p.ID, &p.UserID, &p.Name, &p.Avt, &p.Birthday, &p.Gender, &p.Breed, &p.Weight, &p.Cert, &p.Family, &photos, &p.Status)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get pet: %w", err)
	}
	p.Photos = photos
	return p, nil
}

func (r *pgRepo) ListByUser(ctx context.Context, userID int64) ([]*Pet, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT id, user_id, COALESCE(name,''), COALESCE(avt,''),
		        COALESCE(to_char(birthday,'YYYY-MM-DD'),''), COALESCE(gender,0),
		        COALESCE(breed,''), COALESCE(weight,0), COALESCE(cert,''),
		        COALESCE(family,0), photos, COALESCE(status,'')
		 FROM pets WHERE user_id = $1 ORDER BY created_at DESC`, userID)
	if err != nil {
		return nil, fmt.Errorf("list pets: %w", err)
	}
	defer rows.Close()

	var out []*Pet
	for rows.Next() {
		p := &Pet{}
		var photos []string
		if err := rows.Scan(&p.ID, &p.UserID, &p.Name, &p.Avt, &p.Birthday, &p.Gender, &p.Breed, &p.Weight, &p.Cert, &p.Family, &photos, &p.Status); err != nil {
			return nil, fmt.Errorf("scan pet: %w", err)
		}
		p.Photos = photos
		out = append(out, p)
	}
	return out, rows.Err()
}

func (r *pgRepo) Update(ctx context.Context, id int64, params CreatePetParams) (*Pet, error) {
	p := &Pet{}
	var photos []string
	err := r.pool.QueryRow(ctx,
		`UPDATE pets
		    SET name = $2, avt = $3, birthday = NULLIF($4,''), gender = $5, breed = $6,
		        weight = $7, cert = $8, family = $9, photos = $10, updated_at = now()
		  WHERE id = $1
		  RETURNING id, user_id, COALESCE(name,''), COALESCE(avt,''),
		            COALESCE(to_char(birthday,'YYYY-MM-DD'),''), COALESCE(gender,0),
		            COALESCE(breed,''), COALESCE(weight,0), COALESCE(cert,''),
		            COALESCE(family,0), photos, COALESCE(status,'')`,
		id, params.Name, nullableStr(params.Avt), params.Birthday, params.Gender,
		params.Breed, params.Weight, params.Cert, params.Family, params.Photos,
	).Scan(&p.ID, &p.UserID, &p.Name, &p.Avt, &p.Birthday, &p.Gender, &p.Breed, &p.Weight, &p.Cert, &p.Family, &photos, &p.Status)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("update pet: %w", err)
	}
	p.Photos = photos
	return p, nil
}

func (r *pgRepo) UpdateStatus(ctx context.Context, id int64, status string) error {
	ct, err := r.pool.Exec(ctx, `UPDATE pets SET status = $2, updated_at = now() WHERE id = $1`, id, status)
	if err != nil {
		return fmt.Errorf("update pet status: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

func (r *pgRepo) Delete(ctx context.Context, id int64) error {
	ct, err := r.pool.Exec(ctx, `DELETE FROM pets WHERE id = $1`, id)
	if err != nil {
		return fmt.Errorf("delete pet: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// nullableStr returns nil for an empty string so the column keeps its value.
func nullableStr(s string) any {
	if s == "" {
		return nil
	}
	return s
}

// ErrNotFound is returned when a pet cannot be found.
var ErrNotFound = errors.New("pet not found")
