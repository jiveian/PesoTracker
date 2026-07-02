-- Expense Tracker schema
-- Run this once against your Postgres database before importing the n8n workflows.

CREATE TABLE IF NOT EXISTS expenses (
    id              SERIAL PRIMARY KEY,
    amount          NUMERIC(10,2) NOT NULL,
    currency        TEXT NOT NULL DEFAULT 'USD',
    category        TEXT NOT NULL DEFAULT 'uncategorized',
    merchant        TEXT,
    description     TEXT,
    expense_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    raw_message     TEXT,
    telegram_user   TEXT,
    telegram_chat_id TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses (expense_date);
CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses (category);

CREATE TABLE IF NOT EXISTS budgets (
    id              SERIAL PRIMARY KEY,
    category        TEXT NOT NULL UNIQUE,
    monthly_limit   NUMERIC(10,2) NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Example starting budgets — edit these to match your actual categories/limits.
INSERT INTO budgets (category, monthly_limit) VALUES
    ('food',           300.00),
    ('transport',      100.00),
    ('groceries',      250.00),
    ('entertainment',  80.00),
    ('utilities',      150.00),
    ('shopping',       150.00),
    ('other',          100.00)
ON CONFLICT (category) DO NOTHING;
