-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- sql/15_enrich_analytics_seed.sql
-- Purpose: Populate rich, realistic transactional history across Finance,
--          Subscriptions, HR/Interviews/Offers, Gig Marketplace, and Security
--          so ALL 8 Executive Analytics Categories reflect live PG19 rows.
-- Safe to run once on seeded talentra_db (idempotent guards included).
-- ============================================================================

SELECT setseed(0.77);

-- 1. Assign realistic RBAC roles to users 1..200 (idempotent)
INSERT INTO admin_security.user_role (app_user_id, role_id, is_active)
SELECT
  u.id,
  (SELECT id FROM admin_security.role WHERE role_code = CASE
    WHEN u.id = 1 THEN 'super_admin'
    WHEN u.id BETWEEN 2 AND 4 THEN 'admin'
    WHEN u.id BETWEEN 5 AND 10 THEN 'account_admin'
    WHEN u.id BETWEEN 11 AND 40 THEN 'recruiter'
    WHEN u.id BETWEEN 41 AND 65 THEN 'employer'
    WHEN u.id BETWEEN 66 AND 85 THEN 'consultant'
    WHEN u.id BETWEEN 86 AND 95 THEN 'placement_officer'
    ELSE 'candidate'
  END),
  true
FROM admin_security.app_user u
ON CONFLICT DO NOTHING;

-- Backfill departments & update timestamps on job_requirement for HR analytics
UPDATE recruitment.job_requirement
SET department = (ARRAY['Engineering','Data & AI','Operations','Sales & Growth','Finance','Human Resources','Product','Customer Success'])[(id % 8) + 1]
WHERE department IS NULL;

-- 2. Financial Analytics: payment_order, invoice, payment_refund (2026 monthly series)
INSERT INTO billing.payment_order (
  account_id, subscription_period_id, order_number, gateway_name,
  gateway_reference_id, idempotency_key, order_purpose_id,
  gross_amount, tax_amount, net_amount, currency_id, payment_status_id, paid_at, created_at
)
SELECT
  ((g - 1) % 20) + 1,
  CASE WHEN g % 3 = 0 THEN ((g - 1) % 20) + 1 ELSE NULL END,
  'ORD-2026-' || lpad(g::text, 5, '0'),
  (ARRAY['razorpay','stripe','payu'])[(g % 3) + 1],
  'GW-TOK-' || lpad(g::text, 8, '0'),
  'PAY-IDEM-ENRICH-' || g,
  stored_procedures.fn_enum_id('order_purpose', CASE WHEN g % 3 = 0 THEN 'subscription' ELSE 'wallet_recharge' END),
  amt,
  round((amt * 0.18)::numeric, 2),
  round((amt * 1.18)::numeric, 2),
  1,
  stored_procedures.fn_enum_id('payment_status',
    CASE
      WHEN g % 19 = 0 THEN 'refunded'
      WHEN g % 11 = 0 THEN 'failed'
      WHEN g % 13 = 0 THEN 'pending'
      ELSE 'paid'
    END
  ),
  CASE WHEN g % 11 = 0 OR g % 13 = 0 THEN NULL
       ELSE '2026-01-01 10:00:00+00'::timestamptz + make_interval(days => ((g * 3) % 340)) END,
  '2026-01-01 09:00:00+00'::timestamptz + make_interval(days => ((g * 3) % 340))
FROM generate_series(1, 240) g
CROSS JOIN LATERAL (
  SELECT (CASE WHEN g % 3 = 0 THEN (ARRAY[4999,19999,99999])[((g/3)%3)+1] ELSE (2500 + (g % 15) * 1500) END)::numeric(14,2) AS amt
) a
ON CONFLICT (idempotency_key) DO NOTHING;

INSERT INTO billing.invoice (
  payment_order_id, account_id, invoice_number, invoice_date, due_date,
  subtotal_amount, tax_amount, total_amount, currency_id, invoice_status_id
)
SELECT
  po.id, po.account_id, 'INV-2026-' || lpad(po.id::text, 5, '0'),
  po.created_at::date, (po.created_at::date + 15),
  po.gross_amount, po.tax_amount, po.net_amount, po.currency_id,
  stored_procedures.fn_enum_id('invoice_status', CASE WHEN po.paid_at IS NOT NULL THEN 'paid' ELSE 'issued' END)
FROM billing.payment_order po
WHERE NOT EXISTS (SELECT 1 FROM billing.invoice i WHERE i.payment_order_id = po.id)
ON CONFLICT (invoice_number) DO NOTHING;

