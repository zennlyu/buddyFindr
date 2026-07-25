-- Reverse of 000001_init_schema.up.sql

DROP TRIGGER IF EXISTS trg_devices_updated   ON devices;
DROP TRIGGER IF EXISTS trg_collars_updated   ON collars;
DROP TRIGGER IF EXISTS trg_lost_pets_updated ON lost_pets;
DROP TRIGGER IF EXISTS trg_pets_updated      ON pets;
DROP TRIGGER IF EXISTS trg_users_updated     ON users;
DROP FUNCTION IF EXISTS set_updated_at();

DROP TABLE IF EXISTS avatars;
DROP TABLE IF EXISTS zones;
DROP TABLE IF EXISTS breeds;
DROP TABLE IF EXISTS vcode_records;
DROP TABLE IF EXISTS push_messages;
DROP TABLE IF EXISTS devices;
DROP TABLE IF EXISTS lost_collections;
DROP TABLE IF EXISTS blocks;
DROP TABLE IF EXISTS follows;
DROP TABLE IF EXISTS chat_dialogs;
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS pics;
DROP TABLE IF EXISTS gps_points;
DROP TABLE IF EXISTS collars;
DROP TABLE IF EXISTS lost_pets;
DROP TABLE IF EXISTS pets;
DROP TABLE IF EXISTS users;

-- Note: we do NOT drop the postgis extension; other DBs may depend on it.
