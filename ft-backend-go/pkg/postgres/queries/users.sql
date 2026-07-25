-- name: GetUserByID :one
SELECT * FROM users WHERE id = $1;

-- name: GetUserByPhone :one
SELECT * FROM users WHERE phone = $1;

-- name: GetUserByEmail :one
SELECT * FROM users WHERE email = $1;

-- name: GetUserByThirdParty :one
-- 修复问题3: 用 (channel, third_party_id) 复合键查用户（sub 为唯一 ID）。
SELECT * FROM users
WHERE third_party_channel = $1 AND third_party_id = $2
  AND third_party_id IS NOT NULL;

-- name: EmailExists :one
-- 修复问题8: check_email 去重。利用 email 上的部分唯一索引。
SELECT EXISTS(SELECT 1 FROM users WHERE email = $1) AS exists;

-- name: CreateUser :one
-- 修复问题2: password nullable; 邮箱/手机/第三方注册不设 password (NULL)。
-- 修复问题3: 第三方登录用 sub 作为 third_party_id。
INSERT INTO users (name, email, phone, password, avt, zone, has_pwd,
                   third_party_id, third_party_channel)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;

-- name: UpdateUserPassword :exec
-- 修复问题: bcrypt 哈希后存储；同步 has_pwd 标志。
UPDATE users SET password = $1, has_pwd = TRUE, updated_at = now()
WHERE id = $2;

-- name: GetUserPasswordHash :one
-- 用于修改密码时校验旧密码 (bcrypt.CompareHashAndPassword)。
SELECT password FROM users WHERE id = $1;

-- name: UpdateUserProfile :one
UPDATE users
SET name = $2, avt = $3, phone = $4, email = $5, birthday = $6, zone = $7,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteUser :exec
DELETE FROM users WHERE id = $1;

-- name: UpdateUserConfig :exec
-- 更新用户配置 (lang/measure/recv_offical/recv_chat)。
UPDATE users
SET lang = $2, measure = $3, recv_offical = $4, recv_chat = $5, updated_at = now()
WHERE id = $1;

-- name: GetUserConfig :one
SELECT lang, measure, recv_offical, recv_chat FROM users WHERE id = $1;
