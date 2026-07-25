-- name: InsertGpsPoint :exec
-- Records a collar GPS point (track / live location). ts is in seconds.
INSERT INTO gps_points (cid, pet_id, geom, status, mode, ts)
VALUES ($1, NULLIF($2, 0), ST_MakePoint($3, $4)::geography, $5, $6, $7);

-- name: GetLatestGpsForPet :one
-- Returns the most recent GPS point for a pet (used by GET /v1/gps/{pet_id}).
SELECT gp.cid,
       ST_X(gp.geom::geometry) AS longitude,
       ST_Y(gp.geom::geometry) AS latitude,
       gp.status, gp.mode, gp.ts
FROM gps_points gp
WHERE gp.pet_id = $1
ORDER BY gp.ts DESC
LIMIT 1;

-- name: ListTrackPoints :many
-- Returns the track (ordered oldest→newest) for a pet within the last
-- $duration hours. The WHERE clause uses ts > (now_epoch - duration*3600).
SELECT ST_X(geom::geometry) AS longitude,
       ST_Y(geom::geometry) AS latitude,
       ts
FROM gps_points
WHERE pet_id = $1 AND ts > $2
ORDER BY ts ASC;

-- name: ListNeighbours :many
-- Returns pets near (lo, la) within radius km, optionally filtered by
-- family/breed/gender/age. Uses PostGIS ST_DWithin on gps_points.geom.
-- Only pets whose collar is visible=1 are returned.
SELECT p.id AS pet_id,
       COALESCE(p.name, '') AS name,
       COALESCE(p.avt, '') AS avt,
       COALESCE(p.status, '') AS status,
       u.id AS userid,
       COALESCE(u.recv_chat, 1) AS recv_chat,
       gp.cid AS cid,
       ST_X(gp.geom::geometry) AS longitude,
       ST_Y(gp.geom::geometry) AS latitude
FROM gps_points gp
JOIN collars c ON c.cid = gp.cid
JOIN pets p ON p.id = gp.pet_id
JOIN users u ON u.id = p.user_id
WHERE c.visible = 1
  AND p.family = $1
  AND ST_DWithin(gp.geom, ST_MakePoint($2, $3)::geography, $4)
  AND gp.ts = (
      SELECT MAX(g2.ts) FROM gps_points g2 WHERE g2.pet_id = p.id
  );

-- name: InsertPic :one
-- Inserts a collar snapshot pic row and returns the generated pic_id.
INSERT INTO pics (pic_id, user_id, cid, path, lo, la, ts)
VALUES ($1, $2, NULLIF($3, ''), $4, NULLIF($5, 0), NULLIF($6, 0), $7)
RETURNING pic_id, user_id, COALESCE(cid, ''), path, lo, la, ts;

-- name: GetPicByPicID :one
-- Returns a single pic row by pic_id (UUID string).
SELECT pic_id, user_id, COALESCE(cid, ''), path, lo, la, ts
FROM pics
WHERE pic_id = $1;

-- name: ListPicsByUser :many
-- Returns a paginated slice of the user's pics (optionally filtered by cid).
SELECT pic_id, user_id, COALESCE(cid, ''), path, lo, la, ts
FROM pics
WHERE user_id = $1 AND ($2 = '' OR cid = $2)
ORDER BY ts DESC
LIMIT $3 OFFSET $4;
