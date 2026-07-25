-- name: ListAvatars :many
-- L1: GET /v1/avatars 公开接口，按 category 分组返回系统头像。
SELECT id, category, path FROM avatars ORDER BY category, id;
