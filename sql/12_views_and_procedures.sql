-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 12_views_and_procedures.sql
-- Purpose: Operational reporting views (vw_*), materialized views (mv_*),
--          and concurrency-safe transactional stored procedures.
-- ============================================================================

-- 1. Operational & Executive Views (Rule 8: vw_ prefix)
CREATE OR REPLACE VIEW reporting_views.vw_recruitment_pipeline AS
SELECT
    rs.id AS stage_id,
    rs.stage_code,
    rs.stage_order,
    count(ja.id) AS total_applications
FROM master_data.recruitment_stage rs
LEFT JOIN recruitment.job_application ja
    ON ja.current_stage_id = rs.id AND ja.deleted_at IS NULL
GROUP BY rs.id, rs.stage_code, rs.stage_order
ORDER BY rs.stage_order;

CREATE OR REPLACE VIEW reporting_views.vw_candidate_profile_summary AS
SELECT
    cp.id AS candidate_profile_id,
    cp.first_name,
    cp.last_name,
    cp.email,
    c.city_name,
    cp.total_experience_years,
    cp.profile_completion_pct,
    cp.is_duplicate_flag,
    count(DISTINCT cs.skill_id) AS skill_count,
    count(DISTINCT rv.id) FILTER (WHERE rv.deleted_at IS NULL) AS resume_count
FROM profile.candidate_profile cp
LEFT JOIN master_data.city c ON c.id = cp.city_id
LEFT JOIN profile.candidate_skill cs ON cs.candidate_profile_id = cp.id
LEFT JOIN profile.resume_version rv ON rv.candidate_profile_id = cp.id
WHERE cp.deleted_at IS NULL
GROUP BY cp.id, cp.first_name, cp.last_name, cp.email, c.city_name,
         cp.total_experience_years, cp.profile_completion_pct, cp.is_duplicate_flag;

CREATE OR REPLACE VIEW reporting_views.vw_gig_earnings_reconciliation AS
SELECT
    ga.id AS gig_assignment_id,
    ga.external_handoff_ref,
    gr.gig_title,
    o.organisation_name,
    gw.display_name AS gig_worker_name,
    ga.assignment_start,
    ga.assignment_end,
    gee.estimated_amount,
    gee.total_reconciled_amount,
    gee.projected_amount,
    cur.currency_code,
    gee.external_snapshot_at
FROM gig_marketplace.gig_assignment ga
JOIN gig_marketplace.gig_request gr ON gr.id = ga.gig_request_id
JOIN organisation.organisation o ON o.id = gr.organisation_id
JOIN gig_marketplace.gig_worker_profile gw ON gw.id = ga.gig_worker_profile_id
LEFT JOIN LATERAL (
    SELECT e.*
    FROM gig_marketplace.gig_external_earning e
    WHERE e.gig_assignment_id = ga.id
    ORDER BY e.external_snapshot_at DESC
    LIMIT 1
) gee ON true
LEFT JOIN master_data.currency cur ON cur.id = gee.currency_id;

CREATE OR REPLACE VIEW reporting_views.vw_wallet_balance_check AS
SELECT
    w.id AS wallet_id,
    w.account_id,
    cur.currency_code,
    w.cached_balance,
    COALESCE(sum(le.amount_signed), 0.00) AS ledger_sum,
    (w.cached_balance - COALESCE(sum(le.amount_signed), 0.00)) AS variance_amount
FROM billing.wallet w
JOIN master_data.currency cur ON cur.id = w.currency_id
LEFT JOIN billing.wallet_ledger_entry le ON le.wallet_id = w.id
GROUP BY w.id, w.account_id, cur.currency_code, w.cached_balance;

CREATE OR REPLACE VIEW reporting_views.vw_active_session_audit AS
SELECT
    u.id AS app_user_id,
    u.email,
    l.id AS licence_id,
    l.max_devices_per_user,
    count(s.id) FILTER (
        WHERE ev.enum_code = 'active' AND s.ended_at IS NULL AND s.expires_at > CURRENT_TIMESTAMP
    ) AS active_session_count
FROM admin_security.app_user u
JOIN licensing.seat_allocation sa ON sa.app_user_id = u.id AND sa.is_active = true
JOIN licensing.licence l ON l.id = sa.licence_id AND l.deleted_at IS NULL
LEFT JOIN licensing.user_session s ON s.app_user_id = u.id AND s.licence_id = l.id
LEFT JOIN master_data.enum_value ev ON ev.id = s.session_status_id
GROUP BY u.id, u.email, l.id, l.max_devices_per_user;

-- Materialized Views for Fast Dashboard Reads (Rule 8: mv_ prefix)
CREATE MATERIALIZED VIEW analytics.mv_recruitment_pipeline AS
SELECT
    jc.job_category_code,
    rs.stage_code,
    rs.stage_order,
    count(ja.id) AS total_applications