INSERT INTO billing.payment_refund (
  payment_order_id, refund_reference, idempotency_key, refund_amount,
  currency_id, refund_status_id, reason_text, refunded_at
)
SELECT
  po.id, 'REF-2026-' || lpad(po.id::text, 5, '0'), 'REF-IDEM-' || po.id,
  po.net_amount, po.currency_id,
  stored_procedures.fn_enum_id('refund_status', 'processed'),
  'Customer requested billing adjustment',
  po.created_at + interval '4 days'
FROM billing.payment_order po
JOIN master_data.enum_value ev ON ev.id = po.payment_status_id
WHERE ev.enum_code = 'refunded'
ON CONFLICT (idempotency_key) DO NOTHING;

-- Wallet spend entries (debits for downloads & outreach) matching realistic usage
DO $$
DECLARE
  v_debit_dl bigint := stored_procedures.fn_enum_id('wallet_entry_type', 'profile_download_debit');
  v_debit_out bigint := stored_procedures.fn_enum_id('wallet_entry_type', 'outreach_debit');
  v_debit_job bigint := stored_procedures.fn_enum_id('wallet_entry_type', 'job_post_debit');
  rec record;
  v_bal numeric(14,2);
  v_amt numeric(14,2);
BEGIN
  IF NOT EXISTS (SELECT 1 FROM billing.wallet_ledger_entry WHERE idempotency_key LIKE 'ENRICH-SPEND-%') THEN
    FOR rec IN SELECT id, currency_id, cached_balance FROM billing.wallet ORDER BY id LOOP
      v_bal := rec.cached_balance;
      v_amt := LEAST(350.00, v_bal);
      IF v_amt > 0 THEN
        v_bal := v_bal - v_amt;
        INSERT INTO billing.wallet_ledger_entry (wallet_id, entry_type_id, amount_signed, balance_after, currency_id, idempotency_key, description, actor_user_id, recorded_at)
        VALUES (rec.id, v_debit_dl, -v_amt, v_bal, rec.currency_id, 'ENRICH-SPEND-DL-' || rec.id, 'Bulk candidate resume downloads', 1, '2026-08-14 11:00:00+00');
      END IF;
      v_amt := LEAST(200.00, v_bal);
      IF v_amt > 0 THEN
        v_bal := v_bal - v_amt;
        INSERT INTO billing.wallet_ledger_entry (wallet_id, entry_type_id, amount_signed, balance_after, currency_id, idempotency_key, description, actor_user_id, recorded_at)
        VALUES (rec.id, v_debit_out, -v_amt, v_bal, rec.currency_id, 'ENRICH-SPEND-OUT-' || rec.id, 'Bulk outreach campaign credits', 1, '2026-09-22 15:30:00+00');
      END IF;
      v_amt := LEAST(150.00, v_bal);
      IF v_amt > 0 THEN
        v_bal := v_bal - v_amt;
        INSERT INTO billing.wallet_ledger_entry (wallet_id, entry_type_id, amount_signed, balance_after, currency_id, idempotency_key, description, actor_user_id, recorded_at)
        VALUES (rec.id, v_debit_job, -v_amt, v_bal, rec.currency_id, 'ENRICH-SPEND-JOB-' || rec.id, 'Featured job requirement posting fee', 1, '2026-10-08 09:15:00+00');
      END IF;
      UPDATE billing.wallet SET cached_balance = v_bal WHERE id = rec.id;
    END LOOP;
  END IF;
END;
$$;

-- Historical non-overlapping expired subscriptions for 2025 (validates renewal rate!)
INSERT INTO billing.subscription_period (
  account_id, licence_id, plan_id, subscription_status_id,
  start_date, end_date, auto_renew, is_enforced_active
)
SELECT
  g, g, ((g - 1) % 3) + 1,
  stored_procedures.fn_enum_id('subscription_status', CASE WHEN g % 5 = 0 THEN 'cancelled' ELSE 'expired' END),
  '2025-01-01'::date, '2025-12-31'::date,
  (g % 5 <> 0),
  false
FROM generate_series(1, 20) g
WHERE NOT EXISTS (
  SELECT 1 FROM billing.subscription_period sp WHERE sp.licence_id = g AND sp.start_date = '2025-01-01'::date
);

