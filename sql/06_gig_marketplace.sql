-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 06_gig_marketplace.sql  (Phase 2C: Gig Marketplace Subsystem)
-- ADR-002: Separate subsystem for gig workers, single-direction applications,
--          non-overlapping gig assignments, and external fulfilment boundary.
-- ============================================================================

CREATE TABLE gig_marketplace.gig_worker_profile (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    display_name            varchar(150) NOT NULL,
    headline                varchar(250),
    bio_text                varchar(2000),
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    hourly_rate             numeric(12,2),
    daily_rate              numeric(12,2),
    rate_currency_id        bigint       REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    average_rating          numeric(3,2) NOT NULL DEFAULT 0.00,
    completed_gigs_count    integer      NOT NULL DEFAULT 0,
    is_available            boolean      NOT NULL DEFAULT true,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_worker_app_user UNIQUE (app_user_id),
    CONSTRAINT chk_gig_worker_rates CHECK (
        (hourly_rate IS NULL OR hourly_rate >= 0) AND
        (daily_rate IS NULL OR daily_rate >= 0) AND
        ((hourly_rate IS NULL AND daily_rate IS NULL) OR rate_currency_id IS NOT NULL)
    ),
    CONSTRAINT chk_gig_worker_rating CHECK (average_rating BETWEEN 0 AND 5),
    CONSTRAINT chk_gig_worker_completed CHECK (completed_gigs_count >= 0)
);

CREATE TABLE gig_marketplace.gig_worker_service (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    skill_id                bigint       NOT NULL REFERENCES master_data.skill(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    service_title           varchar(200) NOT NULL,
    service_rate            numeric(12,2) NOT NULL,
    currency_id             bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    rate_unit_id            bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active               boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_gig_service_rate CHECK (service_rate >= 0)
);

CREATE TABLE gig_marketplace.gig_worker_availability (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    window_start            timestamptz  NOT NULL,
    window_end              timestamptz  NOT NULL,
    availability_type_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_gig_avail_window CHECK (window_end > window_start)
);

CREATE TABLE gig_marketplace.gig_request (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    requester_user_id       bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    work_mode_id            bigint       NOT NULL REFERENCES master_data.work_mode(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    language_id             bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gig_title               varchar(200) NOT NULL,
    gig_description         text         NOT NULL,
    window_start            timestamptz  NOT NULL,
    window_end              timestamptz  NOT NULL,
    pricing_model_id        bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    defined_price           numeric(14,2) NOT NULL,
    currency_id             bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    workers_needed          integer      NOT NULL DEFAULT 1,
    gig_status_id           bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_gig_req_window CHECK (window_end > window_start),
    CONSTRAINT chk_gig_req_price CHECK (defined_price >= 0),
    CONSTRAINT chk_gig_req_workers CHECK (workers_needed > 0)
);
COMMENT ON TABLE gig_marketplace.gig_request IS 'Short-duration project-based gig requests (primary revenue category).';

-- Single-direction applications only (workers apply; requester accepts/rejects)
CREATE TABLE gig_marketplace.gig_application (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_request_id          bigint       NOT NULL REFERENCES gig_marketplace.gig_request(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    application_status_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    worker_note             varchar(1000),
    applied_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at              timestamptz,
    decided_by_user_id      bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_application_req_worker UNIQUE (gig_request_id, gig_worker_profile_id),
    CONSTRAINT chk_gig_app_decided CHECK (decided_at IS NULL OR decided_at >= applied_at)
);

-- Non-overlapping gig assignment windows for same worker (Milestone 10 B35!)
CREATE TABLE gig_marketplace.gig_assignment (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_request_id          bigint       NOT NULL REFERENCES gig_marketplace.gig_request(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gig_application_id      bigint       NOT NULL REFERENCES gig_marketplace.gig_application(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    assignment_start        timestamptz  NOT NULL,
    assignment_end          timestamptz  NOT NULL,
    external_handoff_ref    varchar(150) NOT NULL,
    external_system_name    varchar(80)  NOT NULL DEFAULT 'external_gig_fulfilment',
    reconcile_status_id     bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active               boolean      NOT NULL DEFAULT true,
    handed_off_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_reconciled_at      timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_assignment_handoff UNIQUE (external_handoff_ref),
    CONSTRAINT uq_gig_assignment_application UNIQUE (gig_application_id),
    CONSTRAINT chk_gig_assign_window CHECK (assignment_end > assignment_start),
    CONSTRAINT ex_gig_worker_no_overlap EXCLUDE USING gist (
        gig_worker_profile_id WITH =,
        tstzrange(assignment_start, assignment_end, '[)') WITH &&
    ) WHERE (is_active = true)
);
COMMENT ON TABLE gig_marketplace.gig_assignment IS 'External fulfilment handoff boundary. GiST exclusion prevents overlapping active gig windows per worker.';

-- Earnings figures sourced strictly from external fulfilment system
CREATE TABLE gig_marketplace.gig_external_earning (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_assignment_id       bigint       NOT NULL REFERENCES gig_marketplace.gig_assignment(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    idempotency_key         varchar(150) NOT NULL,
    estimated_amount        numeric(14,2) NOT NULL,
    total_reconciled_amount numeric(14,2) NOT NULL,
    projected_amount        numeric(14,2) NOT NULL,
    currency_id             bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    external_snapshot_at    timestamptz  NOT NULL,
    reconciled_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_earning_idempotency UNIQUE (idempotency_key),
    CONSTRAINT chk_gig_earning_non_neg CHECK (
        estimated_amount >= 0 AND total_reconciled_amount >= 0 AND projected_amount >= 0
    )
);
COMMENT ON COLUMN gig_marketplace.gig_external_earning.total_reconciled_amount IS 'Sensitivity: Sensitive | Sourced from external fulfilment system';

-- Favourite & Blacklisted gig workers per requester/organisation
CREATE TABLE gig_marketplace.gig_worker_list (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE CASCADE,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    list_type_id            bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reason_text             varchar(500),
    added_by_user_id        bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active               boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_worker_list_org_worker UNIQUE (organisation_id, gig_worker_profile_id)
);

CREATE TABLE gig_marketplace.gig_rating (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_assignment_id       bigint       NOT NULL REFERENCES gig_marketplace.gig_assignment(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    rater_user_id           bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    gig_worker_profile_id   bigint       NOT NULL REFERENCES gig_marketplace.gig_worker_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    rating_score            numeric(3,2) NOT NULL,
    review_comment          varchar(1500),
    rated_at                timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_gig_rating_assignment UNIQUE (gig_assignment_id),
    CONSTRAINT chk_gig_rating_score CHECK (rating_score BETWEEN 1 AND 5)
);
