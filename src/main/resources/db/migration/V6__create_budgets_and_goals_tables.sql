CREATE TABLE budgets (
    id           UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID           NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    category_id  UUID           NOT NULL REFERENCES categories (id) ON DELETE CASCADE,
    year_month   VARCHAR(7)     NOT NULL,
    limit_amount NUMERIC(19, 2) NOT NULL,
    created_at   TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_budgets_limit CHECK (limit_amount > 0),
    CONSTRAINT uq_budgets_user_category_month UNIQUE (user_id, category_id, year_month)
);

CREATE INDEX idx_budgets_user_month ON budgets (user_id, year_month);

CREATE TABLE financial_goals (
    id             UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id        UUID           NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    name           VARCHAR(120)   NOT NULL,
    target_amount  NUMERIC(19, 2) NOT NULL,
    current_amount NUMERIC(19, 2) NOT NULL DEFAULT 0.00,
    target_date    DATE,
    status         VARCHAR(15)    NOT NULL DEFAULT 'IN_PROGRESS',
    created_at     TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_goals_target_amount CHECK (target_amount > 0),
    CONSTRAINT ck_goals_current_amount CHECK (current_amount >= 0),
    CONSTRAINT ck_goals_status CHECK (status IN ('IN_PROGRESS', 'COMPLETED', 'CANCELED'))
);

CREATE INDEX idx_financial_goals_user_status ON financial_goals (user_id, status);