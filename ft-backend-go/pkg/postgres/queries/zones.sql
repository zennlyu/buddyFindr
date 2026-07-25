-- name: ListZones :many
-- L1: GET /v1/zones 公开接口，返回手机登录支持的地区。
SELECT id, zone, en, zh FROM zones ORDER BY id;
