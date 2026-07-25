package zone

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed zone repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) List(ctx context.Context) ([]Zone, error) {
	rows, err := r.pool.Query(ctx, `SELECT id, zone, en, zh FROM zones ORDER BY id`)
	if err != nil {
		return nil, fmt.Errorf("query zones: %w", err)
	}
	defer rows.Close()

	var out []Zone
	for rows.Next() {
		var z Zone
		if err := rows.Scan(&z.ID, &z.Zone, &z.En, &z.Zh); err != nil {
			return nil, fmt.Errorf("scan zone: %w", err)
		}
		out = append(out, z)
	}
	return out, rows.Err()
}
