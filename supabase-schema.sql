-- ============================================================
-- CHACARAS ALIANCAS - Schema Supabase
-- Execute no SQL Editor do seu projeto Supabase
-- ============================================================

-- Lotes / Chacaras
CREATE TABLE IF NOT EXISTS lots (
  id        SERIAL PRIMARY KEY,
  number    TEXT NOT NULL,
  area      NUMERIC(10,2) NOT NULL,
  dimensions TEXT NOT NULL DEFAULT '',
  quadra    TEXT NOT NULL DEFAULT 'A',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Clientes
CREATE TABLE IF NOT EXISTS clients (
  id            UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name          TEXT NOT NULL,
  cpf           TEXT NOT NULL,
  rg            TEXT DEFAULT '',
  rg_org        TEXT DEFAULT '',
  nationality   TEXT DEFAULT 'brasileiro(a)',
  marital_status TEXT DEFAULT '',
  profession    TEXT DEFAULT '',
  address       TEXT DEFAULT '',
  number        TEXT DEFAULT '',
  neighborhood  TEXT DEFAULT '',
  city          TEXT DEFAULT '',
  cep           TEXT DEFAULT '',
  phone         TEXT DEFAULT '',
  email         TEXT DEFAULT '',
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- Vendas / Contratos
CREATE TABLE IF NOT EXISTS sales (
  id                UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  lot_id            INTEGER REFERENCES lots(id),
  client_id         UUID REFERENCES clients(id),
  total_value       NUMERIC(12,2) NOT NULL,
  down_payment      NUMERIC(12,2) DEFAULT 0,
  num_installments  INTEGER DEFAULT 12,
  sale_date         DATE DEFAULT CURRENT_DATE,
  lot_number        TEXT NOT NULL,
  lot_area          NUMERIC(10,2),
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- Parcelas
CREATE TABLE IF NOT EXISTS installments (
  id          UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sale_id     UUID REFERENCES sales(id) ON DELETE CASCADE,
  lot_id      INTEGER,
  lot_number  TEXT,
  number      INTEGER NOT NULL,
  value       NUMERIC(12,2) NOT NULL,
  due_date    DATE NOT NULL,
  status      TEXT DEFAULT 'pending',
  paid_date   DATE,
  paid_value  NUMERIC(12,2),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Perfis de usuario (complementa auth.users do Supabase)
CREATE TABLE IF NOT EXISTS user_profiles (
  id         UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  name       TEXT NOT NULL,
  email      TEXT DEFAULT '',
  role       TEXT NOT NULL DEFAULT 'pending',
  lot_id     INTEGER REFERENCES lots(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── Habilitar Row Level Security ────────────────────────────────────────────
ALTER TABLE lots           ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients        ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales          ENABLE ROW LEVEL SECURITY;
ALTER TABLE installments   ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles  ENABLE ROW LEVEL SECURITY;

-- ── Politicas: usuarios autenticados tem acesso total ───────────────────────
CREATE POLICY "auth_all" ON lots          FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "auth_all" ON clients       FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "auth_all" ON sales         FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "auth_all" ON installments  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "auth_all" ON user_profiles FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ── Indices para performance ─────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_sales_lot_id        ON sales(lot_id);
CREATE INDEX IF NOT EXISTS idx_sales_client_id     ON sales(client_id);
CREATE INDEX IF NOT EXISTS idx_installments_sale   ON installments(sale_id);
CREATE INDEX IF NOT EXISTS idx_installments_status ON installments(status);
CREATE INDEX IF NOT EXISTS idx_installments_due    ON installments(due_date);
