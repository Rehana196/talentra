-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 02_admin_security.sql  (Phase 2A: Administration & Phase 4: Shared Security)
-- Tables: app_user, user_credential, role, permission, role_permission,
--         user_role, consent_record, block_list, audit_log (partitioned),
--         system_error_log.
-- ============================================================================

CREATE TABLE admin_security.app_user (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email               varchar(254) NOT NULL,
    phone_e164          varchar(20),
    phone_country_id    bigint       REFERENCES master_data.country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    full_name           varchar(150) NOT NULL,
    preferred_language_id bigint     NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    account_status_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_email_verified   boolean      NOT NULL DEFAULT false,
    is_phone_verified   boolean      NOT NULL DEFAULT false,
    last_login_at       timestamptz,
    source_timezone     varchar(64)  NOT NULL DEFAULT 'UTC',
    deleted_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_app_user_email UNIQUE (email),
    CONSTRAINT chk_app_user_email_lower CHECK (email = lower(email) AND email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT chk_app_user_phone_e164 CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{6,14}$'),
    CONSTRAINT chk_app_user_phone_country CHECK ((phone_e164 IS NULL) = (phone_country_id IS NULL))
);
COMMENT ON TABLE admin_security.app_user IS 'Platform identity root (soft-deleted via deleted_at). Renamed from reserved word "users".';
COMMENT ON COLUMN admin_security.app_user.email IS 'Sensitivity: Personal | Stored lowercase per Rule 3';
COMMENT ON COLUMN admin_security.app_user.phone_e164 IS 'Sensitivity: Personal | E.164 format with separate country FK';
COMMENT ON COLUMN admin_security.app_user.full_name IS 'Sensitivity: Personal | UTF-8 up to 150 chars, script-agnostic';

CREATE TABLE admin_security.user_credential (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    credential_type_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    password_hash           varchar(255) NOT NULL,
    hash_algorithm          varchar(30)  NOT NULL DEFAULT 'argon2id',
    mfa_secret_token        varchar(255),
    is_mfa_enabled          boolean      NOT NULL DEFAULT false,
    password_changed_at     timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    failed_attempt_count    smallint     NOT NULL DEFAULT 0,
    locked_until            timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_user_credential_user_type UNIQUE (app_user_id, credential_type_id),
    CONSTRAINT chk_user_credential_failed_cnt CHECK (failed_attempt_count >= 0)
);
COMMENT ON COLUMN admin_security.user_credential.password_hash IS 'Sensitivity: Sensitive | Argon2id/bcrypt salted hash, never plaintext';
COMMENT ON COLUMN admin_security.user_credential.mfa_secret_token IS 'Sensitivity: Sensitive | Encrypted/tokenised TOTP reference';

CREATE TABLE admin_security.role (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_code       varchar(50)  NOT NULL,
    label_key       varchar(150) NOT NULL,
    description     varchar(300),
    is_system_role  boolean      NOT NULL DEFAULT true,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_role_role_code UNIQUE (role_code)
);

CREATE TABLE admin_security.permission (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    permission_code varchar(100) NOT NULL,
    module_name     varchar(80)  NOT NULL,
    description     varchar(300) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_permission_permission_code UNIQUE (permission_code)
);

CREATE TABLE admin_security.role_permission (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id         bigint       NOT NULL REFERENCES admin_security.role(id) ON UPDATE CASCADE ON DELETE CASCADE,
    permission_id   bigint       NOT NULL REFERENCES admin_security.permission(id) ON UPDATE CASCADE ON DELETE CASCADE,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_role_permission_pair UNIQUE (role_id, permission_id)
);

CREATE TABLE admin_security.user_role (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id     bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    role_id         bigint       NOT NULL REFERENCES admin_security.role(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    granted_by_user_id bigint    REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    effective_from  timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    effective_until timestamptz,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_user_role_pair UNIQUE (app_user_id, role_id),
    CONSTRAINT chk_user_role_effective_range CHECK (effective_until IS NULL OR effective_until >= effective_from)
);

CREATE TABLE admin_security.consent_record (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    consent_type_id     bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    policy_version      varchar(30)  NOT NULL,
    is_granted          boolean      NOT NULL DEFAULT true,
    source_channel      varchar(50)  NOT NULL,
    ip_address_hash     varchar(64),
    recorded_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    withdrawn_at        timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_consent_withdrawn CHECK (withdrawn_at IS NULL OR withdrawn_at >= recorded_at)
);
COMMENT ON TABLE admin_security.consent_record IS 'GDPR/DPDP consent ledger (hard-delete prohibited for legal audit).';
COMMENT ON COLUMN admin_security.consent_record.ip_address_hash IS 'Sensitivity: Personal | SHA-256 salted hash of client IP';

CREATE TABLE admin_security.block_list (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    blocker_user_id     bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    blocked_user_id     bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    blocked_organisation_id bigint,  -- FK added after organisation.organisation is created
    block_scope_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reason_text         varchar(500),
    is_active           boolean      NOT NULL DEFAULT true,
    blocked_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    unblocked_at        timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_block_list_target_xor CHECK (
        (blocked_user_id IS NOT NULL AND blocked_organisation_id IS NULL) OR
        (blocked_user_id IS NULL AND blocked_organisation_id IS NOT NULL)
    ),
    CONSTRAINT chk_block_list_no_self CHECK (blocked_user_id IS NULL OR blocker_user_id <> blocked_user_id),
    CONSTRAINT chk_block_list_unblocked CHECK (unblocked_at IS NULL OR unblocked_at >= blocked_at)
);
CREATE UNIQUE INDEX uq_block_list_active_user
    ON admin_security.block_list (blocker_user_id, blocked_user_id)
    WHERE is_active = true AND blocked_user_id IS NOT NULL;
CREATE UNIQUE INDEX uq_block_list_active_org
    ON admin_security.block_list (blocker_user_id, blocked_organisation_id)
    WHERE is_active = true AND blocked_organisation_id IS NOT NULL;
COMMENT ON TABLE admin_security.block_list IS 'Blocking rules enforced via PostgreSQL RLS so blocked parties cannot view blocker candidate data.';

-- Partitioned Append-Only Audit Log (Rule 4 & Rule 8)
CREATE TABLE admin_security.audit_log (
    id                  bigint GENERATED ALWAYS AS IDENTITY,
    occurred_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actor_user_id       bigint,
    actor_role_code     varchar(50),
    action_code         varchar(80)  NOT NULL,
    target_schema       varchar(64)  NOT NULL,
    target_table        varchar(64)  NOT NULL,
    target_record_id    bigint,
    outcome_code        varchar(30)  NOT NULL DEFAULT 'success',
    request_id          uuid,
    ip_address_hash     varchar(64),
    detail_payload      jsonb,
    PRIMARY KEY (id, occurred_at),
    CONSTRAINT chk_audit_log_outcome CHECK (outcome_code IN ('success', 'denied', 'failed'))
) PARTITION BY RANGE (occurred_at);

CREATE TABLE admin_security.audit_log_p_2026_10 PARTITION OF admin_security.audit_log
    FOR VALUES FROM ('2026-10-01 00:00:00+00') TO ('2026-11-01 00:00:00+00');
CREATE TABLE admin_security.audit_log_p_2026_11 PARTITION OF admin_security.audit_log
    FOR VALUES FROM ('2026-11-01 00:00:00+00') TO ('2026-12-01 00:00:00+00');
CREATE TABLE admin_security.audit_log_p_2026_12 PARTITION OF admin_security.audit_log
    FOR VALUES FROM ('2026-12-01 00:00:00+00') TO ('2027-01-01 00:00:00+00');
CREATE TABLE admin_security.audit_log_p_2027_01 PARTITION OF admin_security.audit_log
    FOR VALUES FROM ('2027-01-01 00:00:00+00') TO ('2027-02-01 00:00:00+00');
CREATE TABLE admin_security.audit_log_p_default PARTITION OF admin_security.audit_log DEFAULT;
COMMENT ON TABLE admin_security.audit_log IS 'Append-only sensitive action audit trail. Partitioned monthly by occurred_at.';
COMMENT ON COLUMN admin_security.audit_log.detail_payload IS 'Sensitivity: Sensitive | Must contain redacted/tokenised metadata only';

CREATE TABLE admin_security.system_error_log (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    occurred_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    severity_code       varchar(20)  NOT NULL,
    module_name         varchar(80)  NOT NULL,
    error_code          varchar(50),
    error_message       varchar(2000) NOT NULL,
    stack_context       jsonb,
    actor_user_id       bigint,
    request_id          uuid,
    CONSTRAINT chk_system_error_severity CHECK (severity_code IN ('info', 'warning', 'error', 'critical'))
);
COMMENT ON TABLE admin_security.system_error_log IS 'Append-only system and integration error log.';
