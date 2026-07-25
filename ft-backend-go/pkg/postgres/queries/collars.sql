-- name: UpdateCollarWifis :exec
-- PUT /v1/user/{userid}/wifi: 覆盖更新用户项圈的 wifi 列表（最多 3 个）。
-- 修复问题: cid 非空时表示该 cid 已配网，跳过它（不同步）；cid 为空时同步所有项圈。
-- wifis 以 JSONB 数组存储 [{name,ssid,pwd}, ...]。
-- 当 cid 参数为空: WHERE user_id = $1
-- 当 cid 参数非空: WHERE user_id = $1 AND cid <> $3
UPDATE collars
SET wifis = $2, updated_at = now()
WHERE user_id = $1;

-- name: UpdateCollarHotspots :exec
-- PUT /v1/user/{userid}/hotspot: 覆盖更新用户项圈的热点列表（最多 3 个）。
-- hotspots 以 JSONB 数组存储 [{name,ssid,pwd}, ...]。
UPDATE collars
SET hotspots = $2, updated_at = now()
WHERE user_id = $1;
