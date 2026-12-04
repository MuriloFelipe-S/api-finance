CREATE TABLE transactions (
    id                     UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                UUID           NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    account_id             UUID           NOT NULL REFERENCES accounts (id) ON DELETE RESTRICT,
    category_id            UUID           REFERENCES categories (id) ON DELETE RESTRICT,
    credit_card_invoice_id UUID           REFERENCES credit_card_invoices (id) ON DELETE SET NULL,
    recurring_rule_id      UUID           REFERENCES recurring_rules (id) ON DELETE SET NULL,
    type                   VARCHAR(15)    NOT NULL,
    status                 VARCHAR(15)    NOT NULL DEFAULT 'PAID',
    amount                 NUMERIC(19, 2) NOT NULL,
    description            VARCHAR(200)   NOT NULL,
    notes                  TEXT,
    transaction_date       DATE           NOT NULL,
    paid_at                DATE,
    transfer_group_id      UUID,
    installment_group_id   UUID,
    installment_number     INTEGER,
    total_installments     INTEGER,
    created_at             TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at             TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_transactions_type CHECK (type IN ('INCOME', 'EXPENSE', 'TRANSFER')),
    CONSTRAINT ck_transactions_status CHECK (status IN ('PENDING', 'PAID', 'CANCELED')),
    CONSTRAINT ck_transactions_amount CHECK (amount > 0),
    CONSTRAINT ck_transactions_installments CHECK (
        (installment_number IS NULL AND total_installments IS NULL)
        OR (installment_number >= 1 AND total_installments >= installment_number)
    )
);

CREATE INDEX idx_transactions_user_date ON transactions (user_id, transaction_date DESC);
CREATE INDEX idx_transactions_user_status_date ON transactions (user_id, status, transaction_date);
CREATE INDEX idx_transactions_account_id ON transactions (account_id);
CREATE INDEX idx_transactions_category_id ON transactions (category_id);
CREATE INDEX idx_transactions_invoice_id ON transactions (credit_card_invoice_id) WHERE credit_card_invoice_id IS NOT NULL;
CREATE INDEX idx_transactions_transfer_group ON transactions (transfer_group_id) WHERE transfer_group_id IS NOT NULL;