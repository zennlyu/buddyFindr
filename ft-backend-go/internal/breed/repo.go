package breed

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed breed repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) List(ctx context.Context) ([]Breed, error) {
	rows, err := r.pool.Query(ctx, `SELECT id, family, breed_zh, breed_en FROM breeds ORDER BY family, id`)
	if err != nil {
		return nil, fmt.Errorf("query breeds: %w", err)
	}
	defer rows.Close()

	var out []Breed
	for rows.Next() {
		var b Breed
		if err := rows.Scan(&b.ID, &b.Family, &b.BreedZh, &b.BreedEn); err != nil {
			return nil, fmt.Errorf("scan breed: %w", err)
		}
		out = append(out, b)
	}
	return out, rows.Err()
}
