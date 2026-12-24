-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 13_security_rls_and_triggers.sql
-- Purpose: Database-enforced RBAC roles, append-only triggers, business rule
--          triggers, and Row-Level Security (RLS) policies per Section 3.
-- ============================================================================

-- 1. Database Roles matching Talentra Actors (Section 3)
DO $$
DECLARE
    r text;
BEGIN
    FOREACH r IN ARRAY ARRAY[
        'role_super_admin',
        'role_admin',
        'role_account_admin',
        'role_guest',
        'role_candidate',
        'role_employer',
        'role_recruiter',
        'role_consultant',
        'role_placement_officer'
    ]
    LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('CREATE ROLE %I NOLOGIN NOINHERIT', r);
        END IF;
    END LOOP;
END;
$$;

-- Grant basic schema usage
GRANT USAGE ON SCHEMA master_data, reporting_views TO
    role_super_admin, role_admin, role_account_admin, role_guest,
    role_candidate, role_employer, role_recruiter, role_consultant, role_placement_officer;
GRANT SELECT ON ALL TABLES IN SCHEMA master_data TO
    role_super_admin, role_admin, role_account_admin, role_guest,
    role_candidate, role_employer, role_recruiter, role_consultant, role_placement_officer;

GRANT USAGE ON SCHEMA profile, recruitment, organisation, sourcing, gig_marketplace, billing, licensing, notifications, admin_security TO
    role_super_admin, role_admin, role_account_admin, role_candidate,
    role_employer, role_recruiter, role_consultant, role_placement_officer;

GRANT SELECT ON profile.candidate_profile TO role_candidate, role_employer, role_recruiter, role_consultant, role_placement_officer, role_admin, role_super_admin;
GRANT INSERT, UPDATE ON profile.candidate_profile TO role_candidate, role_admin, role_super_admin;
-- Explicitly NO INSERT grant on candidate_profile for role_recruiter (Section 3 rule!)

GRANT SELECT, UPDATE ON recruitment.job_requirement TO role_recruiter, role_employer, role_admin, role_super_admin;
GRANT SELECT ON recruitment.job_requirement TO role_consultant, role_candidate, role_placement_officer, role_guest;
GRANT SELECT, INSERT, UPDATE ON sourcing.sourcing_request TO role_consultant, role_employer, role_admin, role_super_admin;

-- Append-only: explicitly NO UPDATE/DELETE grants on audit & financial ledgers
GRANT SELECT, INSERT ON admin_security.audit_log TO role_admin, role_super_admin;
GRANT SELECT ON billing.wallet_ledger_entry, billing.profile_download_history, profile.profile_view_history TO role_account_admin, role_employer, role_admin, role_super_admin;

-- 2. Apply updated_at triggers dynamically across all tables that carry updated_at
DO $$
DECLARE
    rec record;
BEGIN
    FOR rec IN
        SELECT table_schema, table_name
        FROM information_schema.columns
        WHERE column_name = 'updated_at'
          AND table_schema NOT IN ('pg_catalog', 'information_schema', 'analytics', 'tier3_optional')
          AND table_name NOT LIKE '%\_p\_%' ESCAPE '\'
        GROUP BY table_schema, table_name
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS trg_%s_updated_at ON %I.%I', rec.table_name, rec.table_schema, rec.table_name);
        EXECUTE format(
            'CREATE TRIGGER trg_%s_updated_at BEFORE UPDATE ON %I.%I FOR EACH ROW EXECUTE FUNCTION master_data.fn_set_updated_at()',
            rec.table_name, rec.table_schema, rec.table_name
        );
    END LOOP;
END;
$$;

-- 3. Enforce Append-Only via Triggers (Rule 4 & Rule 10)
DO $$
DECLARE
    t text;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'admin_security.audit_log',
        'admin_security.system_error_log',
        'billing.wallet_ledger_entry',
        'billing.profile_download_history',
        'profile.profile_view_history',
        'profile.candidate_activity_log',
        'recruitment.application_status_history',
        'licensing.login_attempt',
        'licensing.revocation_event'
    ]
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS trg_no_mutate ON %s', t);
        EXECUTE format('CREATE TRIGGER trg_no_mutate BEFORE UPDATE OR DELETE ON %s FOR EACH ROW EXECUTE FUNCTION admin_security.fn_prevent_mutation()', t);
    END LOOP;
END;
$$;

-- 4. Business Rule Triggers (Section 3)
-- Rule: Consultants may ONLY create/work on sourcing_request for jobs open to consultants.
CREATE OR REPLACE FUNCTION stored_procedures.fn_check_consultant_open_job()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_open boolean;
BEGIN
    SELECT is_open_to_consultants INTO v_open
    FROM recruitment.job_requirement
    WHERE id = NEW.job_requirement_id AND deleted_at IS NULL;

    IF v_open IS DISTINCT FROM true THEN
        RAISE EXCEPTION 'Job requirement % is not open to consultants.', NEW.job_requirement_id
            USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_sourcing_req_open_check ON sourcing.sourcing_request;
CREATE TRIGGER trg_sourcing_req_open_check
    BEFORE INSERT OR UPDATE ON sourcing.sourcing_request
    FOR EACH ROW EXECUTE FUNCTION stored_procedures.fn_check_consultant_open_job();

