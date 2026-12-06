package device

import (
	"context"
	"errors"
	"fmt"
	"strconv"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the Repository interface.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed device repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

func (r *pgRepo) Bind(ctx context.Context, params BindParams) (*Collar, error) {
	uid, err := strconv.ParseInt(params.UserID, 10, 64)
	if err != nil {
		return nil, fmt.Errorf("parse userid: %w", err)
	}
	c := &Collar{CID: params.CID, UserID: uid, PetID: params.PetID}
	var petID *string
	err = r.pool.QueryRow(ctx,
		`INSERT INTO collars (cid, user_id, pet_id)
		 VALUES ($1, $2, NULLIF($3,''))
		 RETURNING cid, user_id, COALESCE(pet_id::text,''), mode, battery, visible,
		               registered, network, version, wifis, hotspots, EXTRACT(EPOCH FROM bound_at)::bigint`,
		params.CID, uid, params.PetID,
	).Scan(&c.CID, &c.UserID, &petID, &c.Mode, &c.Battery, &c.Visible, &c.Registered,
		&c.Network, &c.Version, &c.Wifis, &c.Hotspots, &c.BoundAt)
	if err != nil {
		return nil, fmt.Errorf("bind collar: %w", err)
	}
	if petID != nil {
		c.PetID = *petID
	}
	return c, nil
}

func (r *pgRepo) GetByCID(ctx context.Context, cid string) (*Collar, error) {
	c := &Collar{}
	var petID *string
	err := r.pool.QueryRow(ctx,
		`SELECT cid, user_id, COALESCE(pet_id::text,''), mode, battery, visible,
		        registered, network, version, wifis, hotspots, EXTRACT(EPOCH FROM bound_at)::bigint
		 FROM collars WHERE cid = $1`, cid,
	).Scan(&c.CID, &c.UserID, &petID, &c.Mode, &c.Battery, &c.Visible, &c.Registered,
		&c.Network, &c.Version, &c.Wifis, &c.Hotspots, &c.BoundAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get collar: %w", err)
	}
	if petID != nil {
		c.PetID = *petID
	}
	return c, nil
}

func (r *pgRepo) ListByUser(ctx context.Context, userID int64) ([]*Collar, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT cid, user_id, COALESCE(pet_id::text,''), mode, battery, visible,
		        registered, network, version, wifis, hotspots, EXTRACT(EPOCH FROM bound_at)::bigint
		 FROM collars WHERE user_id = $1 ORDER BY bound_at DESC`, userID)
	if err != nil {
		return nil, fmt.Errorf("list collars: %w", err)
	}
	defer rows.Close()

	var out []*Collar
	for rows.Next() {
		c := &Collar{}
		var petID *string
		if err := rows.Scan(&c.CID, &c.UserID, &petID, &c.Mode, &c.Battery, &c.Visible,
			&c.Registered, &c.Network, &c.Version, &c.Wifis, &c.Hotspots, &c.BoundAt); err != nil {
			return nil, fmt.Errorf("scan collar: %w", err)
		}
		if petID != nil {
			c.PetID = *petID
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

func (r *pgRepo) SetMode(ctx context.Context, cid string, mode int) error {
	ct, err := r.pool.Exec(ctx, `UPDATE collars SET mode = $2, updated_at = now() WHERE cid = $1`, cid, mode)
	if err != nil {
		return fmt.Errorf("set collar mode: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

func (r *pgRepo) SetVisible(ctx context.Context, cid string, visible int) error {
	ct, err := r.pool.Exec(ctx, `UPDATE collars SET visible = $2, updated_at = now() WHERE cid = $1`, cid, visible)
	if err != nil {
		return fmt.Errorf("set collar visible: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

func (r *pgRepo) UpdateBattery(ctx context.Context, cid string, battery int) error {
	ct, err := r.pool.Exec(ctx, `UPDATE collars SET battery = $2, updated_at = now() WHERE cid = $1`, cid, battery)
	if err != nil {
		return fmt.Errorf("update collar battery: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

func (r *pgRepo) Unbind(ctx context.Context, cid string) error {
	ct, err := r.pool.Exec(ctx, `DELETE FROM collars WHERE cid = $1`, cid)
	if err != nil {
		return fmt.Errorf("unbind collar: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// ----------------------------------------------------------------------------
// GPS / track / pics / neighbours (L5)
// ----------------------------------------------------------------------------

// GetLatestGps returns the most recent gps_points row for a pet.
// Returns ErrNotFound if the pet has no GPS history.
func (r *pgRepo) GetLatestGps(ctx context.Context, petID int64) (*GpsPoint, error) {
	g := &GpsPoint{}
	err := r.pool.QueryRow(ctx,
		`SELECT gp.cid, ST_X(gp.geom::geometry), ST_Y(gp.geom::geometry),
		        COALESCE(gp.status,0), COALESCE(gp.mode,0), gp.ts
		 FROM gps_points gp
		 WHERE gp.pet_id = $1
		 ORDER BY gp.ts DESC
		 LIMIT 1`, petID,
	).Scan(&g.CID, &g.Longitude, &g.Latitude, &g.Status, &g.Mode, &g.TS)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get latest gps: %w", err)
	}
	return g, nil
}

// ListTrack returns track points for a pet newer than sinceTS (epoch seconds),
// ordered oldest → newest. Used by GET /v1/track/{pet_id}?duration=24.
func (r *pgRepo) ListTrack(ctx context.Context, petID int64, sinceTS int64) ([]*TrackPoint, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT ST_X(geom::geometry), ST_Y(geom::geometry), ts
		 FROM gps_points
		 WHERE pet_id = $1 AND ts > $2
		 ORDER BY ts ASC`, petID, sinceTS)
	if err != nil {
		return nil, fmt.Errorf("list track: %w", err)
	}
	defer rows.Close()
	var out []*TrackPoint
	for rows.Next() {
		tp := &TrackPoint{}
		if err := rows.Scan(&tp.Longitude, &tp.Latitude, &tp.TS); err != nil {
			return nil, fmt.Errorf("scan track: %w", err)
		}
		out = append(out, tp)
	}
	return out, rows.Err()
}

