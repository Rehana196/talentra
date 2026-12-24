-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 04_profile.sql  (Phase 1 Common Module: Candidate Profile + Tier 2)
-- ============================================================================

CREATE TABLE profile.candidate_profile (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    first_name              varchar(150) NOT NULL,
    last_name               varchar(150),
    email                   varchar(254) NOT NULL,
    phone_e164              varchar(20),
    phone_country_id        bigint       REFERENCES master_data.country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    date_of_birth           date,
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    preferred_language_id   bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    headline                varchar(250),
    professional_summary    text,
    total_experience_years  numeric(4,1),
    current_salary          numeric(14,2),
    expected_salary         numeric(14,2),
    salary_currency_id      bigint       REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    salary_disclosure_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    notice_period_days      smallint,
    availability_status_id  bigint       REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE SET NULL,
    national_id_token       varchar(150),
    linkedin_url            varchar(500),
    github_url              varchar(500),
    source_system           varchar(60)  NOT NULL DEFAULT 'talentra_web',
    legacy_source_id        varchar(100),
    is_duplicate_flag       boolean      NOT NULL DEFAULT false,
    profile_completion_pct  numeric(5,2) NOT NULL DEFAULT 0.00,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_candidate_profile_app_user UNIQUE (app_user_id),
    CONSTRAINT uq_candidate_profile_email_active UNIQUE (email),
    CONSTRAINT chk_candidate_email_lower CHECK (email = lower(email)),
    CONSTRAINT chk_candidate_phone_e164 CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{6,14}$'),
    CONSTRAINT chk_candidate_phone_country CHECK ((phone_e164 IS NULL) = (phone_country_id IS NULL)),
    CONSTRAINT chk_candidate_exp_years CHECK (total_experience_years IS NULL OR total_experience_years BETWEEN 0 AND 70),
    CONSTRAINT chk_candidate_salary_non_neg CHECK (
        (current_salary IS NULL OR current_salary >= 0) AND
        (expected_salary IS NULL OR expected_salary >= 0)
    ),
    CONSTRAINT chk_candidate_salary_currency CHECK (
        (current_salary IS NULL AND expected_salary IS NULL) OR salary_currency_id IS NOT NULL
    ),
    CONSTRAINT chk_candidate_notice_days CHECK (notice_period_days IS NULL OR notice_period_days BETWEEN 0 AND 365),
    CONSTRAINT chk_candidate_completion_pct CHECK (profile_completion_pct BETWEEN 0 AND 100)
);
COMMENT ON TABLE profile.candidate_profile IS 'Core candidate profile (soft-deleted). Supports duplicate tagging from legacy migration. Recruiters cannot insert candidates on a candidate behalf.';
COMMENT ON COLUMN profile.candidate_profile.email IS 'Sensitivity: Personal | Primary lowercase email';
COMMENT ON COLUMN profile.candidate_profile.phone_e164 IS 'Sensitivity: Personal | E.164 phone';
COMMENT ON COLUMN profile.candidate_profile.date_of_birth IS 'Sensitivity: Personal | Restricted birth date';
COMMENT ON COLUMN profile.candidate_profile.national_id_token IS 'Sensitivity: Sensitive | Verification token only; raw national ID never stored';
COMMENT ON COLUMN profile.candidate_profile.current_salary IS 'Sensitivity: Personal | Distinguishes undisclosed vs zero via salary_disclosure_id';

CREATE TABLE profile.candidate_contact (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    contact_type_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    contact_value           varchar(254) NOT NULL,
    country_id              bigint       REFERENCES master_data.country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_primary              boolean      NOT NULL DEFAULT false,
    is_verified             boolean      NOT NULL DEFAULT false,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint
);
COMMENT ON COLUMN profile.candidate_contact.contact_value IS 'Sensitivity: Personal | Secondary email/phone/messaging handle';

CREATE TABLE profile.candidate_education (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    qualification_id        bigint       REFERENCES master_data.qualification(id) ON UPDATE CASCADE ON DELETE SET NULL,
    institution_name        varchar(255) NOT NULL,
    degree_name             varchar(150) NOT NULL,
    specialization          varchar(150),
    start_date              date,
    end_date                date,
    is_current              boolean      NOT NULL DEFAULT false,
    grade_text              varchar(50),
    language_id             bigint       REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE SET NULL,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_cand_edu_dates CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_cand_edu_current CHECK (NOT is_current OR end_date IS NULL)
);

CREATE TABLE profile.candidate_experience (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    employment_type_id      bigint       REFERENCES master_data.employment_type(id) ON UPDATE CASCADE ON DELETE SET NULL,
    company_name            varchar(255) NOT NULL,
    job_title               varchar(150) NOT NULL,
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    start_date              date,
    end_date                date,
    is_current              boolean      NOT NULL DEFAULT false,
    description_text        varchar(4000),
    language_id             bigint       REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE SET NULL,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_cand_exp_dates CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_cand_exp_current CHECK (NOT is_current OR end_date IS NULL)
);

