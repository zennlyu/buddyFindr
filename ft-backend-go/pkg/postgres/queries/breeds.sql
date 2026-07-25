-- name: ListBreeds :many
-- L1: GET /v1/breeds?lang=EN 公开接口。
-- lang=EN 取 breed_en; lang=ZH 取 breed_zh; 由 service 层按 family 分组为 cat/dog。
SELECT id, family, breed_zh, breed_en FROM breeds ORDER BY family, id;
