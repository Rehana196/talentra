-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 11_analytics_and_tier3.sql  (Phase 4 Star Schema + Tier 3 Optional Stretch)
-- Naming Rule 8: Analytical objects prefixed dim_, fact_, agg_, mv_.
-- ============================================================================

CREATE TABLE analytics.dim_date (
    date_key        integer      PRIMARY KEY, -- YYYYMMDD
    calendar_date   date         NOT NULL,
    year_num        smallint     NOT NULL,
    quarter_num     smallint     NOT NULL,
    month_num       smallint     NOT NULL,
    month_name      varchar(20)  NOT NULL,
    week_of_year    smallint     NOT NULL,
    day_of_week     smallint     NOT NULL,
    is_weekend      boolean      NOT NULL DEFAULT false,
    CONSTRAINT uq_dim_date_calendar_date UNIQUE (calendar_date)
);

CREATE TABLE analytics.dim_organisation (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id     bigint       NOT NULL,
    organisation_name   varchar(255) NOT NULL,
    org_type_code       varchar(60)  NOT NULL,
    industry_name       varchar(150),
    verification_code   varchar(60)  NOT NULL,
    effective_from      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    effective_to        timestamptz,
    is_current          boolean      NOT NULL DEFAULT true
);

CREATE TABLE analytics.dim_location (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_id         bigint       NOT NULL,
    city_name       varchar(100) NOT NULL,
    state_name      varchar(100) NOT NULL,
    country_name    varchar(100) NOT NULL,
    country_code    char(2)      NOT NULL,
    CONSTRAINT uq_dim_location_city UNIQUE (city_id)
);

CREATE TABLE analytics.dim_job_category (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_category_id     bigint       NOT NULL,
    job_category_code   varchar(60)  NOT NULL,
    is_primary_revenue  boolean      NOT NULL DEFAULT false,
    CONSTRAINT uq_dim_job_category_id UNIQUE (job_category_id)
);

-- SCD Type 2 Dimension for Candidate Profiles (Milestone 18 B58)
CREATE TABLE analytics.dim_candidate (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL,
    experience_band         varchar(30)  NOT NULL,
    city_name               varchar(100),
    country_code            char(2),
    completion_band         varchar(30)  NOT NULL,
    is_duplicate_flag       boolean      NOT NULL DEFAULT false,
    valid_from              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valid_to                timestamptz,
    is_current              boolean      NOT NULL DEFAULT true,
    CONSTRAINT chk_dim_cand_valid_range CHECK (valid_to IS NULL OR valid_to >= valid_from)
);
CREATE UNIQUE INDEX uq_dim_candidate_current
    ON analytics.dim_candidate (candidate_profile_id)
    WHERE is_current = true;
COMMENT ON TABLE analytics.dim_candidate IS 'SCD Type 2 candidate dimension. PII stripped (no email/phone/DOB/name).';

-- Fact Tables
CREATE TABLE analytics.fact_application (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_application_id      bigint       NOT NULL,
    date_key                integer      NOT NULL REFERENCES analytics.dim_date(date_key),
    dim_candidate_id        bigint       REFERENCES analytics.dim_candidate(id),
    dim_organisation_id     bigint       REFERENCES analytics.dim_organisation(id),
    dim_job_category_id     bigint       REFERENCES analytics.dim_job_category(id),
    dim_location_id         bigint       REFERENCES analytics.dim_location(id),
    stage_code              varchar(50)  NOT NULL,
    application_status_code varchar(60)  NOT NULL,
    time_to_shortlist_hours numeric(10,2),
    time_to_offer_days      numeric(8,2),
    is_hired                boolean      NOT NULL DEFAULT false,
    applied_at              timestamptz  NOT NULL
);

CREATE TABLE analytics.fact_gig_assignment (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gig_assignment_id       bigint       NOT NULL,
    date_key                integer      NOT NULL REFERENCES analytics.dim_date(date_key),
    dim_organisation_id     bigint       REFERENCES analytics.dim_organisation(id),
    estimated_amount        numeric(14,2) NOT NULL DEFAULT 0.00,
    reconciled_amount       numeric(14,2) NOT NULL DEFAULT 0.00,
    projected_amount        numeric(14,2) NOT NULL DEFAULT 0.00,
    currency_code           char(3)      NOT NULL,
    rating_score            numeric(3,2),
    duration_hours          numeric(10,2),
    CONSTRAINT uq_fact_gig_assignment_id UNIQUE (gig_assignment_id)
);

