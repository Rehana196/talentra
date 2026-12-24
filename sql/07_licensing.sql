-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 07_licensing.sql  (Phase 3A: Licences, Seats, Devices & Sessions - Rule 9)
-- ============================================================================

CREATE TABLE licensing.licence (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id              bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    licence_key_token       varchar(120) NOT NULL,
    max_users               integer      NOT NULL,
    max_devices_per_user    integer      NOT NULL,
    licence_status_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    issued_at               timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at              timestamptz,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_licence_key_token UNIQUE (licence_key_token),
    CONSTRAINT chk_licence_max_users_pos CHECK (max_users > 0),
    CONSTRAINT chk_licence_max_devices_pos CHECK (max_devices_per_user > 0),
    CONSTRAINT chk_licence_expiry CHECK (expires_at IS NULL OR expires_at > issued_at)
);
COMMENT ON TABLE licensing.licence IS 'Subscription licence enforcing positive max_users and max_devices_per_user (Rule 9).';
COMMENT ON COLUMN licensing.licence.licence_key_token IS 'Sensitivity: Sensitive | Tokenised licence identifier';

CREATE TABLE licensing.seat_allocation (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    licence_id          bigint       NOT NULL REFERENCES licensing.licence(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    seat_status_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    allocated_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at          timestamptz,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_seat_revoked CHECK (revoked_at IS NULL OR revoked_at >= allocated_at)
);
CREATE UNIQUE INDEX uq_seat_allocation_active_user
    ON licensing.seat_allocation (licence_id, app_user_id)
    WHERE is_active = true;

CREATE TABLE licensing.registered_device (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    device_identifier   varchar(200) NOT NULL,
    device_name         varchar(150),
    platform_name       varchar(60),
    is_trusted          boolean      NOT NULL DEFAULT false,
    is_revoked          boolean      NOT NULL DEFAULT false,
    first_seen_at       timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_registered_device_user_dev UNIQUE (app_user_id, device_identifier)
);
COMMENT ON COLUMN licensing.registered_device.device_identifier IS 'Sensitivity: Internal | Hashed/fingerprinted device identifier';

CREATE TABLE licensing.user_session (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    licence_id              bigint       REFERENCES licensing.licence(id) ON UPDATE CASCADE ON DELETE SET NULL,
    registered_device_id    bigint       NOT NULL REFERENCES licensing.registered_device(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    session_token_hash      varchar(128) NOT NULL,
    session_status_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    started_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_activity_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at              timestamptz  NOT NULL,
    ended_at                timestamptz,
    ip_address_hash         varchar(64),
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_user_session_token_hash UNIQUE (session_token_hash),
    CONSTRAINT chk_user_session_expires CHECK (expires_at > started_at),
    CONSTRAINT chk_user_session_ended CHECK (ended_at IS NULL OR ended_at >= started_at)
);
COMMENT ON COLUMN licensing.user_session.session_token_hash IS 'Sensitivity: Sensitive | SHA-256 hash of opaque session token';

CREATE TABLE licensing.login_attempt (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    attempted_email         varchar(254) NOT NULL,
    device_identifier       varchar(200),
    outcome_code            varchar(40)  NOT NULL,
    failure_reason          varchar(200),
    ip_address_hash         varchar(64),
    attempted_at            timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_login_attempt_outcome CHECK (
        outcome_code IN ('success', 'invalid_credentials', 'device_limit_exceeded', 'account_locked', 'licence_expired', 'no_active_seat')
    )
);
COMMENT ON TABLE licensing.login_attempt IS 'Append-only login history including device-limit enforcement rejections.';

CREATE TABLE licensing.revocation_event (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    target_type_code        varchar(30)  NOT NULL,
    target_record_id        bigint       NOT NULL,
    revoked_by_user_id      bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reason_text             varchar(500) NOT NULL,
    revoked_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_revocation_target_type CHECK (target_type_code IN ('device', 'session', 'seat', 'licence'))
);
COMMENT ON TABLE licensing.revocation_event IS 'Append-only audit record for device, session, seat, and licence revocations (Rule 9).';