FROM recruitment.job_application ja
JOIN recruitment.job_requirement jr ON jr.id = ja.job_requirement_id
JOIN master_data.job_category jc ON jc.id = jr.job_category_id
JOIN master_data.recruitment_stage rs ON rs.id = ja.current_stage_id
WHERE ja.deleted_at IS NULL
GROUP BY jc.job_category_code, rs.stage_code, rs.stage_order
WITH NO DATA;

CREATE UNIQUE INDEX uq_mv_recruitment_pipeline
    ON analytics.mv_recruitment_pipeline (job_category_code, stage_code);

-- 2. Helper: Lookup enum_value.id safely
CREATE OR REPLACE FUNCTION stored_procedures.fn_enum_id(p_type_code text, p_enum_code text)
RETURNS bigint
LANGUAGE sql
STABLE
AS $$
    SELECT ev.id
    FROM master_data.enum_value ev
    JOIN master_data.enum_type et ON et.id = ev.enum_type_id
    WHERE et.enum_type_code = p_type_code
      AND ev.enum_code = p_enum_code
    LIMIT 1;
$$;

-- 3. Rule 9: Concurrency-Safe Device Limit Enforcement at Login
-- Locks the user row FOR UPDATE so concurrent logins serialize cleanly.
CREATE OR REPLACE FUNCTION stored_procedures.sp_login_create_session(
    p_app_user_id       bigint,
    p_licence_id        bigint,
    p_device_identifier varchar,
    p_device_name       varchar,
    p_platform_name     varchar,
    p_session_hash      varchar,
    p_ttl_hours         integer DEFAULT 24,
    p_ip_hash           varchar DEFAULT NULL
)
RETURNS TABLE(allowed boolean, session_id bigint, outcome_code text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_max_devices   integer;
    v_active_count  integer;
    v_device_id     bigint;
    v_active_enum   bigint;
    v_email         varchar(254);
    v_new_sess_id   bigint;
BEGIN
    SELECT u.email INTO v_email
    FROM admin_security.app_user u
    WHERE u.id = p_app_user_id AND u.deleted_at IS NULL
    FOR UPDATE; -- Serializes concurrent logins for this user

    IF v_email IS NULL THEN
        RETURN QUERY SELECT false, NULL::bigint, 'invalid_credentials'::text;
        RETURN;
    END IF;

    SELECT l.max_devices_per_user INTO v_max_devices
    FROM licensing.licence l
    WHERE l.id = p_licence_id AND l.deleted_at IS NULL;

    IF v_max_devices IS NULL THEN
        RETURN QUERY SELECT false, NULL::bigint, 'licence_expired'::text;
        RETURN;
    END IF;

    v_active_enum := stored_procedures.fn_enum_id('session_status', 'active');

    -- Count active, non-expired, non-ended sessions (expired/revoked do NOT count per Rule 9)
    SELECT count(*) INTO v_active_count
    FROM licensing.user_session s
    WHERE s.app_user_id = p_app_user_id
      AND s.licence_id = p_licence_id
      AND s.session_status_id = v_active_enum
      AND s.ended_at IS NULL
      AND s.expires_at > CURRENT_TIMESTAMP;

    IF v_active_count >= v_max_devices THEN
        INSERT INTO licensing.login_attempt (app_user_id, attempted_email, device_identifier, outcome_code, failure_reason, ip_address_hash)
        VALUES (p_app_user_id, v_email, p_device_identifier, 'device_limit_exceeded',
                format('Active sessions (%s) >= limit (%s)', v_active_count, v_max_devices), p_ip_hash);

        INSERT INTO admin_security.audit_log (actor_user_id, action_code, target_schema, target_table, target_record_id, outcome_code, ip_address_hash, detail_payload)
        VALUES (p_app_user_id, 'login_device_limit_exceeded', 'licensing', 'user_session', p_licence_id, 'denied', p_ip_hash,
                jsonb_build_object('active_sessions', v_active_count, 'max_devices', v_max_devices, 'device_id', p_device_identifier));

        RETURN QUERY SELECT false, NULL::bigint, 'device_limit_exceeded'::text;
        RETURN;
    END IF;

    INSERT INTO licensing.registered_device (app_user_id, device_identifier, device_name, platform_name, last_seen_at)
    VALUES (p_app_user_id, p_device_identifier, p_device_name, p_platform_name, CURRENT_TIMESTAMP)
    ON CONFLICT (app_user_id, device_identifier)
    DO UPDATE SET last_seen_at = CURRENT_TIMESTAMP, is_revoked = false, revoked_at = NULL
    RETURNING id INTO v_device_id;

    INSERT INTO licensing.user_session (
        app_user_id, licence_id, registered_device_id, session_token_hash,
        session_status_id, expires_at, ip_address_hash
    )
    VALUES (
        p_app_user_id, p_licence_id, v_device_id, p_session_hash,
        v_active_enum, CURRENT_TIMESTAMP + make_interval(hours => p_ttl_hours), p_ip_hash
    )
    RETURNING id INTO v_new_sess_id;

    INSERT INTO licensing.login_attempt (app_user_id, attempted_email, device_identifier, outcome_code, ip_address_hash)
    VALUES (p_app_user_id, v_email, p_device_identifier, 'success', p_ip_hash);

    RETURN QUERY SELECT true, v_new_sess_id, 'success'::text;
END;
$$;

-- 4. Revoke Session with Mandatory Audit & Revocation Record (Rule 9)
CREATE OR REPLACE FUNCTION stored_procedures.sp_revoke_session(
    p_session_id        bigint,
    p_revoked_by_user   bigint,
    p_reason_text       varchar
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_revoked_enum bigint;
BEGIN
    v_revoked_enum := stored_procedures.fn_enum_id('session_status', 'revoked');

    UPDATE licensing.user_session
    SET session_status_id = v_revoked_enum,
        ended_at = CURRENT_TIMESTAMP
    WHERE id = p_session_id AND ended_at IS NULL;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Active session % not found', p_session_id;
    END IF;

    INSERT INTO licensing.revocation_event (target_type_code, target_record_id, revoked_by_user_id, reason_text)
    VALUES ('session', p_session_id, p_revoked_by_user, p_reason_text);

    INSERT INTO admin_security.audit_log (actor_user_id, action_code, target_schema, target_table, target_record_id, outcome_code, detail_payload)
    VALUES (p_revoked_by_user, 'session_revoked', 'licensing', 'user_session', p_session_id, 'success',
            jsonb_build_object('reason', p_reason_text));
END;
$$;

-- 5. Atomic Wallet Debit for Resume/Profile Download (Rule 10)
CREATE OR REPLACE FUNCTION stored_procedures.sp_debit_wallet_for_download(
    p_wallet_id             bigint,
    p_candidate_profile_id  bigint,
    p_actor_user_id         bigint,
    p_organisation_id       bigint,
    p_credit_cost           numeric(10,2),
    p_idempotency_key       varchar
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_cur_balance   numeric(14,2);
    v_currency_id   bigint;
    v_new_balance   numeric(14,2);
    v_debit_enum    bigint;
    v_ledger_id     bigint;
    v_dl_id         bigint;
BEGIN
    IF p_credit_cost <= 0 THEN
        RAISE EXCEPTION 'Credit cost must be positive';
    END IF;

    -- Idempotency check
    SELECT id INTO v_ledger_id FROM billing.wallet_ledger_entry WHERE idempotency_key = p_idempotency_key;
    IF v_ledger_id IS NOT NULL THEN
        SELECT id INTO v_dl_id FROM billing.profile_download_history WHERE wallet_ledger_entry_id = v_ledger_id;
        RETURN v_dl_id;
    END IF;

    SELECT cached_balance, currency_id INTO v_cur_balance, v_currency_id
    FROM billing.wallet
    WHERE id = p_wallet_id AND is_active = true
    FOR UPDATE;

    IF v_cur_balance IS NULL THEN
        RAISE EXCEPTION 'Wallet % not found or inactive', p_wallet_id;
    END IF;

    IF v_cur_balance < p_credit_cost THEN
        RAISE EXCEPTION 'Insufficient credits: balance %, required %', v_cur_balance, p_credit_cost;
    END IF;

    v_new_balance := v_cur_balance - p_credit_cost;
    v_debit_enum := stored_procedures.fn_enum_id('wallet_entry_type', 'profile_download_debit');

    INSERT INTO billing.wallet_ledger_entry (
        wallet_id, entry_type_id, amount_signed, balance_after, currency_id,
        reference_entity, reference_id, idempotency_key, description, actor_user_id
    )
    VALUES (
        p_wallet_id, v_debit_enum, -p_credit_cost, v_new_balance, v_currency_id,
        'candidate_profile', p_candidate_profile_id, p_idempotency_key,
        format('Profile download debit for candidate %s', p_candidate_profile_id), p_actor_user_id
    )
    RETURNING id INTO v_ledger_id;

    UPDATE billing.wallet
    SET cached_balance = v_new_balance
    WHERE id = p_wallet_id;

    INSERT INTO billing.profile_download_history (
        candidate_profile_id, actor_user_id, organisation_id,
        wallet_ledger_entry_id, credits_deducted, currency_id
    )
    VALUES (
        p_candidate_profile_id, p_actor_user_id, p_organisation_id,
        v_ledger_id, p_credit_cost, v_currency_id
    )
    RETURNING id INTO v_dl_id;

    RETURN v_dl_id;
END;
$$;

-- 6. Scheduled Retention Purge Skeleton (Rule 4)
CREATE OR REPLACE FUNCTION stored_procedures.sp_refresh_analytics_marts()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_recruitment_pipeline;
END;
$$;
