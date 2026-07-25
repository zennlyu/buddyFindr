-- name: CreateLostPet :one
INSERT INTO lost_pets (pet_id, user_id, owner, zone, phone, email, avt, name, photos,
                       title, info, reward, lost_ts, geom, status, share_track)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13,
        ST_MakePoint($14, $15)::geography, 'LOST', $16)
RETURNING *;

-- name: GetLostPetByPetID :one
SELECT * FROM lost_pets WHERE pet_id = $1 AND status = 'LOST';

-- name: DeleteLostPet :exec
DELETE FROM lost_pets WHERE pet_id = $1 AND user_id = $2;

-- name: ListLostPetsByUser :many
SELECT * FROM lost_pets WHERE user_id = $1 AND status = 'LOST' ORDER BY lost_ts DESC;

-- name: ListNearbyLostPets :many
-- 修复问题14: 过滤 status='LOST'
-- PostGIS ST_DWithin geo range query (radius in meters).
SELECT *,
       ST_Distance(geom, ST_MakePoint($1, $2)::geography) AS distance
FROM lost_pets
WHERE status = 'LOST'
  AND ST_DWithin(geom, ST_MakePoint($1, $2)::geography, $3)
ORDER BY distance ASC
LIMIT $4 OFFSET $5;
