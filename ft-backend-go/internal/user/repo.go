package user

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed user repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

// GetByID loads a user profile. Returns ErrNotFound if absent.
func (r *pgRepo) GetByID(ctx context.Context, id int64) (*UserProfile, error) {
	p := &UserProfile{}
	var phone, email, birthday, zone *string
	err := r.pool.QueryRow(ctx,
		`SELECT id, COALESCE(name,''), COALESCE(avt,''), phone, email, birthday, zone, has_pwd
		 FROM users WHERE id = $1`, id,
	).Scan(&p.ID, &p.Name, &p.Avt, &phone, &email, &birthday, &zone, &p.HasPwd)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get user by id: %w", err)
	}
	if phone != nil {
		p.Phone = *phone
	}
	if email != nil {
		p.Email = *email
	}
	if birthday != nil {
		p.Birthday = *birthday
	}
	if zone != nil {
		p.Zone = *zone
	}
	return p, nil
}

// UpdateProfile updates mutable profile fields and returns the new row.
func (r *pgRepo) UpdateProfile(ctx context.Context, id int64, params UpdateProfileParams) (*UserProfile, error) {
	var birthday *string
	if params.Birthday != nil && *params.Birthday != "" {
		birthday = params.Birthday
	}
	p := &UserProfile{}
	var phone, email, bday, zone *string
	err := r.pool.QueryRow(ctx,
		`UPDATE users
		    SET name = COALESCE($2, name),
		        avt  = COALESCE($3, avt),
		        phone = COALESCE($4, phone),
		        email = COALESCE($5, email),
		        birthday = COALESCE($6, birthday),
		        zone = COALESCE($7, zone),
		        updated_at = now()
		  WHERE id = $1
		  RETURNING id, COALESCE(name,''), COALESCE(avt,''), phone, email, birthday, zone, has_pwd`,
		id, params.Name, params.Avt, params.Phone, params.Email, birthday, params.Zone,
	).Scan(&p.ID, &p.Name, &p.Avt, &phone, &email, &bday, &zone, &p.HasPwd)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("update user profile: %w", err)
	}
	if phone != nil {
		p.Phone = *phone
	}
	if email != nil {
		p.Email = *email
	}
	if bday != nil {
		p.Birthday = *bday
	}
	if zone != nil {
		p.Zone = *zone
	}
	return p, nil
}

// UpdatePassword stores a new (hashed) password and flips has_pwd.
func (r *pgRepo) UpdatePassword(ctx context.Context, id int64, hashed string) error {
	ct, err := r.pool.Exec(ctx,
		`UPDATE users SET password = $1, has_pwd = TRUE, updated_at = now() WHERE id = $2`,
		hashed, id)
	if err != nil {
		return fmt.Errorf("update user password: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// GetPasswordHash returns the stored bcrypt hash for the user, or nil if no
// password is set. Used by Service.UpdatePassword to verify the old password.
func (r *pgRepo) GetPasswordHash(ctx context.Context, id int64) (*string, error) {
	var hash *string
	err := r.pool.QueryRow(ctx,
		`SELECT password FROM users WHERE id = $1`, id).Scan(&hash)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get user password hash: %w", err)
	}
	return hash, nil
}

// UpsertFCMToken inserts or updates the FCM token for (userID, pid) in the
// devices table. Implements PUT /v1/fcm_token.
func (r *pgRepo) UpsertFCMToken(ctx context.Context, userID int64, params FCMTokenParams) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO devices (user_id, pid, platform, fcm_token)
		 VALUES ($1, $2, $3, NULLIF($4,''))
		 ON CONFLICT (user_id, pid) DO UPDATE
		   SET platform = EXCLUDED.platform,
		       fcm_token = EXCLUDED.fcm_token,
		       updated_at = now()`,
		userID, params.PID, params.Platform, params.Token)
	if err != nil {
		return fmt.Errorf("upsert fcm token: %w", err)
	}
	return nil
}

// Delete removes a user account (cascade deletes owned resources).
func (r *pgRepo) Delete(ctx context.Context, id int64) error {
	ct, err := r.pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, id)
	if err != nil {
		return fmt.Errorf("delete user: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// UpdateWifi overwrites the wifis JSONB column on the user's collars.
// 修复问题: 最多 3 个，每次执行覆盖。cid 非空时跳过该 cid（已配网）。
// When cid is empty, all of the user's collars are updated; otherwise all
// collars EXCEPT the named one are updated (it is already provisioned).
func (r *pgRepo) UpdateWifi(ctx context.Context, userID int64, params UpdateWifiParams) error {
	payload, err := json.Marshal(params.Wifis)
	if err != nil {
		return fmt.Errorf("marshal wifis: %w", err)
	}
	var query string
	var args []interface{}
	if params.CID == "" {
		query = `UPDATE collars SET wifis = $2, updated_at = now() WHERE user_id = $1`
		args = []interface{}{userID, payload}
	} else {
		// cid 不为空：该 cid 已配网，跳过它；其余项圈同步。
		query = `UPDATE collars SET wifis = $2, updated_at = now()
		          WHERE user_id = $1 AND cid <> $3`
		args = []interface{}{userID, payload, params.CID}
	}
	if _, err := r.pool.Exec(ctx, query, args...); err != nil {
		return fmt.Errorf("update wifis: %w", err)
	}
	return nil
}

// UpdateHotspot overwrites the hotspots JSONB column on the user's collars.
// 修复问题: 最多 3 个，每次执行覆盖。
func (r *pgRepo) UpdateHotspot(ctx context.Context, userID int64, params UpdateHotspotParams) error {
	payload, err := json.Marshal(params.Hotspots)
	if err != nil {
		return fmt.Errorf("marshal hotspots: %w", err)
	}
	if _, err := r.pool.Exec(ctx,
		`UPDATE collars SET hotspots = $2, updated_at = now() WHERE user_id = $1`,
		userID, payload); err != nil {
		return fmt.Errorf("update hotspots: %w", err)
	}
	return nil
}
