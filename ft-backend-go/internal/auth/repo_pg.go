package auth

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface.
// 修复问题2: password column is nullable; the User.Password pointer reflects NULL.
// 修复问题3: GetUserByThirdParty keys on (channel, third_party_id), the stable sub.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed auth repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) GetUserByPhone(ctx context.Context, fullPhone string) (*User, error) {
	return r.scanUser(ctx, `SELECT id, name, email, phone, password, has_pwd, zone,
	                        third_party_id, third_party_channel
	                        FROM users WHERE phone = $1`, fullPhone)
}

func (r *pgRepo) GetUserByEmail(ctx context.Context, email string) (*User, error) {
	return r.scanUser(ctx, `SELECT id, name, email, phone, password, has_pwd, zone,
	                        third_party_id, third_party_channel
	                        FROM users WHERE email = $1`, email)
}

func (r *pgRepo) GetUserByThirdParty(ctx context.Context, channel int, thirdPartyID string) (*User, error) {
	return r.scanUser(ctx, `SELECT id, name, email, phone, password, has_pwd, zone,
	                        third_party_id, third_party_channel
	                        FROM users WHERE third_party_channel = $1 AND third_party_id = $2
	                          AND third_party_id IS NOT NULL`,
		channel, thirdPartyID)
}

func (r *pgRepo) GetUserByUserID(ctx context.Context, userID int64) (*User, error) {
	return r.scanUser(ctx, `SELECT id, name, email, phone, password, has_pwd, zone,
	                        third_party_id, third_party_channel
	                        FROM users WHERE id = $1`, userID)
}

func (r *pgRepo) CreateUser(ctx context.Context, params CreateUserParams) (*User, error) {
	return r.scanUser(ctx, `INSERT INTO users (name, email, phone, password, avt, zone, has_pwd,
	                           third_party_id, third_party_channel)
	                       VALUES ($1, $2, $3, $4, NULL, $5, $6, $7, $8)
	                       RETURNING id, name, email, phone, password, has_pwd, zone,
	                                 third_party_id, third_party_channel`,
		params.Name, params.Email, params.Phone, params.Password,
		params.Zone, params.Password != nil, params.ThirdPartyID, params.ThirdPartyChannel)
}

func (r *pgRepo) UpdateUserPassword(ctx context.Context, userID int64, hashed string) error {
	_, err := r.pool.Exec(ctx,
		`UPDATE users SET password = $1, has_pwd = TRUE, updated_at = now() WHERE id = $2`,
		hashed, userID)
	if err != nil {
		return fmt.Errorf("update user password: %w", err)
	}
	return nil
}

// EmailExists returns true if a user is already registered with the email.
// 修复问题1/8: check_email endpoint deduplication.
func (r *pgRepo) EmailExists(ctx context.Context, email string) (bool, error) {
	var exists bool
	err := r.pool.QueryRow(ctx,
		`SELECT EXISTS(SELECT 1 FROM users WHERE email = $1)`, email).Scan(&exists)
	if err != nil {
		return false, fmt.Errorf("check email exists: %w", err)
	}
	return exists, nil
}

// scanUser scans a single user row, mapping pgx.ErrNoRows to ErrUserNotFound.
func (r *pgRepo) scanUser(ctx context.Context, query string, args ...interface{}) (*User, error) {
	u := &User{}
	err := r.pool.QueryRow(ctx, query, args...).Scan(
		&u.ID, &u.Name, &u.Email, &u.Phone, &u.Password, &u.HasPwd, &u.Zone,
		&u.ThirdPartyID, &u.ThirdPartyChannel,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrUserNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("scan user: %w", err)
	}
	return u, nil
}
