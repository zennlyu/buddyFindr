-- name: InsertFollow :exec
-- POST /v1/following: follow a pet. ON CONFLICT DO NOTHING makes it idempotent.
INSERT INTO follows (pet_id, friend_pet_id)
VALUES ($1, $2)
ON CONFLICT (pet_id, friend_pet_id) DO NOTHING;

-- name: DeleteFollow :exec
-- DELETE /v1/following/{pet_id}/{friend_pet_id}: unfollow.
DELETE FROM follows
WHERE pet_id = $1 AND friend_pet_id = $2;

-- name: ListFollowing :many
-- GET /v1/following/{pet_id}: pets this pet follows. Joins pets + users + latest
-- gps point for the followed pet so the response carries lo/la.
SELECT f.friend_pet_id AS pet_id,
       COALESCE(p.name, '') AS name,
       COALESCE(p.avt, '') AS avt,
       COALESCE(p.breed, '') AS breed,
       u.id AS userid,
       COALESCE(u.name, '') AS user_name,
       COALESCE(ST_X(g.geom::geometry), 0) AS lo,
       COALESCE(ST_Y(g.geom::geometry), 0) AS la
FROM follows f
JOIN pets p ON p.id = f.friend_pet_id
JOIN users u ON u.id = p.user_id
LEFT JOIN LATERAL (
    SELECT geom FROM gps_points WHERE pet_id = f.friend_pet_id ORDER BY ts DESC LIMIT 1
) g ON true
WHERE f.pet_id = $1
ORDER BY f.created_at DESC;

-- name: ListFollowers :many
-- GET /v1/follower/{pet_id}: pets that follow this pet.
SELECT f.pet_id,
       COALESCE(p.name, '') AS name,
       COALESCE(p.avt, '') AS avt,
       COALESCE(p.breed, '') AS breed,
       u.id AS userid,
       COALESCE(u.name, '') AS user_name,
       COALESCE(ST_X(g.geom::geometry), 0) AS lo,
       COALESCE(ST_Y(g.geom::geometry), 0) AS la
FROM follows f
JOIN pets p ON p.id = f.pet_id
JOIN users u ON u.id = p.user_id
LEFT JOIN LATERAL (
    SELECT geom FROM gps_points WHERE pet_id = f.pet_id ORDER BY ts DESC LIMIT 1
) g ON true
WHERE f.friend_pet_id = $1
ORDER BY f.created_at DESC;

-- name: InsertBlock :exec
-- POST /v1/blocked: block a pet. ON CONFLICT DO NOTHING.
INSERT INTO blocks (pet_id, blocked_pet_id)
VALUES ($1, $2)
ON CONFLICT (pet_id, blocked_pet_id) DO NOTHING;

-- name: DeleteBlock :exec
-- DELETE /v1/blocked/{pet_id}/{blocked_pet_id}: unblock.
DELETE FROM blocks
WHERE pet_id = $1 AND blocked_pet_id = $2;

-- name: ListBlocked :many
-- GET /v1/blocked/{pet_id}: this pet's block list.
SELECT b.blocked_pet_id AS pet_id,
       COALESCE(p.name, '') AS name,
       COALESCE(p.avt, '') AS avt,
       u.id AS userid,
       COALESCE(u.name, '') AS user_name
FROM blocks b
JOIN pets p ON p.id = b.blocked_pet_id
JOIN users u ON u.id = p.user_id
WHERE b.pet_id = $1
ORDER BY b.created_at DESC;