// InsertPic persists a snapshot pic row and returns the stored record.
func (r *pgRepo) InsertPic(ctx context.Context, picID string, userID int64, cid string, path string, lo, la float64, ts int64) (*Pic, error) {
	p := &Pic{PicID: picID, UserID: userID, CID: cid, Path: path}
	err := r.pool.QueryRow(ctx,
		`INSERT INTO pics (pic_id, user_id, cid, path, lo, la, ts)
		 VALUES ($1, $2, NULLIF($3,''), $4, NULLIF($5,0), NULLIF($6,0), $7)
		 RETURNING pic_id, user_id, COALESCE(cid,''), path, COALESCE(lo,0), COALESCE(la,0), ts`,
		picID, userID, cid, path, lo, la, ts,
	).Scan(&p.PicID, &p.UserID, &p.CID, &p.Path, &p.Location.Lo, &p.Location.La, &p.Location.TS)
	if err != nil {
		return nil, fmt.Errorf("insert pic: %w", err)
	}
	return p, nil
}

// GetPic returns a single pic by its UUID pic_id.
func (r *pgRepo) GetPic(ctx context.Context, picID string) (*Pic, error) {
	p := &Pic{}
	err := r.pool.QueryRow(ctx,
		`SELECT pic_id, user_id, COALESCE(cid,''), path, COALESCE(lo,0), COALESCE(la,0), ts
		 FROM pics WHERE pic_id = $1`, picID,
	).Scan(&p.PicID, &p.UserID, &p.CID, &p.Path, &p.Location.Lo, &p.Location.La, &p.Location.TS)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get pic: %w", err)
	}
	return p, nil
}

// DeletePic removes a pic owned by userID. A pic owned by someone else is
// reported as not found so ownership is not leaked.
func (r *pgRepo) DeletePic(ctx context.Context, userID int64, picID string) error {
	ct, err := r.pool.Exec(ctx,
		`DELETE FROM pics WHERE pic_id = $1 AND user_id = $2`, picID, userID)
	if err != nil {
		return fmt.Errorf("delete pic: %w", err)
	}
	if ct.RowsAffected() == 0 {
		return ErrNotFound
	}
	return nil
}

