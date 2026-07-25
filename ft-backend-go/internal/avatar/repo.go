package avatar

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed avatar repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) List(ctx context.Context) ([]Avatar, error) {
	rows, err := r.pool.Query(ctx, `SELECT id, category, path FROM avatars ORDER BY category, id`)
	if err != nil {
		return nil, fmt.Errorf("query avatars: %w", err)
	}
	defer rows.Close()

	var out []Avatar
	for rows.Next() {
		var a Avatar
		if err := rows.Scan(&a.ID, &a.Category, &a.Path); err != nil {
			return nil, fmt.Errorf("scan avatar: %w", err)
		}
		out = append(out, a)
	}
	return out, rows.Err()
}
