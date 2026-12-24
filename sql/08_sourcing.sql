-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 08_sourcing.sql  (Phase 3B: Sourcing & Consultant Requests)
-- ============================================================================

CREATE TABLE sourcing.consultant_profile (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    agency_name             varchar(200),
    specialization_summary  varchar(1000),
    commission_rate_pct     numeric(5,2),
    verification_status_id  bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active               boolean      NOT NULL DEFAULT true,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_consultant_profile_user UNIQUE (app_user_id),
    CONSTRAINT chk_consultant_commission_pct CHECK (commission_rate_pct IS NULL OR commission_rate_pct BETWEEN 0 AND 100)
);

-- Consultant can only request/work on job_requirement where is_open_to_consultants = true
-- (Enforced by trigger + RLS in 13_security_rls_and_triggers.sql)
CREATE TABLE sourcing.sourcing_request (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_requirement_id      bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    consultant_profile_id   bigint       NOT NULL REFERENCES sourcing.consultant_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    request_status_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    proposal_note           varchar(1000),
    employer_decision_note  varchar(1000),
    decided_by_user_id      bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    requested_at            timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at              timestamptz,
    shortlist_id            bigint       REFERENCES recruitment.shortlist(id) ON UPDATE CASCADE ON DELETE SET NULL,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_sourcing_req_job_consultant UNIQUE (job_requirement_id, consultant_profile_id),
    CONSTRAINT chk_sourcing_req_decided CHECK (decided_at IS NULL OR decided_at >= requested_at)
);

CREATE TABLE sourcing.outreach_batch (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    job_requirement_id      bigint       REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE SET NULL,
    sender_user_id          bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    batch_name              varchar(150) NOT NULL,
    channel_type_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    message_subject         varchar(250),
    message_template_key    varchar(150),
    recipient_count         integer      NOT NULL DEFAULT 0,
    credits_charged         numeric(12,2) NOT NULL DEFAULT 0.00,
    batch_status_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    sent_at                 timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_outreach_recipient_cnt CHECK (recipient_count >= 0),
    CONSTRAINT chk_outreach_credits CHECK (credits_charged >= 0)
);

CREATE TABLE sourcing.outreach_recipient (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    outreach_batch_id       bigint       NOT NULL REFERENCES sourcing.outreach_batch(id) ON UPDATE CASCADE ON DELETE CASCADE,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    delivery_status_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    external_message_ref    varchar(150),
    sent_at                 timestamptz,
    responded_at            timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_outreach_recipient_batch_cand UNIQUE (outreach_batch_id, candidate_profile_id)
);
