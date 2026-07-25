-- name: CreatePet :one
INSERT INTO pets (user_id, name, avt, birthday, gender, breed, weight, cert, family, photos, status)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
RETURNING *;

-- name: GetPetByID :one
SELECT * FROM pets WHERE id = $1;

-- name: ListPetsByUserID :many
SELECT * FROM pets WHERE user_id = $1 ORDER BY created_at DESC;

-- name: UpdatePet :one
UPDATE pets
SET name = $2, avt = $3, birthday = $4, gender = $5, breed = $6,
    weight = $7, cert = $8, family = $9, photos = $10, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdatePetStatus :exec
UPDATE pets SET status = $2, updated_at = now() WHERE id = $1;

-- name: DeletePet :exec
DELETE FROM pets WHERE id = $1;
