-- name: UpsertDeviceFCMToken :exec
-- PUT /v1/fcm_token: 按 (user_id, pid) 唯一约束 upsert FCM token。
-- platform: 1=android; 2=ios。
INSERT INTO devices (user_id, pid, platform, fcm_token)
VALUES ($1, $2, $3, NULLIF($4, ''))
ON CONFLICT (user_id, pid) DO UPDATE
SET platform  = EXCLUDED.platform,
    fcm_token = EXCLUDED.fcm_token,
    updated_at = now();
