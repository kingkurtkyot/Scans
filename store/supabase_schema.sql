-- Supabase Schema for Super App Ecosystem
-- v2.0.0 (Unified Centralized Config)

-- 1. Enable Ping for Connection Tests
CREATE OR REPLACE FUNCTION ping() RETURNS text AS $$
  SELECT 'pong';
$$ LANGUAGE sql;

-- 2. My Store: Inventory & POS
CREATE TABLE IF NOT EXISTS categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  icon_name TEXT,
  color TEXT,
  "index" INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  barcode TEXT,
  category_id TEXT REFERENCES categories(id),
  cost_price DECIMAL(12,2),
  sale_price DECIMAL(12,2),
  stock INTEGER DEFAULT 0,
  unit TEXT DEFAULT 'pcs',
  is_archived BOOLEAN DEFAULT FALSE,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Wallet Tracker: Financials
CREATE TABLE IF NOT EXISTS wallet_accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  platform TEXT NOT NULL,
  balance DECIMAL(15,2) DEFAULT 0,
  is_default_cash BOOLEAN DEFAULT FALSE,
  is_archived BOOLEAN DEFAULT FALSE,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Scheduler: Intelligent Events
CREATE TABLE IF NOT EXISTS schedule_events (
  id TEXT PRIMARY KEY,
  date TEXT NOT NULL,
  time TEXT NOT NULL,
  day_of_week TEXT NOT NULL,
  theme TEXT NOT NULL,
  location TEXT,
  full_description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Unified Audit Trail
CREATE TABLE IF NOT EXISTS activity_logs (
  id BIGSERIAL PRIMARY KEY,
  module TEXT NOT NULL,
  action TEXT NOT NULL,
  description TEXT NOT NULL,
  reference_id INTEGER,
  reference_string_id TEXT,
  reference_type TEXT,
  timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Indices for Performance
CREATE INDEX IF NOT EXISTS idx_activity_logs_module ON activity_logs(module);
CREATE INDEX IF NOT EXISTS idx_activity_logs_timestamp ON activity_logs(timestamp);
CREATE INDEX IF NOT EXISTS idx_schedule_events_date ON schedule_events(date);
