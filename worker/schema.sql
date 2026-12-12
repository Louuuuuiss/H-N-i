CREATE TABLE IF NOT EXISTS login_attempts (
  ip_hash TEXT PRIMARY KEY,
  attempts INTEGER NOT NULL,
  window_started INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS sessions_expires_idx ON sessions(expires);

CREATE TABLE IF NOT EXISTS place_favorites (
  client_hash TEXT NOT NULL,
  place_id TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (client_hash, place_id)
);

CREATE INDEX IF NOT EXISTS place_favorites_client_idx ON place_favorites(client_hash);

CREATE TABLE IF NOT EXISTS favorite_shares (
  token_hash TEXT PRIMARY KEY,
  client_hash TEXT NOT NULL,
  favorite_ids TEXT NOT NULL,
  expires INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS favorite_shares_expires_idx ON favorite_shares(expires);

CREATE TABLE IF NOT EXISTS shared_favorites (
  place_id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- 多國行程（2026-12-12）：每個國家獨立儲存，不互相覆蓋。
-- trip_content.section：河內沿用 'editor-v1'（向後相容），
-- 其他國家使用 'editor-v1:<trip>'，例如 'editor-v1:korea'。
-- shared_favorites.place_id：河內沿用舊格式（sec-...），
-- 其他國家加上 '<trip>:' 前綴，例如 'korea:sec-food:[...]'。
-- 以下兩表為既有正式環境已存在的表，補上 IF NOT EXISTS 方便新環境初始化。
CREATE TABLE IF NOT EXISTS trip_content (
  section TEXT PRIMARY KEY,
  content TEXT NOT NULL,
  updated_at TEXT
);

CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  user_id TEXT,
  expires INTEGER NOT NULL
);