-- Rule: Recruiters CANNOT register candidates on a candidate's behalf.
CREATE OR REPLACE FUNCTION stored_procedures.fn_block_recruiter_candidate_insert()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF current_setting('app.current_role', true) = 'recruiter' THEN
        INSERT INTO admin_security.audit_log (actor_user_id, actor_role_code, action_code, target_schema, target_table, outcome_code, detail_payload)
        VALUES (
            NULLIF(current_setting('app.current_user_id', true), '')::bigint,
            'recruiter', 'candidate_create_denied', 'profile', 'candidate_profile', 'denied',
            jsonb_build_object('attempted_email', NEW.email)
        );
        RAISE EXCEPTION 'Recruiters are prohibited from registering candidates on a candidate behalf.'
            USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_block_recruiter_candidate_insert ON profile.candidate_profile;
CREATE TRIGGER trg_block_recruiter_candidate_insert
    BEFORE INSERT ON profile.candidate_profile
    FOR EACH ROW EXECUTE FUNCTION stored_procedures.fn_block_recruiter_candidate_insert();

-- 5. RLS Helper Functions (SECURITY DEFINER + search_path='' per Postgres best practices)
CREATE OR REPLACE FUNCTION stored_procedures.fn_current_user_id()
RETURNS bigint
LANGUAGE sql
STABLE
AS $$
    SELECT NULLIF(current_setting('app.current_user_id', true), '')::bigint;
$$;

CREATE OR REPLACE FUNCTION stored_procedures.fn_current_role_code()
RETURNS text
LANGUAGE sql
STABLE
AS $$
    SELECT COALESCE(NULLIF(current_setting('app.current_role', true), ''), 'guest');
$$;

CREATE OR REPLACE FUNCTION stored_procedures.fn_is_recruiter_mapped_to_org(p_org_id bigint)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM organisation.recruiter_organisation_map rom
        WHERE rom.recruiter_user_id = (SELECT stored_procedures.fn_current_user_id())
          AND rom.organisation_id = p_org_id
          AND rom.is_active = true
          AND CURRENT_DATE >= rom.effective_from
          AND (rom.effective_to IS NULL OR CURRENT_DATE <= rom.effective_to)
    );
$$;

CREATE OR REPLACE FUNCTION stored_procedures.fn_is_blocked_by_candidate(p_candidate_user_id bigint)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM admin_security.block_list bl
        WHERE bl.blocker_user_id = p_candidate_user_id
          AND bl.is_active = true
          AND (
              bl.blocked_user_id = (SELECT stored_procedures.fn_current_user_id())
              OR bl.blocked_organisation_id IN (
                  SELECT rom.organisation_id
                  FROM organisation.recruiter_organisation_map rom
                  WHERE rom.recruiter_user_id = (SELECT stored_procedures.fn_current_user_id())
                    AND rom.is_active = true
              )
          )
    );
$$;

-- 6. Row-Level Security Policies (Section 3 Enforcement)
-- A) job_requirement: recruiters only see assigned companies; consultants only open jobs
ALTER TABLE recruitment.job_requirement ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_job_req_admin ON recruitment.job_requirement;
CREATE POLICY pol_job_req_admin ON recruitment.job_requirement
    FOR ALL TO role_super_admin, role_admin
    USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS pol_job_req_recruiter ON recruitment.job_requirement;
CREATE POLICY pol_job_req_recruiter ON recruitment.job_requirement
    FOR ALL TO role_recruiter
    USING ((SELECT stored_procedures.fn_is_recruiter_mapped_to_org(organisation_id)))
    WITH CHECK ((SELECT stored_procedures.fn_is_recruiter_mapped_to_org(organisation_id)));

DROP POLICY IF EXISTS pol_job_req_consultant ON recruitment.job_requirement;
CREATE POLICY pol_job_req_consultant ON recruitment.job_requirement
    FOR SELECT TO role_consultant
    USING (is_open_to_consultants = true AND deleted_at IS NULL);

DROP POLICY IF EXISTS pol_job_req_public_read ON recruitment.job_requirement;
CREATE POLICY pol_job_req_public_read ON recruitment.job_requirement
    FOR SELECT TO role_candidate, role_guest, role_placement_officer, role_employer
    USING (deleted_at IS NULL);

-- B) candidate_profile: blocked employers/recruiters/consultants CANNOT see candidate!
ALTER TABLE profile.candidate_profile ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS pol_cand_admin ON profile.candidate_profile;
CREATE POLICY pol_cand_admin ON profile.candidate_profile
    FOR ALL TO role_super_admin, role_admin
    USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS pol_cand_self ON profile.candidate_profile;
CREATE POLICY pol_cand_self ON profile.candidate_profile
    FOR ALL TO role_candidate
    USING (app_user_id = (SELECT stored_procedures.fn_current_user_id()))
    WITH CHECK (app_user_id = (SELECT stored_procedures.fn_current_user_id()));

DROP POLICY IF EXISTS pol_cand_visibility_unblocked ON profile.candidate_profile;
CREATE POLICY pol_cand_visibility_unblocked ON profile.candidate_profile
    FOR SELECT TO role_employer, role_recruiter, role_consultant, role_placement_officer
    USING (
        deleted_at IS NULL
        AND NOT (SELECT stored_procedures.fn_is_blocked_by_candidate(app_user_id))
    );
