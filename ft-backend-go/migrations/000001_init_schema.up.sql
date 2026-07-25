-- ============================================================================
-- FurTrax initial schema
-- 修复 PROJECT_REVIEW.md 问题2、3、9、14
-- ============================================================================

-- PostGIS extension for geo queries (ST_DWithin etc.)
CREATE EXTENSION IF NOT EXISTS postgis;

-- ----------------------------------------------------------------------------
-- users
-- 修复问题2: password nullable (适配邮箱/短信/第三方等无密码登录)
-- 修复问题9: phone 唯一索引；email 允许 NULL；不再把手机号塞进 email
-- 修复问题3: third_party_id + third_party_channel 复合唯一索引
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    id              BIGSERIAL PRIMARY KEY,
    name            TEXT,
    email           TEXT,                          -- nullable; 真实邮箱或 NULL
    phone           TEXT,                          -- nullable; 完整手机号含区号 e.g. +8613500000000
    password        TEXT,                          -- nullable; 修复问题2 (无密码登录时为 NULL)
    birthday        DATE,
    avt             TEXT,                          -- 头像相对路径 e.g. /uploads/avt/xxx.jpg
    zone            TEXT,                          -- 手机区号 e.g. +86
    has_pwd         BOOLEAN NOT NULL DEFAULT FALSE,-- 是否已设置密码（冗余便利字段）
    third_party_id       TEXT,                     -- 第三方平台返回的用户唯一 ID (FB/Google sub)
    third_party_channel  SMALLINT,                 -- 1: Facebook; 2: Google
    lang            TEXT NOT NULL DEFAULT 'en_US',
    measure         SMALLINT NOT NULL DEFAULT 1,   -- 0: 英制+磅; 1: 米+千克
    recv_offical    SMALLINT NOT NULL DEFAULT 1,   -- 是否接受官方推送
    recv_chat       SMALLINT NOT NULL DEFAULT 1,   -- 是否接受用户消息
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 修复问题9: phone 唯一索引 (仅非 NULL 行参与唯一性)
CREATE UNIQUE INDEX uq_users_phone ON users (phone) WHERE phone IS NOT NULL;
-- email 唯一索引 (仅非 NULL 行参与唯一性)
CREATE UNIQUE INDEX uq_users_email ON users (email) WHERE email IS NOT NULL;
-- 修复问题3: 第三方登录复合唯一索引 (仅当 third_party_id 非空)
CREATE UNIQUE INDEX uq_users_third_party ON users (third_party_channel, third_party_id)
    WHERE third_party_id IS NOT NULL;

