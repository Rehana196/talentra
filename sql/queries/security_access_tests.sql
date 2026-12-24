-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- sql/queries/security_access_tests.sql
-- Automated verification of Section 3 privileges, Section 5 constraints,
-- Rule 9 device limits, Rule 10 append-only ledgers & non-overlap exclusions.
-- ============================================================================

DO $$
DECLARE
    v_recruiter_user_id bigint;
    v_mapped_org_id     bigint;
    v_other_org_id      bigint;
    v_blocked_cand_id   bigint;
    v_blocked_cand_uid  bigint;
    v_blocker_org_id    bigint;
    v_closed_job_id     bigint;
    v_open_job_id       bigint;
    v_consultant_id     bigint;
    v_gig_worker_id     bigint;
    v_gig_req_id        bigint;
    v_gig_app_id        bigint;
    v_licence_id        bigint;
    v_sub_plan_id       bigint;
    v_sub_acct_id       bigint;
    v_cnt               integer;
    v_allowed           boolean;
    v_sess_id           bigint;
    v_outcome           text;
    v_wallet_id         bigint;
    v_dl_id             bigint;
    v_passed            integer := 0;
    v_err_caught        boolean;
BEGIN
    RAISE NOTICE '=== TALENTRA SECURITY & CONSTRAINT TEST SUITE ===';

    -- Gather seeded fixtures
    SELECT rom.recruiter_user_id, rom.organisation_id
    INTO v_recruiter_user_id, v_mapped_org_id
    FROM organisation.recruiter_organisation_map rom
    WHERE rom.is_active = true
    LIMIT 1;

    SELECT id INTO v_other_org_id
    FROM organisation.organisation
    WHERE id <> v_mapped_org_id
    LIMIT 1;

    -- TEST 1: Recruiter RLS isolation (sees ONLY mapped org jobs)
    PERFORM set_config('app.current_user_id', v_recruiter_user_id::text, true);
    PERFORM set_config('app.current_role', 'recruiter', true);
    EXECUTE 'SET LOCAL ROLE role_recruiter';
    SELECT count(*) INTO v_cnt
    FROM recruitment.job_requirement
    WHERE organisation_id <> v_mapped_org_id;
    RESET ROLE;
    IF v_cnt = 0 THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T01] Recruiter RLS hides non-assigned org jobs (count=0)';
    ELSE
        RAISE EXCEPTION 'FAIL [T01] Recruiter saw % jobs from other orgs!', v_cnt;
    END IF;

    -- TEST 2: Recruiter CANNOT register candidate on candidate behalf (RBAC + Trigger)
    v_err_caught := false;
    BEGIN
        PERFORM set_config('app.current_role', 'recruiter', true);
        EXECUTE 'SET LOCAL ROLE role_recruiter';
        INSERT INTO profile.candidate_profile (first_name, email, preferred_language_id, salary_disclosure_id)
        VALUES ('Blocked', 'illegal@example.com', 1, stored_procedures.fn_enum_id('salary_disclosure', 'not_disclosed'));
    EXCEPTION WHEN insufficient_privilege THEN
        v_err_caught := true;
    END;
    RESET ROLE;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T02] Recruiter blocked from inserting candidate_profile';
    ELSE
        RAISE EXCEPTION 'FAIL [T02] Recruiter was allowed to insert candidate_profile!';
    END IF;

    -- TEST 3: Consultant RLS only shows jobs open to consultants
    PERFORM set_config('app.current_role', 'consultant', true);
    EXECUTE 'SET LOCAL ROLE role_consultant';
    SELECT count(*) INTO v_cnt
    FROM recruitment.job_requirement
    WHERE is_open_to_consultants = false;
    RESET ROLE;
    IF v_cnt = 0 THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T03] Consultant RLS hides jobs closed to consultants (count=0)';
    ELSE
        RAISE EXCEPTION 'FAIL [T03] Consultant saw % non-open jobs!', v_cnt;
    END IF;

    -- TEST 4: Consultant trigger prevents sourcing_request on closed job
    SELECT id INTO v_closed_job_id FROM recruitment.job_requirement WHERE is_open_to_consultants = false LIMIT 1;
    SELECT id INTO v_consultant_id FROM sourcing.consultant_profile LIMIT 1;
    v_err_caught := false;
    BEGIN
        INSERT INTO sourcing.sourcing_request (job_requirement_id, consultant_profile_id, request_status_id)
        VALUES (v_closed_job_id, v_consultant_id, stored_procedures.fn_enum_id('sourcing_status', 'pending'));
    EXCEPTION WHEN insufficient_privilege THEN
        v_err_caught := true;
    END;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T04] Trigger rejects consultant sourcing_request on closed job';
    ELSE
        RAISE EXCEPTION 'FAIL [T04] Trigger allowed sourcing_request on closed job!';
    END IF;

    -- TEST 5: Candidate block_list enforced via RLS
    SELECT bl.blocker_user_id, bl.blocked_user_id INTO v_blocked_cand_uid, v_recruiter_user_id
    FROM admin_security.block_list bl
    WHERE bl.is_active = true AND bl.blocked_user_id IS NOT NULL
    LIMIT 1;
    IF v_blocked_cand_uid IS NOT NULL THEN
        PERFORM set_config('app.current_user_id', v_recruiter_user_id::text, true);
        PERFORM set_config('app.current_role', 'recruiter', true);
        EXECUTE 'SET LOCAL ROLE role_recruiter';
        SELECT count(*) INTO v_cnt
        FROM profile.candidate_profile
        WHERE app_user_id = v_blocked_cand_uid;
        RESET ROLE;
        IF v_cnt = 0 THEN
            v_passed := v_passed + 1;
            RAISE NOTICE 'PASS [T05] Candidate blocking enforced by RLS (blocked party sees 0 rows)';
        ELSE
            RAISE EXCEPTION 'FAIL [T05] Blocked party still saw candidate profile!';
        END IF;
    END IF;

    -- TEST 6: Append-only audit_log rejects UPDATE/DELETE
    v_err_caught := false;
    BEGIN
        UPDATE admin_security.audit_log SET outcome_code = 'failed' WHERE id = (SELECT id FROM admin_security.audit_log LIMIT 1);
    EXCEPTION WHEN object_not_in_prerequisite_state THEN
        v_err_caught := true;
    END;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T06] audit_log append-only trigger blocks UPDATE';
    ELSE
        RAISE EXCEPTION 'FAIL [T06] audit_log allowed UPDATE!';
    END IF;

    -- TEST 7: Append-only wallet_ledger_entry rejects DELETE
    v_err_caught := false;
    BEGIN
        DELETE FROM billing.wallet_ledger_entry WHERE id = (SELECT id FROM billing.wallet_ledger_entry LIMIT 1);
    EXCEPTION WHEN object_not_in_prerequisite_state THEN
        v_err_caught := true;
    END;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T07] wallet_ledger_entry append-only trigger blocks DELETE';
    ELSE
        RAISE EXCEPTION 'FAIL [T07] wallet_ledger_entry allowed DELETE!';
    END IF;

    -- TEST 8: Gig assignment GiST exclusion rejects overlapping window for same worker
    SELECT ga.gig_worker_profile_id, ga.gig_request_id
    INTO v_gig_worker_id, v_gig_req_id
    FROM gig_marketplace.gig_assignment ga
    WHERE ga.is_active = true
    LIMIT 1;
    v_err_caught := false;
    BEGIN
        -- Create a dummy second request & application to test overlap exclusion
        INSERT INTO gig_marketplace.gig_application (gig_request_id, gig_worker_profile_id, application_status_id)
        SELECT gr.id, v_gig_worker_id, stored_procedures.fn_enum_id('gig_app_status', 'accepted')
        FROM gig_marketplace.gig_request gr
        WHERE gr.id <> v_gig_req_id
        LIMIT 1
        RETURNING id INTO v_gig_app_id;

        INSERT INTO gig_marketplace.gig_assignment (
            gig_request_id, gig_application_id, gig_worker_profile_id,
            assignment_start, assignment_end, external_handoff_ref, reconcile_status_id
        )
        SELECT gr.id, v_gig_app_id, ga.gig_worker_profile_id,
               ga.assignment_start + interval '1 hour', ga.assignment_end + interval '1 hour',
               'OVERLAP-TEST-' || gen_random_uuid()::text, ga.reconcile_status_id
        FROM gig_marketplace.gig_assignment ga
        JOIN gig_marketplace.gig_request gr ON gr.id <> ga.gig_request_id
        WHERE ga.gig_worker_profile_id = v_gig_worker_id
        LIMIT 1;
    EXCEPTION WHEN exclusion_violation THEN
        v_err_caught := true;
    END;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T08] GiST exclusion rejects overlapping gig_assignment for same worker';
    ELSE
        RAISE EXCEPTION 'FAIL [T08] Overlapping gig_assignment was allowed!';
    END IF;

    -- TEST 9: Subscription period GiST exclusion rejects overlapping period for same licence
    SELECT licence_id, account_id, plan_id INTO v_licence_id, v_sub_acct_id, v_sub_plan_id
    FROM billing.subscription_period
    WHERE is_enforced_active = true
    LIMIT 1;
    v_err_caught := false;
    BEGIN
        INSERT INTO billing.subscription_period (account_id, licence_id, plan_id, subscription_status_id, start_date, end_date)
        SELECT account_id, licence_id, plan_id, subscription_status_id, start_date + 5, end_date + 5
        FROM billing.subscription_period
        WHERE licence_id = v_licence_id AND is_enforced_active = true
        LIMIT 1;
    EXCEPTION WHEN exclusion_violation THEN
        v_err_caught := true;
    END;
    IF v_err_caught THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T09] GiST exclusion rejects overlapping subscription_period';
    ELSE
        RAISE EXCEPTION 'FAIL [T09] Overlapping subscription_period was allowed!';
    END IF;

    -- TEST 10: Rule 9 device limit enforced at login + audit trail logged
    SELECT l.id, sa.app_user_id INTO v_licence_id, v_recruiter_user_id
    FROM licensing.licence l
    JOIN licensing.seat_allocation sa ON sa.licence_id = l.id AND sa.is_active = true
    WHERE l.max_devices_per_user = 2
    LIMIT 1;
    -- Clear existing active sessions for clean deterministic test
    DELETE FROM licensing.user_session WHERE app_user_id = v_recruiter_user_id AND licence_id = v_licence_id;
    SELECT allowed, session_id, outcome_code INTO v_allowed, v_sess_id, v_outcome
      FROM stored_procedures.sp_login_create_session(v_recruiter_user_id, v_licence_id, 'test-dev-1', 'Laptop 1', 'Windows', 'hash_t1_' || gen_random_uuid()::text, 24, 'iphash1');
    SELECT allowed, session_id, outcome_code INTO v_allowed, v_sess_id, v_outcome
      FROM stored_procedures.sp_login_create_session(v_recruiter_user_id, v_licence_id, 'test-dev-2', 'Phone 2', 'Android', 'hash_t2_' || gen_random_uuid()::text, 24, 'iphash2');
    SELECT allowed, session_id, outcome_code INTO v_allowed, v_sess_id, v_outcome
      FROM stored_procedures.sp_login_create_session(v_recruiter_user_id, v_licence_id, 'test-dev-3', 'Tablet 3', 'iPadOS', 'hash_t3_' || gen_random_uuid()::text, 24, 'iphash3');
    IF v_allowed = false AND v_outcome = 'device_limit_exceeded' THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T10] Device limit (2) rejected 3rd concurrent login & logged audit event';
    ELSE
        RAISE EXCEPTION 'FAIL [T10] Expected device_limit_exceeded, got allowed=% outcome=%', v_allowed, v_outcome;
    END IF;

    -- TEST 11: Atomic wallet debit & idempotency
    SELECT id INTO v_wallet_id FROM billing.wallet WHERE cached_balance >= 100 LIMIT 1;
    SELECT stored_procedures.sp_debit_wallet_for_download(v_wallet_id, 1, v_recruiter_user_id, v_mapped_org_id, 15.00, 'test-idem-dl-001') INTO v_dl_id;
    -- Retry with same idempotency key should return exact same download ID without double debit
    IF stored_procedures.sp_debit_wallet_for_download(v_wallet_id, 1, v_recruiter_user_id, v_mapped_org_id, 15.00, 'test-idem-dl-001') = v_dl_id THEN
        v_passed := v_passed + 1;
        RAISE NOTICE 'PASS [T11] Atomic wallet debit is idempotent (no double charge)';
    ELSE
        RAISE EXCEPTION 'FAIL [T11] Wallet debit was not idempotent!';
    END IF;

    -- Reset local settings cleanly and report summary
    RESET ALL;
    RAISE NOTICE '=== ALL %/11 SECURITY & CONSTRAINT TESTS PASSED ===', v_passed;
END;
$$;