// ListPics returns a paginated slice of the user's pics, optionally filtered
// by cid. PageNum is 1-based; PageSize is capped by the service.
func (r *pgRepo) ListPics(ctx context.Context, q PicQuery) ([]*Pic, error) {
	offset := (q.PageNum - 1) * q.PageSize
	rows, err := r.pool.Query(ctx,
		`SELECT pic_id, user_id, COALESCE(cid,''), path, COALESCE(lo,0), COALESCE(la,0), ts
		 FROM pics
		 WHERE user_id = $1 AND ($2 = '' OR cid = $2)
		 ORDER BY ts DESC
		 LIMIT $3 OFFSET $4`, q.UserID, q.CID, q.PageSize, offset)
	if err != nil {
		return nil, fmt.Errorf("list pics: %w", err)
	}
	defer rows.Close()
	var out []*Pic
	for rows.Next() {
		p := &Pic{}
		if err := rows.Scan(&p.PicID, &p.UserID, &p.CID, &p.Path, &p.Location.Lo, &p.Location.La, &p.Location.TS); err != nil {
			return nil, fmt.Errorf("scan pic: %w", err)
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

// ListNeighbours returns pets near (lo, la) within radius km whose collars are
// visible. Filters by family (required), breed, gender, age. Uses PostGIS
// ST_DWithin on the pet's latest gps_points row.
func (r *pgRepo) ListNeighbours(ctx context.Context, q NeighbourQuery) ([]*Neighbour, error) {
	radiusMeters := q.Radius * 1000 // km → m
	// We build the query dynamically because breed/gender/age are optional.
	// To avoid SQL injection, values are passed as parameters; only the
	// predicate text is conditional.
	query := `SELECT p.id, COALESCE(p.name,''), COALESCE(p.avt,''), COALESCE(p.status,''),
	                 u.id, COALESCE(u.recv_chat,1),
	                 gp.cid, ST_X(gp.geom::geometry), ST_Y(gp.geom::geometry)
	          FROM gps_points gp
	          JOIN collars c ON c.cid = gp.cid
	          JOIN pets p ON p.id = gp.pet_id
	          JOIN users u ON u.id = p.user_id
	          WHERE c.visible = 1
	            AND p.family = $1
	            AND ST_DWithin(gp.geom, ST_MakePoint($2, $3)::geography, $4)
	            AND gp.ts = (SELECT MAX(g2.ts) FROM gps_points g2 WHERE g2.pet_id = p.id)`
	args := []interface{}{q.Family, q.Lo, q.La, radiusMeters}
	if q.Breed != "" {
		args = append(args, q.Breed)
		query += ` AND p.breed = $` + strconv.Itoa(len(args))
	}
	if q.Gender != 0 {
		args = append(args, q.Gender)
		query += ` AND p.gender = $` + strconv.Itoa(len(args))
	}
	if q.MinAge > 0 {
		args = append(args, q.MinAge)
		query += ` AND (EXTRACT(YEAR FROM age(now(), p.birthday))) >= $` + strconv.Itoa(len(args))
	}
	if q.MaxAge > 0 {
		args = append(args, q.MaxAge)
		query += ` AND (EXTRACT(YEAR FROM age(now(), p.birthday))) <= $` + strconv.Itoa(len(args))
	}
	query += ` ORDER BY ST_Distance(gp.geom, ST_MakePoint($2, $3)::geography) ASC LIMIT 100`

	rows, err := r.pool.Query(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list neighbours: %w", err)
	}
	defer rows.Close()
	var out []*Neighbour
	for rows.Next() {
		n := &Neighbour{}
		var petID int64
		var userID int64
		if err := rows.Scan(&petID, &n.Pet.Name, &n.Pet.Avt, &n.Pet.Status,
			&userID, &n.User.RecvChat, &n.Gps.CID, &n.Gps.Longitude, &n.Gps.Latitude); err != nil {
			return nil, fmt.Errorf("scan neighbour: %w", err)
		}
		n.Pet.PetID = strconv.FormatInt(petID, 10)
		n.User.UserID = strconv.FormatInt(userID, 10)
		out = append(out, n)
	}
	return out, rows.Err()
}
