-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 09_billing.sql  (Phase 3C: Subscriptions, Wallet, Payments & Download History)
-- Rule 10: Append-only ledgers & download history, non-overlapping subscriptions.
-- ============================================================================

CREATE TABLE billing.plan (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_code               varchar(60)  NOT NULL,
    label_key               varchar(150) NOT NULL,
    billing_cycle_id        bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    price_amount            numeric(14,2) NOT NULL,
    currency_id             bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    default_max_users       integer      NOT NULL,
    default_max_devices     integer      NOT NULL,
    included_credits        numeric(12,2) NOT NULL DEFAULT 0.00,
    is_active               boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_plan_plan_code UNIQUE (plan_code),
    CONSTRAINT chk_plan_price_non_neg CHECK (price_amount >= 0),
    CONSTRAINT chk_plan_max_users CHECK (default_max_users > 0),
    CONSTRAINT chk_plan_max_devices CHECK (default_max_devices > 0),
    CONSTRAINT chk_plan_credits CHECK (included_credits >= 0)
);

CREATE TABLE billing.plan_entitlement (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_id             bigint       NOT NULL REFERENCES billing.plan(id) ON UPDATE CASCADE ON DELETE CASCADE,
    entitlement_code    varchar(80)  NOT NULL,
    limit_value         numeric(14,2),
    is_unlimited        boolean      NOT NULL DEFAULT false,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_plan_entitlement_pair UNIQUE (plan_id, entitlement_code)
);

-- Non-overlapping subscription periods for the same licence (Rule 10!)
CREATE TABLE billing.subscription_period (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id              bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    licence_id              bigint       NOT NULL REFERENCES licensing.licence(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    plan_id                 bigint       NOT NULL REFERENCES billing.plan(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    subscription_status_id  bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    start_date              date         NOT NULL,
    end_date                date         NOT NULL,
    auto_renew              boolean      NOT NULL DEFAULT true,
    cancelled_at            timestamptz,
    is_enforced_active      boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_sub_period_dates CHECK (end_date >= start_date),
    CONSTRAINT ex_subscription_no_overlap EXCLUDE USING gist (
        licence_id WITH =,
        daterange(start_date, end_date, '[]') WITH &&
    ) WHERE (is_enforced_active = true)
);
COMMENT ON TABLE billing.subscription_period IS 'GiST exclusion enforces non-overlapping active subscription periods per licence (Rule 10).';

CREATE TABLE billing.payment_order (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id              bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    subscription_period_id  bigint       REFERENCES billing.subscription_period(id) ON UPDATE CASCADE ON DELETE SET NULL,
    order_number            varchar(80)  NOT NULL,
    gateway_name            varchar(60)  NOT NULL,
    gateway_reference_id    varchar(150),
    idempotency_key         varchar(150) NOT NULL,
    order_purpose_id        bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gross_amount            numeric(14,2) NOT NULL,
    tax_amount              numeric(14,2) NOT NULL DEFAULT 0.00,
    net_amount              numeric(14,2) NOT NULL,
    currency_id             bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    payment_status_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    paid_at                 timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_payment_order_number UNIQUE (order_number),
    CONSTRAINT uq_payment_order_idempotency UNIQUE (idempotency_key),
    CONSTRAINT chk_payment_amounts CHECK (gross_amount >= 0 AND tax_amount >= 0 AND net_amount >= 0)
);
COMMENT ON TABLE billing.payment_order IS 'External payment gateway boundary. Never stores raw card or bank account data.';
COMMENT ON COLUMN billing.payment_order.gateway_reference_id IS 'Sensitivity: Sensitive | Tokenised external payment reference';

CREATE TABLE billing.invoice (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_order_id    bigint       NOT NULL REFERENCES billing.payment_order(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    account_id          bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    invoice_number      varchar(80)  NOT NULL,
    invoice_date        date         NOT NULL,
    due_date            date,
    subtotal_amount     numeric(14,2) NOT NULL,
    tax_amount          numeric(14,2) NOT NULL DEFAULT 0.00,
    total_amount        numeric(14,2) NOT NULL,
    currency_id         bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    invoice_status_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    storage_path        varchar(500),
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_invoice_number UNIQUE (invoice_number),
    CONSTRAINT chk_invoice_amounts CHECK (subtotal_amount >= 0 AND tax_amount >= 0 AND total_amount >= 0)
);

CREATE TABLE billing.payment_refund (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_order_id    bigint       NOT NULL REFERENCES billing.payment_order(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    refund_reference    varchar(120) NOT NULL,
    idempotency_key     varchar(150) NOT NULL,
    refund_amount       numeric(14,2) NOT NULL,
    currency_id         bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    refund_status_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reason_text         varchar(500) NOT NULL,
    refunded_at         timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_payment_refund_ref UNIQUE (refund_reference),
    CONSTRAINT uq_payment_refund_idempotency UNIQUE (idempotency_key),
    CONSTRAINT chk_payment_refund_amount CHECK (refund_amount > 0)
);

CREATE TABLE billing.wallet (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id          bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    currency_id         bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    cached_balance      numeric(14,2) NOT NULL DEFAULT 0.00,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_wallet_account_currency UNIQUE (account_id, currency_id),
    CONSTRAINT chk_wallet_balance_non_neg CHECK (cached_balance >= 0)
);

-- Append-Only Wallet Ledger (Rule 10: corrections reference original via reverses_entry_id)
CREATE TABLE billing.wallet_ledger_entry (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    wallet_id           bigint       NOT NULL REFERENCES billing.wallet(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    entry_type_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    amount_signed       numeric(14,2) NOT NULL,
    balance_after       numeric(14,2) NOT NULL,
    currency_id         bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reference_entity    varchar(80),
    reference_id        bigint,
    reverses_entry_id   bigint       REFERENCES billing.wallet_ledger_entry(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    idempotency_key     varchar(150) NOT NULL,
    description         varchar(500) NOT NULL,
    actor_user_id       bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    recorded_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_wallet_ledger_idempotency UNIQUE (idempotency_key),
    CONSTRAINT chk_wallet_ledger_nonzero CHECK (amount_signed <> 0),
    CONSTRAINT chk_wallet_ledger_bal_non_neg CHECK (balance_after >= 0)
);
COMMENT ON TABLE billing.wallet_ledger_entry IS 'Append-only financial ledger. Corrections MUST be new rows referencing reverses_entry_id (Rule 10).';

-- Append-Only Profile Download History (Rule 10)
CREATE TABLE billing.profile_download_history (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    actor_user_id           bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    wallet_ledger_entry_id  bigint       REFERENCES billing.wallet_ledger_entry(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    credits_deducted        numeric(10,2) NOT NULL DEFAULT 0.00,
    currency_id             bigint       REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    download_format         varchar(20)  NOT NULL DEFAULT 'pdf',
    downloaded_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_profile_dl_credits CHECK (credits_deducted >= 0)
);
COMMENT ON TABLE billing.profile_download_history IS 'Append-only log of recruiter/employer resume downloads and associated credit deductions (Rule 10).';
