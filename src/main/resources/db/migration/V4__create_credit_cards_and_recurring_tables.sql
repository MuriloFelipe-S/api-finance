CREATE TABLE credit_cards (
    id                 UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id            UUID           NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    default_account_id UUID           REFERENCES accounts (id) ON DELETE SET NULL,
    name               VARCHAR(100)   NOT NULL,
    credit_limit       NUMERIC(19, 2) NOT NULL,
    closing_day        INTEGER        NOT NULL,
    due_day            INTEGER        NOT NULL,
    created_at         TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_credit_cards_limit CHECK (credit_limit >= 0),
    CONSTRAINT ck_credit_cards_closing_day CHECK (closing_day BETWEEN 1 AND 31),
    CONSTRAINT ck_credit_cards_due_day CHECK (due_day BETWEEN 1 AND 31)
);

CREATE INDEX idx_credit_cards_user_id ON credit_cards (user_id);

CREATE TABLE credit_card_invoices (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    credit_card_id  UUID        NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
    reference_month VARCHAR(7)  NOT NULL,
    closing_date    DATE        NOT NULL,
    due_date        DATE        NOT NULL,
    status          VARCHAR(10) NOT NULL DEFAULT 'OPEN',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_invoice_status CHECK (status IN ('OPEN', 'CLOSED', 'PAID')),
    CONSTRAINT uq_invoice_card_month UNIQUE (credit_card_id, reference_month)
);

CREATE TABLE recurring_rules (
    id            UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       UUID           NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    account_id    UUID           NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    category_id   UUID           NOT NULL REFERENCES categories (id) ON DELETE RESTRICT,
    description   VARCHAR(200)   NOT NULL,
    amount        NUMERIC(19, 2) NOT NULL,
    type          VARCHAR(15)    NOT NULL,
    frequency     VARCHAR(10)    NOT NULL,
    day_of_month  INTEGER,
    next_run_date DATE           NOT NULL,
    active        BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_recurring_amount CHECK (amount > 0),
    CONSTRAINT ck_recurring_type CHECK (type IN ('INCOME', 'EXPENSE')),
    CONSTRAINT ck_recurring_frequency CHECK (frequency IN ('WEEKLY', 'MONTHLY', 'YEARLY')),
    CONSTRAINT ck_recurring_day_of_month CHECK (day_of_month IS NULL OR day_of_month BETWEEN 1 AND 31)
);

CREATE INDEX idx_recurring_rules_active_next_run ON recurring_rules (active, next_run_date);
CREATE INDEX idx_recurring_rules_user_id ON recurring_rules (user_id);