-- ----------------------------------------------------------------------------
-- pets
-- ----------------------------------------------------------------------------
CREATE TABLE pets (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name        TEXT,
    avt         TEXT,
    birthday    DATE,
    gender      SMALLINT,           -- 1:公(未阉); 2:母(未绝育); 3:公(阉); 4:母(绝育)
    breed       TEXT,
    weight      NUMERIC(8,2),       -- kg
    cert        TEXT,
    family      SMALLINT NOT NULL DEFAULT 0,  -- 0:猫; 1:狗
    photos      JSONB NOT NULL DEFAULT '[]'::jsonb,
    status      TEXT,               -- 动态状态 e.g. mating
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_pets_user_id ON pets (user_id);

-- ----------------------------------------------------------------------------
-- lost_pets
-- 修复问题14: status 字段，查询时过滤 status='LOST'
-- ----------------------------------------------------------------------------
CREATE TABLE lost_pets (
    id          BIGSERIAL PRIMARY KEY,
    pet_id      BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    owner       TEXT,
    zone        TEXT,
    phone       TEXT,
    email       TEXT,
    avt         TEXT,
    name        TEXT,
    photos      JSONB NOT NULL DEFAULT '[]'::jsonb,
    title       TEXT,
    info        TEXT,
    reward      NUMERIC(12,2) DEFAULT 0,
    lost_ts     BIGINT,                 -- 丢失时间戳（秒）
    -- PostGIS geography point for ST_DWithin geo queries (附近走失宠物)
    geom        GEOGRAPHY(POINT, 4326),
    status      TEXT NOT NULL DEFAULT 'LOST',  -- 修复问题14: LOST / FOUND / RETURNED
    share_track SMALLINT NOT NULL DEFAULT 1,    -- 是否共享轨迹
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_lost_pets_user_id ON lost_pets (user_id);
CREATE INDEX idx_lost_pets_status ON lost_pets (status);
-- GiST index for ST_DWithin geo range queries
CREATE INDEX idx_lost_pets_geom ON lost_pets USING GIST (geom);

-- ----------------------------------------------------------------------------
-- collars (项圈/设备)
-- ----------------------------------------------------------------------------
CREATE TABLE collars (
    id          BIGSERIAL PRIMARY KEY,
    cid         TEXT NOT NULL UNIQUE,           -- 设备 ID
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    pet_id      BIGINT REFERENCES pets(id) ON DELETE SET NULL,
    mode        SMALLINT NOT NULL DEFAULT 0,    -- 0:普通; 1:省电; 2:高频
    battery     SMALLINT,                       -- 剩余电量 0-100
    visible     SMALLINT NOT NULL DEFAULT 1,    -- 0:不可见; 1:可见
    registered  SMALLINT NOT NULL DEFAULT 0,    -- 0:未注册; 1:已注册
    network     SMALLINT,                       -- 1:wifi; 2:4G
    version     TEXT,
    wifis       JSONB NOT NULL DEFAULT '[]'::jsonb,
    hotspots    JSONB NOT NULL DEFAULT '[]'::jsonb,
    bound_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_collars_user_id ON collars (user_id);
CREATE INDEX idx_collars_pet_id ON collars (pet_id);

-- ----------------------------------------------------------------------------
-- gps_points (项圈定位轨迹)
-- ----------------------------------------------------------------------------
CREATE TABLE gps_points (
    id          BIGSERIAL PRIMARY KEY,
    cid         TEXT NOT NULL REFERENCES collars(cid) ON DELETE CASCADE,
    pet_id      BIGINT,
    geom        GEOGRAPHY(POINT, 4326) NOT NULL,
    status      SMALLINT,                -- 项圈是否工作
    mode        SMALLINT,                -- 项圈工作模式
    ts          BIGINT NOT NULL,         -- 时间戳（秒）
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_gps_points_cid_ts ON gps_points (cid, ts DESC);
CREATE INDEX idx_gps_points_geom ON gps_points USING GIST (geom);

-- ----------------------------------------------------------------------------
-- pics (项圈抓拍图片)
-- ----------------------------------------------------------------------------
CREATE TABLE pics (
    id          BIGSERIAL PRIMARY KEY,
    pic_id      UUID NOT NULL UNIQUE,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    cid         TEXT,
    path        TEXT NOT NULL,
    lo          DOUBLE PRECISION,
    la          DOUBLE PRECISION,
    ts          BIGINT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_pics_user_id ON pics (user_id);
CREATE INDEX idx_pics_cid ON pics (cid);

-- ----------------------------------------------------------------------------
-- chat_messages (聊天消息 + 离线消息存储)
-- 修复问题20: 离线消息入库，上线时推送
-- ----------------------------------------------------------------------------
CREATE TABLE chat_messages (
    id              BIGSERIAL PRIMARY KEY,
    mid             TEXT NOT NULL UNIQUE,       -- 消息 ID (e.g. snowflake / uuid)
    sender_uid     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    sender_pid      BIGINT,                     -- sender pet_id
    recipient_uid   BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    recipient_pid   BIGINT,                     -- recipient pet_id
    msg_type        TEXT NOT NULL,              -- text / image
    msg             JSONB NOT NULL DEFAULT '{}'::jsonb,
    ts              BIGINT NOT NULL,            -- 毫秒时间戳
    delivered       BOOLEAN NOT NULL DEFAULT FALSE,  -- 是否已投递
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_chat_messages_recipient ON chat_messages (recipient_uid, ts DESC);
CREATE INDEX idx_chat_messages_sender ON chat_messages (sender_uid, ts DESC);
CREATE INDEX idx_chat_messages_dialog ON chat_messages (sender_uid, recipient_uid, ts DESC);

-- ----------------------------------------------------------------------------
-- chat_dialogs (会话列表缓存)
-- ----------------------------------------------------------------------------
CREATE TABLE chat_dialogs (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    peer_uid        BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    latest_msg      TEXT,
    latest_ts       BIGINT NOT NULL DEFAULT 0,
    unread_flag     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, peer_uid)
);

-- ----------------------------------------------------------------------------
-- follows (社交：关注)
-- ----------------------------------------------------------------------------
CREATE TABLE follows (
    id              BIGSERIAL PRIMARY KEY,
    pet_id          BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    friend_pet_id   BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (pet_id, friend_pet_id)
);
CREATE INDEX idx_follows_pet_id ON follows (pet_id);
CREATE INDEX idx_follows_friend_pet_id ON follows (friend_pet_id);

-- ----------------------------------------------------------------------------
-- blocks (社交：拉黑)
-- ----------------------------------------------------------------------------
CREATE TABLE blocks (
    id              BIGSERIAL PRIMARY KEY,
    pet_id          BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    blocked_pet_id  BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (pet_id, blocked_pet_id)
);

-- ----------------------------------------------------------------------------
-- lost_collections (走失宠物收藏)
-- ----------------------------------------------------------------------------
CREATE TABLE lost_collections (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    pet_id      BIGINT NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, pet_id)
);

-- ----------------------------------------------------------------------------
-- devices (用户设备：FCM token 等)
-- ----------------------------------------------------------------------------
CREATE TABLE devices (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    pid         TEXT NOT NULL,                  -- 手机唯一标识
    platform    SMALLINT NOT NULL,              -- 1: android; 2: ios
    fcm_token   TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, pid)
);

-- ----------------------------------------------------------------------------
-- push_messages (官方推送消息)
-- ----------------------------------------------------------------------------
CREATE TABLE push_messages (
    id          BIGSERIAL PRIMARY KEY,
    pid         TEXT NOT NULL,                  -- 设备标识
    user_id     BIGINT REFERENCES users(id) ON DELETE CASCADE,
    title       TEXT,
    text        TEXT,
    image_url   TEXT,
    ts          BIGINT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_push_messages_pid ON push_messages (pid);

-- ----------------------------------------------------------------------------
-- vcode_records (验证码记录，用于限流与校验)
-- ----------------------------------------------------------------------------
CREATE TABLE vcode_records (
    id          BIGSERIAL PRIMARY KEY,
    target      TEXT NOT NULL,                  -- 手机号或邮箱
    code        TEXT NOT NULL,
    pid         TEXT,                           -- 设备标识
    ip          TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    consumed    BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE INDEX idx_vcode_target ON vcode_records (target, created_at DESC);

-- ----------------------------------------------------------------------------
-- breeds (品种)
-- ----------------------------------------------------------------------------
CREATE TABLE breeds (
    id          BIGSERIAL PRIMARY KEY,
    family      SMALLINT NOT NULL,              -- 0:猫; 1:狗
    breed_zh    TEXT,
    breed_en    TEXT
);
CREATE INDEX idx_breeds_family ON breeds (family);

-- ----------------------------------------------------------------------------
-- zones (手机登录支持的地区)
-- ----------------------------------------------------------------------------
CREATE TABLE zones (
    id          BIGSERIAL PRIMARY KEY,
    zone        TEXT NOT NULL,                 -- e.g. "1", "86"
    en          TEXT,
    zh          TEXT
);

-- ----------------------------------------------------------------------------
-- avatars (系统头像)
-- ----------------------------------------------------------------------------
CREATE TABLE avatars (
    id          BIGSERIAL PRIMARY KEY,
    category    TEXT NOT NULL,                 -- e.g. cat, dog
    path        TEXT NOT NULL
);
CREATE INDEX idx_avatars_category ON avatars (category);

-- ----------------------------------------------------------------------------
-- updated_at trigger helper
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated     BEFORE UPDATE ON users        FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_pets_updated      BEFORE UPDATE ON pets         FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_lost_pets_updated BEFORE UPDATE ON lost_pets    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_collars_updated   BEFORE UPDATE ON collars      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_devices_updated   BEFORE UPDATE ON devices      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
