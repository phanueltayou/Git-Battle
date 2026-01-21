-- DigitalBank - Schema additions for security & fraud
-- This script is safe to run multiple times (IF NOT EXISTS / ADD COLUMN IF NOT EXISTS)

-- 1) Link Supabase Auth users to business customers
ALTER TABLE customers
  ADD COLUMN IF NOT EXISTS auth_user_id UUID;

-- Optional: enforce uniqueness (1 auth user -> 1 customer)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'customers_auth_user_id_unique'
  ) THEN
    ALTER TABLE customers
      ADD CONSTRAINT customers_auth_user_id_unique UNIQUE (auth_user_id);
  END IF;
END $$;

-- 2) Fraud alerts table
CREATE TABLE IF NOT EXISTS fraud_alerts (
  alert_id BIGSERIAL PRIMARY KEY,
  transaction_id BIGINT NOT NULL,
  fraud_score DOUBLE PRECISION NOT NULL,
  is_fraud BOOLEAN NOT NULL,
  model_version TEXT NOT NULL DEFAULT 'v1',
  status TEXT NOT NULL DEFAULT 'NEW', -- NEW, INVESTIGATING, CLOSED
  assigned_to UUID NULL,              -- Supabase auth uid (analyst)
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_fraud_alerts_tx ON fraud_alerts(transaction_id);
CREATE INDEX IF NOT EXISTS idx_fraud_alerts_status ON fraud_alerts(status);

-- 3) Audit logs table (trace actions)
CREATE TABLE IF NOT EXISTS audit_logs (
  log_id BIGSERIAL PRIMARY KEY,
  user_id UUID NULL,
  action VARCHAR(100) NOT NULL,     -- e.g. UPDATE_CARD_STATUS, UPDATE_ACCOUNT, etc.
  table_name VARCHAR(50) NULL,
  record_id BIGINT NULL,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT now(),
  ip_address VARCHAR(45) NULL,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_ts ON audit_logs(timestamp);
CREATE INDEX IF NOT EXISTS idx_audit_logs_action ON audit_logs(action);

-- 4) Application roles mapping table
CREATE TABLE IF NOT EXISTS user_profiles (
  auth_user_id UUID PRIMARY KEY,
  role TEXT NOT NULL CHECK (role IN ('admin','analyst','customer_service','customer')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
