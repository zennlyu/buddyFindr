-- name: CollectLostPet :exec
-- POST /v1/lost_collection: 收藏一条丢失宠物信息。
-- Idempotent: re-collecting the same (user_id, pet_id) is a no-op.
INSERT INTO lost_collections (user_id, pet_id)
VALUES ($1, $2)
ON CONFLICT (user_id, pet_id) DO NOTHING;

-- name: UncollectLostPet :exec
-- DELETE /v1/lost_collection/{userid}/{pet_id}: 取消收藏。
DELETE FROM lost_collections
WHERE user_id = $1 AND pet_id = $2;

-- name: ListCollectedLostPets :many
-- GET /v1/lost_collection/{userid}: 获取用户收藏的丢失信息。
-- 修复问题14: 只返回 status='LOST' 的记录；distance 单位为 km。
-- 联表 lost_pets 取详情 + 计算与查看者位置 (lo, la) 的距离。
SELECT lp.id, lp.pet_id, lp.owner, lp.zone, lp.phone, lp.email, lp.avt, lp.name,
       lp.photos, lp.title, lp.info, lp.reward, lp.lost_ts,
       ST_X(lp.geom::geometry) AS lo,
       ST_Y(lp.geom::geometry) AS la,
       lp.status,
       ST_Distance(lp.geom, ST_MakePoint($2, $3)::geography) / 1000.0 AS distance_km
FROM lost_collections lc
JOIN lost_pets lp ON lp.pet_id = lc.pet_id
WHERE lc.user_id = $1 AND lp.status = 'LOST'
ORDER BY lc.created_at DESC
LIMIT $4 OFFSET $5;
