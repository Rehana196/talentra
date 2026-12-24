-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 99_legacy_migration_map.sql
-- Purpose: Reference mapping from the uploaded prototype PGDMP tables
--          (common.*, public.*, candidate_recruitment.*) into the canonical
--          Section 5-compliant schemas. Run ONLY when migrating an existing
--          prototype database.
-- ============================================================================

-- 1. Geography & Master Data
-- common.countries   -> master_data.country   (country_id -> id)
-- common.states      -> master_data.state     (state_id -> id)
-- common.cities      -> master_data.city      (city_id -> id)
-- common.currencies  -> master_data.currency  (currency_id -> id)
-- common.languages   -> master_data.language  (language_id -> id)
-- candidate_recruitment.skills             -> master_data.skill             (skill_id -> id)
-- candidate_recruitment.recruitment_stages -> master_data.recruitment_stage (stage_id -> id, stage_name -> stage_code/label_key)

-- 2. Security & Organisation (moved out of public schema!)
-- public.roles         -> admin_security.role          (role_id -> id, code -> role_code)
-- public.permissions   -> admin_security.permission    (permission_id -> id, code -> permission_code)
-- public.users         -> admin_security.app_user      (user_id -> id, account_status -> account_status_id lookup)
-- public.organisations -> organisation.organisation    (organisation_id -> id, name -> organisation_name, status -> org_status_id lookup)

-- 3. Profile Module
-- candidate_recruitment.candidate_profiles   -> profile.candidate_profile   (candidate_id -> id, phone -> phone_e164)
-- candidate_recruitment.candidate_education  -> profile.candidate_education (education_id -> id, candidate_id -> candidate_profile_id)
-- candidate_recruitment.candidate_experience -> profile.candidate_experience
-- candidate_recruitment.candidate_skills     -> profile.candidate_skill     (proficiency_level -> proficiency_level_id lookup)
-- candidate_recruitment.candidate_projects   -> profile.candidate_project
-- candidate_recruitment.candidate_resumes    -> profile.resume_version      (resume_id -> id)

-- 4. Recruitment Module
-- candidate_recruitment.job_postings               -> recruitment.job_requirement (job_id -> id, openings -> positions_count, work_mode/job_status -> FKs)
-- candidate_recruitment.job_applications           -> recruitment.job_application (application_id -> id, job_id -> job_requirement_id)
-- candidate_recruitment.application_status_history -> recruitment.application_status_history
-- candidate_recruitment.interviews                 -> recruitment.interview (interview_id -> id, rating -> rating_score)

-- Example conflict-safe migration snippet (run inside a transaction after creating staging schema):
/*
INSERT INTO master_data.skill (skill_name, skill_category)
SELECT trim(skill_name), COALESCE(NULLIF(trim(skill_category), ''), 'general')
FROM legacy_candidate_recruitment.skills
ON CONFLICT (skill_name) DO NOTHING;

INSERT INTO admin_security.app_user (
    email, full_name, preferred_language_id, account_status_id, is_email_verified, created_at, updated_at
)
SELECT
    lower(trim(u.email)),
    COALESCE(NULLIF(trim(u.full_name), ''), split_part(u.email, '@', 1)),
    (SELECT id FROM master_data.language WHERE language_code = 'en'),
    stored_procedures.fn_enum_id('account_status', lower(u.account_status)),
    u.is_email_verified,
    u.created_at,
    u.updated_at
FROM legacy_public.users u
ON CONFLICT (email) DO NOTHING;
*/