CREATE TABLE analytics.fact_wallet_transaction (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    wallet_ledger_entry_id  bigint       NOT NULL,
    date_key                integer      NOT NULL REFERENCES analytics.dim_date(date_key),
    account_id              bigint       NOT NULL,
    entry_type_code         varchar(60)  NOT NULL,
    amount_signed           numeric(14,2) NOT NULL,
    currency_code           char(3)      NOT NULL,
    recorded_at             timestamptz  NOT NULL,
    CONSTRAINT uq_fact_wallet_tx_entry UNIQUE (wallet_ledger_entry_id)
);

-- Pre-Aggregated Reporting Marts
CREATE TABLE analytics.agg_daily_funnel (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_key            integer      NOT NULL REFERENCES analytics.dim_date(date_key),
    dim_job_category_id bigint       REFERENCES analytics.dim_job_category(id),
    applied_count       bigint       NOT NULL DEFAULT 0,
    shortlisted_count   bigint       NOT NULL DEFAULT 0,
    interviewed_count   bigint       NOT NULL DEFAULT 0,
    offered_count       bigint       NOT NULL DEFAULT 0,
    joined_count        bigint       NOT NULL DEFAULT 0,
    rejected_count      bigint       NOT NULL DEFAULT 0,
    refreshed_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE analytics.agg_daily_revenue (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_key            integer      NOT NULL REFERENCES analytics.dim_date(date_key),
    currency_code       char(3)      NOT NULL,
    recharge_total      numeric(16,2) NOT NULL DEFAULT 0.00,
    credit_spend_total  numeric(16,2) NOT NULL DEFAULT 0.00,
    gig_reconciled_total numeric(16,2) NOT NULL DEFAULT 0.00,
    refreshed_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_agg_daily_revenue_key UNIQUE (date_key, currency_code)
);

-- ============================================================================
-- Tier 3 Optional Stretch Module (Explicitly Labelled per Section 7)
-- ============================================================================
CREATE TABLE tier3_optional.salary_benchmark (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_role_id         bigint       NOT NULL REFERENCES master_data.job_role(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    city_id             bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    experience_band     varchar(30)  NOT NULL,
    p25_salary          numeric(14,2) NOT NULL,
    p50_salary          numeric(14,2) NOT NULL,
    p75_salary          numeric(14,2) NOT NULL,
    currency_id         bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    source_attribution  varchar(150) NOT NULL,
    refreshed_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_sal_bench_order CHECK (p25_salary <= p50_salary AND p50_salary <= p75_salary)
);

CREATE TABLE tier3_optional.company_rating (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id     bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE CASCADE,
    overall_rating      numeric(3,2) NOT NULL,
    review_count        integer      NOT NULL DEFAULT 0,
    source_attribution  varchar(150) NOT NULL,
    refreshed_at        timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_company_rating_org_src UNIQUE (organisation_id, source_attribution),
    CONSTRAINT chk_company_rating_range CHECK (overall_rating BETWEEN 0 AND 5)
);

CREATE TABLE tier3_optional.trending_job_snapshot (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    snapshot_date       date         NOT NULL,
    job_requirement_id  bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE CASCADE,
    applications_24h    integer      NOT NULL DEFAULT 0,
    views_24h           integer      NOT NULL DEFAULT 0,
    trend_score         numeric(8,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT uq_trending_snap_date_job UNIQUE (snapshot_date, job_requirement_id)
);

CREATE TABLE tier3_optional.dashboard_aggregate (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    metric_key          varchar(100) NOT NULL,
    dimension_scope     varchar(100) NOT NULL DEFAULT 'global',
    metric_value        numeric(18,4) NOT NULL,
    computed_at         timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_dashboard_agg_key_scope UNIQUE (metric_key, dimension_scope)
);

CREATE TABLE tier3_optional.feature_flag (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    flag_key            varchar(100) NOT NULL,
    description         varchar(300) NOT NULL,
    is_enabled          boolean      NOT NULL DEFAULT false,
    rollout_pct         numeric(5,2) NOT NULL DEFAULT 0.00,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_feature_flag_key UNIQUE (flag_key),
    CONSTRAINT chk_feature_flag_rollout CHECK (rollout_pct BETWEEN 0 AND 100)
);
