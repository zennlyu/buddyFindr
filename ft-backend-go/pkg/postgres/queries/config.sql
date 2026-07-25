-- name: GetUserConfig :one
-- L2: GET /v1/conf/{userid} 取用户配置。
SELECT COALESCE(lang, 'en_US')  AS lang,
       COALESCE(measure, 1)     AS measure,
       COALESCE(recv_offical, 1) AS recv_offical,
       COALESCE(recv_chat, 1)   AS recv_chat
FROM users
WHERE id = $1;

-- name: UpdateUserConfig :exec
-- L2: PUT /v1/conf/{userid} 更新用户配置。
-- measure: 0=英制+磅; 1=米+千克. recv_offical/recv_chat: 0=否; 1=是.
UPDATE users
SET lang         = $2,
    measure      = $3,
    recv_offical = $4,
    recv_chat    = $5,
    updated_at   = now()
WHERE id = $1;
