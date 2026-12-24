-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 03_organisation.sql  (Phase 2B: Organisation and Account)
-- Tables: account, account_administrator, organisation, organisation_location,
--         organisation_tax_identifier, organisation_verification,
--         recruiter_organisation_map (effective-dated, non-overlapping).
-- ============================================================================

CREATE TABLE organisation.account (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_name        varchar(200) NOT NULL,
    account_code        varchar(60)  NOT NULL,
    account_status_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    billing_email       varchar(254) NOT NULL,
    primary_currency_id bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    deleted_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_account_account_code UNIQUE (account_code),
    CONSTRAINT chk_account_billing_email_lower CHECK (billing_email = lower(billing_email))
);
COMMENT ON COLUMN organisation.account.billing_email IS 'Sensitivity: Internal | Lowercase billing contact';

CREATE TABLE organisation.account_administrator (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id          bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE CASCADE,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_primary          boolean      NOT NULL DEFAULT false,
    is_active           boolean      NOT NULL DEFAULT true,
    assigned_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_account_admin_pair UNIQUE (account_id, app_user_id)
);
CREATE UNIQUE INDEX uq_account_admin_single_primary
    ON organisation.account_administrator (account_id)
    WHERE is_primary = true AND is_active = true;

CREATE TABLE organisation.organisation (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id              bigint       NOT NULL REFERENCES organisation.account(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    parent_organisation_id  bigint       REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE SET NULL,
    organisation_name       varchar(255) NOT NULL,
    legal_name              varchar(255),
    org_type_id             bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    industry_id             bigint       REFERENCES master_data.industry(id) ON UPDATE CASCADE ON DELETE SET NULL,
    verification_status_id  bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    org_status_id           bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    website_url             varchar(500),
    company_size_band_id    bigint       REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE SET NULL,
    founded_year            smallint,
    company_description     text,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_org_no_self_parent CHECK (parent_organisation_id IS NULL OR parent_organisation_id <> id),
    CONSTRAINT chk_org_founded_year CHECK (founded_year IS NULL OR founded_year BETWEEN 1800 AND 2100)
);
COMMENT ON TABLE organisation.organisation IS 'Employer, staffing agency, client, or campus institution with self-referencing hierarchy (soft-deleted).';
COMMENT ON COLUMN organisation.organisation.company_description IS 'Sensitivity: Public | Unbounded text justified for company overview';

-- Wire deferred FK from admin_security.block_list
ALTER TABLE admin_security.block_list
    ADD CONSTRAINT fk_block_list_blocked_organisation
    FOREIGN KEY (blocked_organisation_id) REFERENCES organisation.organisation(id)
    ON UPDATE CASCADE ON DELETE CASCADE;

CREATE TABLE organisation.organisation_location (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id     bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE CASCADE,
    city_id             bigint       NOT NULL REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    location_label      varchar(100) NOT NULL,
    address_line_1      varchar(255) NOT NULL,
    address_line_2      varchar(255),
    postal_code         varchar(20),
    latitude            numeric(9,6),
    longitude           numeric(9,6),
    coord_source        varchar(50),
    is_headquarters     boolean      NOT NULL DEFAULT false,
    deleted_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_org_loc_lat CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_org_loc_lng CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);
CREATE UNIQUE INDEX uq_org_location_single_hq
    ON organisation.organisation_location (organisation_id)
    WHERE is_headquarters = true AND deleted_at IS NULL;

CREATE TABLE organisation.organisation_tax_identifier (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id     bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    country_id          bigint       NOT NULL REFERENCES master_data.country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    identifier_type_id  bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    identifier_value    varchar(100) NOT NULL,
    masked_display      varchar(40)  NOT NULL,
    is_primary          boolean      NOT NULL DEFAULT false,
    verified_at         timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_org_tax_country_type_val UNIQUE (country_id, identifier_type_id, identifier_value),
    CONSTRAINT chk_org_tax_non_empty CHECK (length(trim(identifier_value)) >= 4)
);
COMMENT ON COLUMN organisation.organisation_tax_identifier.identifier_value IS 'Sensitivity: Sensitive | GST/CIN/EIN/PAN tax ID; encrypted at rest / masked on read';
COMMENT ON COLUMN organisation.organisation_tax_identifier.masked_display IS 'Sensitivity: Internal | Masked display string (e.g. ****1234)';

CREATE TABLE organisation.organisation_verification (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    provider_name           varchar(100) NOT NULL,
    external_reference_id   varchar(150),
    idempotency_key         varchar(150) NOT NULL,
    verification_status_id  bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    verified_by_user_id     bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    outcome_summary         varchar(500),
    submitted_at            timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_org_verification_idempotency UNIQUE (idempotency_key),
    CONSTRAINT chk_org_verification_decided CHECK (decided_at IS NULL OR decided_at >= submitted_at)
);
COMMENT ON TABLE organisation.organisation_verification IS 'External company registration & tax verification boundary (stores status & lookup ref only).';

-- Effective-dated Recruiter Mapping (Milestone 10 B34: no overlapping periods)
CREATE TABLE organisation.recruiter_organisation_map (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    recruiter_user_id   bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    organisation_id     bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    effective_from      date         NOT NULL,
    effective_to        date,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_recruiter_map_dates CHECK (effective_to IS NULL OR effective_to >= effective_from),
    CONSTRAINT ex_recruiter_org_no_overlap EXCLUDE USING gist (
        recruiter_user_id WITH =,
        organisation_id WITH =,
        daterange(effective_from, COALESCE(effective_to, '9999-12-31'::date), '[]') WITH &&
    ) WHERE (is_active = true)
);
COMMENT ON TABLE organisation.recruiter_organisation_map IS 'Owning module for mapped recruiters. Used by RLS to restrict recruiter access to assigned company jobs only.';
