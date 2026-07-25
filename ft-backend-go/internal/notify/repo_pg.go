package notify

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the notify Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed notify repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

// SavePushMessage persists an official push message for later replay via the
// GET /v1/push_msg/{pid} endpoint.
func (r *pgRepo) SavePushMessage(ctx context.Context, pid string, userID int64, msg PushMessage, ts int64) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO push_messages (pid, user_id, title, text, image_url, ts)
		 VALUES ($1, $2, $3, $4, $5, $6)`,
		pid, nullableUID(userID), msg.Title, msg.Text, msg.ImageURL, ts)
	if err != nil {
		return fmt.Errorf("notify save push message: %w", err)
	}
	return nil
}

// ListPushMessages returns a page of persisted push messages for a device pid,
// newest first.
func (r *pgRepo) ListPushMessages(ctx context.Context, pid string, page, size int) ([]*PushMessage, error) {
	if page < 1 {
		page = 1
	}
	if size < 10 {
		size = 10
	}
	if size > 50 {
		size = 50
	}
	offset := (page - 1) * size

	rows, err := r.pool.Query(ctx,
		`SELECT title, text, image_url
		 FROM push_messages
		 WHERE pid = $1
		 ORDER BY ts DESC
		 LIMIT $2 OFFSET $3`, pid, size, offset)
	if err != nil {
		return nil, fmt.Errorf("notify list push messages: %w", err)
	}
	defer rows.Close()

	var out []*PushMessage
	for rows.Next() {
		m := &PushMessage{}
		if err := rows.Scan(&m.Title, &m.Text, &m.ImageURL); err != nil {
			return nil, fmt.Errorf("notify list push messages scan: %w", err)
		}
		out = append(out, m)
	}
	return out, rows.Err()
}

// nullableUID returns a *int64 to insert NULL when userID is 0 (official
// broadcasts that target no specific user).
func nullableUID(uid int64) interface{} {
	if uid == 0 {
		return nil
	}
	return uid
}