CREATE TABLE profile.candidate_skill (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    skill_id                bigint       NOT NULL REFERENCES master_data.skill(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    proficiency_level_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    years_of_experience     numeric(4,1),
    is_primary              boolean      NOT NULL DEFAULT false,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_candidate_skill_pair UNIQUE (candidate_profile_id, skill_id),
    CONSTRAINT chk_cand_skill_years CHECK (years_of_experience IS NULL OR years_of_experience BETWEEN 0 AND 60)
);

CREATE TABLE profile.candidate_language (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    language_id             bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    proficiency_level_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    can_read                boolean      NOT NULL DEFAULT true,
    can_write               boolean      NOT NULL DEFAULT true,
    can_speak               boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_candidate_language_pair UNIQUE (candidate_profile_id, language_id)
);

CREATE TABLE profile.candidate_project (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    project_title           varchar(255) NOT NULL,
    role_title              varchar(150),
    project_description     varchar(4000),
    outcome_summary         varchar(1000),
    technologies_used       varchar(1000),
    project_url             varchar(500),
    start_date              date,
    end_date                date,
    language_id             bigint       REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE SET NULL,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_cand_proj_dates CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

-- Tier 2: Resume Templates & Versions
CREATE TABLE profile.resume_template (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    template_code       varchar(60)  NOT NULL,
    template_name       varchar(150) NOT NULL,
    category_label      varchar(80)  NOT NULL,
    preview_url         varchar(500),
    is_premium          boolean      NOT NULL DEFAULT false,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_resume_template_code UNIQUE (template_code)
);

CREATE TABLE profile.resume_version (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    resume_template_id      bigint       REFERENCES profile.resume_template(id) ON UPDATE CASCADE ON DELETE SET NULL,
    version_number          integer      NOT NULL DEFAULT 1,
    file_name               varchar(255) NOT NULL,
    file_type               varchar(50)  NOT NULL,
    file_size_bytes         bigint,
    storage_provider        varchar(50)  NOT NULL DEFAULT 's3',
    storage_path            varchar(1000) NOT NULL,
    parsed_body_text        text,
    language_id             bigint       REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE SET NULL,
    is_primary              boolean      NOT NULL DEFAULT false,
    deleted_at              timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_resume_version_num UNIQUE (candidate_profile_id, version_number),
    CONSTRAINT chk_resume_size CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
    CONSTRAINT chk_resume_ver_num CHECK (version_number > 0)
);
CREATE UNIQUE INDEX uq_resume_version_single_primary
    ON profile.resume_version (candidate_profile_id)
    WHERE is_primary = true AND deleted_at IS NULL;
COMMENT ON COLUMN profile.resume_version.parsed_body_text IS 'Sensitivity: Personal | Unbounded text justified for full-text resume body search';

-- Tier 2: Assessments, Course Enrolments, Completion Scoring
CREATE TABLE profile.assessment (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_code     varchar(60)  NOT NULL,
    title               varchar(200) NOT NULL,
    skill_id            bigint       REFERENCES master_data.skill(id) ON UPDATE CASCADE ON DELETE SET NULL,
    max_score           numeric(6,2) NOT NULL DEFAULT 100.00,
    pass_score          numeric(6,2) NOT NULL DEFAULT 60.00,
    duration_minutes    integer      NOT NULL DEFAULT 30,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_assessment_code UNIQUE (assessment_code),
    CONSTRAINT chk_assessment_scores CHECK (max_score > 0 AND pass_score BETWEEN 0 AND max_score),
    CONSTRAINT chk_assessment_duration CHECK (duration_minutes > 0)
);

CREATE TABLE profile.candidate_assessment (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    assessment_id           bigint       NOT NULL REFERENCES profile.assessment(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    score_obtained          numeric(6,2) NOT NULL,
    percentage_score        numeric(5,2) NOT NULL,
    is_passed               boolean      NOT NULL DEFAULT false,
    attempted_at            timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_cand_assess_pct CHECK (percentage_score BETWEEN 0 AND 100)
);

CREATE TABLE profile.course_enrolment (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    course_provider         varchar(120) NOT NULL,
    course_title            varchar(250) NOT NULL,
    skill_id                bigint       REFERENCES master_data.skill(id) ON UPDATE CASCADE ON DELETE SET NULL,
    enrolment_status_id     bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    progress_pct            numeric(5,2) NOT NULL DEFAULT 0.00,
    enrolled_at             timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at            timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT chk_course_progress CHECK (progress_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_course_completed CHECK (completed_at IS NULL OR completed_at >= enrolled_at)
);

CREATE TABLE profile.profile_completion_score (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    total_score_pct         numeric(5,2) NOT NULL,
    has_summary             boolean      NOT NULL DEFAULT false,
    has_education           boolean      NOT NULL DEFAULT false,
    has_experience          boolean      NOT NULL DEFAULT false,
    has_skills              boolean      NOT NULL DEFAULT false,
    has_resume              boolean      NOT NULL DEFAULT false,
    calculated_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_profile_completion_candidate UNIQUE (candidate_profile_id),
    CONSTRAINT chk_completion_score_range CHECK (total_score_pct BETWEEN 0 AND 100)
);

-- Append-Only View History & Activity Log (Rule 10)
CREATE TABLE profile.profile_view_history (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    viewer_user_id          bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    viewer_organisation_id  bigint       REFERENCES organisation.organisation(id) ON UPDATE CASCADE ON DELETE SET NULL,
    view_source             varchar(60)  NOT NULL DEFAULT 'search_results',
    viewed_at               timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP
);
COMMENT ON TABLE profile.profile_view_history IS 'Append-only log of employer/recruiter profile views (Rule 10).';

CREATE TABLE profile.candidate_activity_log (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    activity_type_id        bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reference_entity        varchar(80),
    reference_id            bigint,
    occurred_at             timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP
);
COMMENT ON TABLE profile.candidate_activity_log IS 'Append-only candidate activity events (login, profile update, resume download).';

CREATE TABLE profile.referral_tracking (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    referrer_user_id        bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    referred_email          varchar(254) NOT NULL,
    referred_candidate_id   bigint       REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE SET NULL,
    referral_code           varchar(40)  NOT NULL,
    referral_status_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    referred_at             timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    converted_at            timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_referral_code_email UNIQUE (referral_code, referred_email),
    CONSTRAINT chk_referral_email_lower CHECK (referred_email = lower(referred_email))
);
