-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 05_recruitment.sql  (Phase 1 Common Module: Jobs and Applications)
-- Note: job_application is range-partitioned by applied_at (monthly).
-- ============================================================================

CREATE TABLE recruitment.job_requirement (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id         bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    job_category_id         bigint       NOT NULL REFERENCES master_data.job_category(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    job_role_id             bigint       REFERENCES master_data.job_role(id) ON UPDATE CASCADE ON DELETE SET NULL,
    industry_id             bigint       REFERENCES master_data.industry(id) ON UPDATE CASCADE ON DELETE SET NULL,
    employment_type_id      bigint       NOT NULL REFERENCES master_data.employment_type(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    work_mode_id            bigint       NOT NULL REFERENCES master_data.work_mode(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    language_id             bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    job_title               varchar(200) NOT NULL,
    department              varchar(150),
    job_description         text         NOT NULL,
    min_experience_years    numeric(4,1),
    max_experience_years    numeric(4,1),
    minimum_salary          numeric(14,2),
    maximum_salary          numeric(14,2),
    salary_currency_id      bigint       REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    salary_disclosure_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    positions_count         integer      NOT NULL DEFAULT 1,
    job_status_id           bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    publish_state_id        bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_open_to_consultants  boolean      NOT NULL DEFAULT false,
    posted_at               timestamptz,
    closing_date            date,
    source_system           varchar(60)  NOT NULL DEFAULT 'talentra_web',
    legacy_source_id        varchar(100),
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_job_req_positions CHECK (positions_count > 0),
    CONSTRAINT chk_job_req_exp_range CHECK (
        (min_experience_years IS NULL OR min_experience_years >= 0) AND
        (max_experience_years IS NULL OR max_experience_years >= 0) AND
        (min_experience_years IS NULL OR max_experience_years IS NULL OR max_experience_years >= min_experience_years)
    ),
    CONSTRAINT chk_job_req_salary_range CHECK (
        (minimum_salary IS NULL OR minimum_salary >= 0) AND
        (maximum_salary IS NULL OR maximum_salary >= 0) AND
        (minimum_salary IS NULL OR maximum_salary IS NULL OR maximum_salary >= minimum_salary)
    ),
    CONSTRAINT chk_job_req_salary_currency CHECK (
        (minimum_salary IS NULL AND maximum_salary IS NULL) OR salary_currency_id IS NOT NULL
    )
);
COMMENT ON TABLE recruitment.job_requirement IS 'Core job demand entity for permanent, staffing, campus, apprentice, and managed workforce roles (soft-deleted).';
COMMENT ON COLUMN recruitment.job_requirement.job_description IS 'Sensitivity: Public | Unbounded text justified for rich job descriptions';
COMMENT ON COLUMN recruitment.job_requirement.is_open_to_consultants IS 'Sensitivity: Internal | Enforced via RLS/trigger for consultant sourcing access';

CREATE TABLE recruitment.job_requirement_skill (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_requirement_id  bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE CASCADE,
    skill_id            bigint       NOT NULL REFERENCES master_data.skill(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_mandatory        boolean      NOT NULL DEFAULT true,
    min_years           numeric(4,1),
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_job_req_skill_pair UNIQUE (job_requirement_id, skill_id),
    CONSTRAINT chk_job_req_skill_years CHECK (min_years IS NULL OR min_years BETWEEN 0 AND 50)
);

CREATE TABLE recruitment.questionnaire (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_requirement_id  bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE CASCADE,
    title               varchar(200) NOT NULL,
    is_mandatory        boolean      NOT NULL DEFAULT true,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint
);

CREATE TABLE recruitment.questionnaire_question (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    questionnaire_id    bigint       NOT NULL REFERENCES recruitment.questionnaire(id) ON UPDATE CASCADE ON DELETE CASCADE,
    question_text       varchar(1000) NOT NULL,
    question_type_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    options_json        jsonb,
    is_required         boolean      NOT NULL DEFAULT true,
    sort_order          integer      NOT NULL DEFAULT 1,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_q_question_sort CHECK (sort_order > 0)
);

-- Partitioned high-volume table: job_application (100M+ target scale)
CREATE TABLE recruitment.job_application (
    id                      bigint GENERATED ALWAYS AS IDENTITY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    job_requirement_id      bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    resume_version_id       bigint       REFERENCES profile.resume_version(id) ON UPDATE CASCADE ON DELETE SET NULL,
    current_stage_id        bigint       NOT NULL REFERENCES master_data.recruitment_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    application_status_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    source_channel_id       bigint       REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE SET NULL,
    cover_note              varchar(2000),
    applied_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    PRIMARY KEY (id, applied_at),
    CONSTRAINT uq_job_application_cand_job_month UNIQUE (candidate_profile_id, job_requirement_id, applied_at)
) PARTITION BY RANGE (applied_at);

CREATE TABLE recruitment.job_application_p_2026_01 PARTITION OF recruitment.job_application
    FOR VALUES FROM ('2026-01-01 00:00:00+00') TO ('2026-04-01 00:00:00+00');
CREATE TABLE recruitment.job_application_p_2026_04 PARTITION OF recruitment.job_application
    FOR VALUES FROM ('2026-04-01 00:00:00+00') TO ('2026-07-01 00:00:00+00');
CREATE TABLE recruitment.job_application_p_2026_07 PARTITION OF recruitment.job_application
    FOR VALUES FROM ('2026-07-01 00:00:00+00') TO ('2026-10-01 00:00:00+00');
CREATE TABLE recruitment.job_application_p_2026_10 PARTITION OF recruitment.job_application
    FOR VALUES FROM ('2026-10-01 00:00:00+00') TO ('2027-01-01 00:00:00+00');
CREATE TABLE recruitment.job_application_p_default PARTITION OF recruitment.job_application DEFAULT;

COMMENT ON TABLE recruitment.job_application IS 'Range-partitioned by applied_at (quarterly in demo; monthly in production) for 100M+ row scale.';

-- Registry table enforcing global uniqueness of (candidate_profile_id, job_requirement_id) across partitions
CREATE TABLE recruitment.application_uniqueness_guard (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    job_requirement_id      bigint       NOT NULL REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE CASCADE,
    job_application_id      bigint       NOT NULL,
    applied_at              timestamptz  NOT NULL,
    CONSTRAINT uq_app_guard_candidate_job UNIQUE (candidate_profile_id, job_requirement_id)
);

CREATE TABLE recruitment.application_status_history (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_application_id      bigint       NOT NULL,
    applied_at              timestamptz  NOT NULL,
    previous_status_id      bigint       REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    new_status_id           bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    changed_by_user_id      bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    remarks                 varchar(1000),
    changed_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_app_status_history_app FOREIGN KEY (job_application_id, applied_at)
        REFERENCES recruitment.job_application(id, applied_at) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE recruitment.application_status_history IS 'Append-only status transition history for every job application.';

CREATE TABLE recruitment.interview (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_application_id      bigint       NOT NULL,
    applied_at              timestamptz  NOT NULL,
    interview_round         smallint     NOT NULL DEFAULT 1,
    interview_type_id       bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    interviewer_user_id     bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    interviewer_name        varchar(150),
    scheduled_at            timestamptz  NOT NULL,
    duration_minutes        integer      NOT NULL DEFAULT 45,
    meeting_link            varchar(500),
    interview_status_id     bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    feedback_text           varchar(4000),
    rating_score            numeric(4,2),
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT fk_interview_app FOREIGN KEY (job_application_id, applied_at)
        REFERENCES recruitment.job_application(id, applied_at) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_interview_round CHECK (interview_round > 0),
    CONSTRAINT chk_interview_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_interview_rating CHECK (rating_score IS NULL OR rating_score BETWEEN 0 AND 10)
);

CREATE TABLE recruitment.job_offer (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_application_id      bigint       NOT NULL,
    applied_at              timestamptz  NOT NULL,
    offered_salary          numeric(14,2) NOT NULL,
    salary_currency_id      bigint       NOT NULL REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    offer_status_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    offered_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expected_join_date      date,
    responded_at            timestamptz,
    joined_at               timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT fk_job_offer_app FOREIGN KEY (job_application_id, applied_at)
        REFERENCES recruitment.job_application(id, applied_at) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_job_offer_salary CHECK (offered_salary >= 0)
);
COMMENT ON COLUMN recruitment.job_offer.offered_salary IS 'Sensitivity: Sensitive | Confidential compensation offer';

CREATE TABLE recruitment.shortlist (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organisation_id     bigint       NOT NULL REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE CASCADE,
    job_requirement_id  bigint       REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE SET NULL,
    owner_user_id       bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    shortlist_name      varchar(150) NOT NULL,
    deleted_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint
);

CREATE TABLE recruitment.shortlist_candidate (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shortlist_id            bigint       NOT NULL REFERENCES recruitment.shortlist(id) ON UPDATE CASCADE ON DELETE CASCADE,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    added_by_user_id        bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    notes                   varchar(500),
    added_at                timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_shortlist_candidate_pair UNIQUE (shortlist_id, candidate_profile_id)
);

CREATE TABLE recruitment.bookmark (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    candidate_profile_id    bigint       REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    job_requirement_id      bigint       REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE CASCADE,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_bookmark_target_xor CHECK (
        (candidate_profile_id IS NOT NULL AND job_requirement_id IS NULL) OR
        (candidate_profile_id IS NULL AND job_requirement_id IS NOT NULL)
    )
);

CREATE TABLE recruitment.job_search_history (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    app_user_id             bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    search_query_text       varchar(500),
    filters_json            jsonb,
    result_count            integer      NOT NULL DEFAULT 0,
    searched_at             timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_job_search_result_cnt CHECK (result_count >= 0)
);