-- 3. Recruitment HR: Realistic Interviews & Offers linked to seeded partitioned applications
INSERT INTO recruitment.interview (
  job_application_id, applied_at, interview_round, interview_type_id,
  interviewer_user_id, interviewer_name, scheduled_at, duration_minutes,
  interview_status_id, rating_score
)
SELECT
  ja.id, ja.applied_at, 1 + (row_number() OVER () % 3)::smallint,
  stored_procedures.fn_enum_id('interview_type', (ARRAY['phone','video','onsite'])[((row_number() OVER ()) % 3) + 1]),
  1 + ((row_number() OVER ()) % 20),
  'Panel Reviewer #' || (1 + ((row_number() OVER ()) % 20)),
  ja.applied_at + interval '6 days',
  (ARRAY[30,45,60])[((row_number() OVER ()) % 3) + 1],
  stored_procedures.fn_enum_id('interview_status', CASE WHEN ja.current_stage_id >= 4 THEN 'completed' ELSE 'scheduled' END),
  round((5.5 + random() * 4.2)::numeric, 2)
FROM (
  SELECT id, applied_at, current_stage_id
  FROM recruitment.job_application
  WHERE current_stage_id IN (3,4,5)
  LIMIT 600
) ja
WHERE NOT EXISTS (SELECT 1 FROM recruitment.interview);

INSERT INTO recruitment.job_offer (
  job_application_id, applied_at, offered_salary, salary_currency_id,
  offer_status_id, offered_at, expected_join_date, responded_at, joined_at
)
SELECT
  ja.id, ja.applied_at,
  round((650000 + random() * 1800000)::numeric, 2),
  1,
  stored_procedures.fn_enum_id('offer_status', CASE WHEN ja.current_stage_id = 5 THEN 'joined' ELSE 'extended' END),
  ja.applied_at + interval '18 days',
  (ja.applied_at + interval '48 days')::date,
  CASE WHEN ja.current_stage_id = 5 THEN ja.applied_at + interval '21 days' ELSE NULL END,
  CASE WHEN ja.current_stage_id = 5 THEN ja.applied_at + interval '46 days' ELSE NULL END
FROM (
  SELECT id, applied_at, current_stage_id
  FROM recruitment.job_application
  WHERE current_stage_id IN (4,5)
  LIMIT 350
) ja
WHERE NOT EXISTS (SELECT 1 FROM recruitment.job_offer);

-- 4. Security Analytics: Rich Login Attempts & Audit Trail
INSERT INTO licensing.login_attempt (
  app_user_id, attempted_email, device_identifier, outcome_code, failure_reason, ip_address_hash, attempted_at
)
SELECT
  1 + (g % 200),
  'user' || (1 + (g % 200)) || '@talentra.example.com',
  'dev-fp-' || (1 + (g % 80)),
  CASE
    WHEN g % 23 = 0 THEN 'device_limit_exceeded'
    WHEN g % 17 = 0 THEN 'account_locked'
    WHEN g % 9 = 0 THEN 'invalid_credentials'
    ELSE 'success'
  END,
  CASE
    WHEN g % 23 = 0 THEN 'Active sessions >= licence max_devices_per_user'
    WHEN g % 17 = 0 THEN 'Too many consecutive failed attempts'
    WHEN g % 9 = 0 THEN 'Invalid password hash'
    ELSE NULL
  END,
  encode(digest('ip-' || (g % 60), 'sha256'), 'hex'),
  '2026-10-01 00:00:00+00'::timestamptz + make_interval(hours => (g * 2) % 1900)
FROM generate_series(1, 500) g
WHERE (SELECT count(*) FROM licensing.login_attempt) < 100;

INSERT INTO admin_security.audit_log (
  actor_user_id, actor_role_code, action_code, target_schema, target_table, target_record_id, outcome_code, detail_payload, occurred_at
)
SELECT
  1 + (g % 40),
  (ARRAY['super_admin','admin','recruiter','account_admin','consultant'])[(g % 5) + 1],
  (ARRAY['login_device_limit_exceeded','role_assigned','session_revoked','wallet_debit','job_published','candidate_create_denied','user_status_changed'])[(g % 7) + 1],
  (ARRAY['licensing','admin_security','licensing','billing','recruitment','profile','admin_security'])[(g % 7) + 1],
  (ARRAY['user_session','user_role','user_session','wallet_ledger_entry','job_requirement','candidate_profile','app_user'])[(g % 7) + 1],
  g,
  CASE WHEN g % 7 IN (0,5) THEN 'denied' ELSE 'success' END,
  jsonb_build_object('event_seq', g, 'source', 'platform_audit'),
  '2026-10-01 00:00:00+00'::timestamptz + make_interval(hours => (g * 8) % 1900)
FROM generate_series(1, 120) g
WHERE (SELECT count(*) FROM admin_security.audit_log) < 50;

ANALYZE;
