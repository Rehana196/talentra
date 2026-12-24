-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- sql/16_executive_analytics_views.sql
-- Purpose: 8-Category Executive Analytics & Advanced Intelligence SQL Views
--          (Reuses existing analytics.* & reporting_views.* with zero duplication!)
-- ============================================================================

-- 1. RECRUITMENT ANALYTICS: Drop-off, Conversion & Avg Time-to-Hire
CREATE OR REPLACE VIEW reporting_views.vw_analytics_recruitment_summary AS
WITH stage_cnt AS (
  SELECT
    count(*) AS total_apps,
    count(*) FILTER (WHERE current_stage_id >= 2 AND current_stage_id <> 6) AS reached_shortlist,
    count(*) FILTER (WHERE current_stage_id IN (3,4,5)) AS reached_interview,
    count(*) FILTER (WHERE current_stage_id IN (4,5)) AS reached_offer,
    count(*) FILTER (WHERE current_stage_id = 5) AS hired,
    count(*) FILTER (WHERE current_stage_id = 6) AS rejected
  FROM recruitment.job_application
  WHERE deleted_at IS NULL
),
tth AS (
  SELECT round(avg(extract(epoch FROM (jo.joined_at - jo.applied_at)) / 86400.0)::numeric, 1) AS avg_time_to_hire_days
  FROM recruitment.job_offer jo
  WHERE jo.joined_at IS NOT NULL
)
SELECT
  s.*,
  round((s.reached_interview::numeric / NULLIF(s.total_apps, 0)) * 100, 2) AS app_to_interview_pct,
  round((s.hired::numeric / NULLIF(s.reached_interview, 0)) * 100, 2) AS interview_to_hire_pct,
  round((s.hired::numeric / NULLIF(s.total_apps, 0)) * 100, 2) AS overall_hire_rate_pct,
  COALESCE(t.avg_time_to_hire_days, 0) AS avg_time_to_hire_days
FROM stage_cnt s CROSS JOIN tth t;

-- 2. FINANCIAL ANALYTICS: Revenue, MRR, Refunds, Success/Fail Rate, Avg Tx Value
CREATE OR REPLACE VIEW reporting_views.vw_analytics_financial_summary AS
SELECT
  count(*) AS total_transactions,
  count(*) FILTER (WHERE ev.enum_code = 'paid') AS paid_count,
  count(*) FILTER (WHERE ev.enum_code = 'failed') AS failed_count,
  count(*) FILTER (WHERE ev.enum_code = 'pending') AS pending_count,
  count(*) FILTER (WHERE ev.enum_code = 'refunded') AS refunded_count,
  COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code = 'paid'), 0)::numeric(14,2) AS total_revenue,
  COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code = 'paid' AND pur.enum_code = 'subscription'), 0)::numeric(14,2) AS subscription_revenue,
  COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code = 'paid' AND pur.enum_code = 'wallet_recharge'), 0)::numeric(14,2) AS recharge_revenue,
  COALESCE((SELECT sum(refund_amount) FROM billing.payment_refund), 0)::numeric(14,2) AS total_refunds,
  COALESCE(round(avg(po.net_amount) FILTER (WHERE ev.enum_code = 'paid')::numeric, 2), 0) AS avg_transaction_value,
  round((count(*) FILTER (WHERE ev.enum_code = 'failed')::numeric / NULLIF(count(*), 0)) * 100, 2) AS failure_rate_pct,
  round((count(*) FILTER (WHERE ev.enum_code = 'refunded')::numeric / NULLIF(count(*), 0)) * 100, 2) AS refund_rate_pct
FROM billing.payment_order po
JOIN master_data.enum_value ev ON ev.id = po.payment_status_id
JOIN master_data.enum_value pur ON pur.id = po.order_purpose_id;

-- 3. GIG MARKETPLACE ANALYTICS: Supply/Demand Gap, Avg Gig Value, Success Rate
CREATE OR REPLACE VIEW reporting_views.vw_analytics_gig_summary AS
SELECT
  (SELECT count(*) FROM gig_marketplace.gig_request WHERE deleted_at IS NULL) AS total_gigs,
  (SELECT count(*) FROM gig_marketplace.gig_request gr JOIN master_data.enum_value ev ON ev.id = gr.gig_status_id WHERE ev.enum_code = 'open' AND gr.deleted_at IS NULL) AS active_gigs,
  (SELECT count(*) FROM gig_marketplace.gig_worker_profile WHERE deleted_at IS NULL) AS total_workers,
  (SELECT count(*) FROM gig_marketplace.gig_worker_profile WHERE is_available = true AND deleted_at IS NULL) AS available_workers,
  (SELECT count(*) FROM gig_marketplace.gig_application) AS total_gig_apps,
  (SELECT count(*) FROM gig_marketplace.gig_assignment) AS completed_assignments,
  (SELECT COALESCE(round(avg(defined_price)::numeric, 2), 0) FROM gig_marketplace.gig_request WHERE deleted_at IS NULL) AS avg_gig_value,
  (SELECT COALESCE(sum(total_reconciled_amount), 0)::numeric(14,2) FROM gig_marketplace.gig_external_earning) AS total_reconciled_payouts,
  (SELECT COALESCE(round(avg(rating_score)::numeric, 2), 0) FROM gig_marketplace.gig_rating) AS avg_gig_rating;

-- 4. SUBSCRIPTION ANALYTICS: Plan-wise Active, Expired & Renewal Rate
CREATE OR REPLACE VIEW reporting_views.vw_analytics_subscription_summary AS
SELECT
  p.plan_code,
  p.price_amount AS monthly_equiv_price,
  count(sp.id) FILTER (WHERE ev.enum_code = 'active') AS active_count,
  count(sp.id) FILTER (WHERE ev.enum_code = 'expired') AS expired_count,
  count(sp.id) FILTER (WHERE ev.enum_code = 'cancelled') AS cancelled_count,
  round((count(sp.id) FILTER (WHERE ev.enum_code = 'active')::numeric * p.price_amount), 2) AS plan_revenue_booked
FROM billing.plan p
LEFT JOIN billing.subscription_period sp ON sp.plan_id = p.id
LEFT JOIN master_data.enum_value ev ON ev.id = sp.subscription_status_id
GROUP BY p.id, p.plan_code, p.price_amount
ORDER BY plan_revenue_booked DESC;

-- 5. ORGANISATION & HR ANALYTICS: Dept Recruitment + Recruiter Efficiency Index
CREATE OR REPLACE VIEW reporting_views.vw_analytics_hr_departments AS
SELECT
  COALESCE(jr.department, 'Unassigned') AS department,
  count(DISTINCT jr.id) AS job_count,
  sum(jr.positions_count) AS total_positions,
  count(DISTINCT jr.id) FILTER (WHERE jr.is_open_to_consultants) AS consultant_open_count
FROM recruitment.job_requirement jr
WHERE jr.deleted_at IS NULL
GROUP BY COALESCE(jr.department, 'Unassigned')
ORDER BY job_count DESC;

CREATE OR REPLACE VIEW reporting_views.vw_analytics_recruiter_scorecard AS
SELECT
  u.id AS recruiter_user_id,
  u.full_name,
  o.organisation_name,
  count(DISTINCT jr.id) AS managed_jobs,
  count(DISTINCT sr.id) AS sourcing_links
FROM organisation.recruiter_organisation_map rom
JOIN admin_security.app_user u ON u.id = rom.recruiter_user_id
JOIN organisation.organisation o ON o.id = rom.organisation_id
LEFT JOIN recruitment.job_requirement jr ON jr.organisation_id = o.id AND jr.deleted_at IS NULL
LEFT JOIN sourcing.sourcing_request sr ON sr.job_requirement_id = jr.id
WHERE rom.is_active = true
GROUP BY u.id, u.full_name, o.organisation_name
ORDER BY managed_jobs DESC
LIMIT 20;

-- 6. SECURITY ANALYTICS: Login Outcomes & Audit Action Mix
CREATE OR REPLACE VIEW reporting_views.vw_analytics_security_logins AS
SELECT
  outcome_code,
  count(*) AS attempt_count,
  round((count(*)::numeric / NULLIF(sum(count(*)) OVER (), 0)) * 100, 2) AS share_pct
FROM licensing.login_attempt
GROUP BY outcome_code
ORDER BY attempt_count DESC;

-- 7. ADVANCED: Candidate Quality Score Distribution (Real Computed Feature)
CREATE OR REPLACE VIEW reporting_views.vw_analytics_candidate_quality AS
SELECT
  CASE
    WHEN profile_completion_pct >= 85 THEN '85-100 (Platinum)'
    WHEN profile_completion_pct >= 70 THEN '70-84 (Gold)'
    WHEN profile_completion_pct >= 55 THEN '55-69 (Silver)'
    ELSE '0-54 (Needs Enrichment)'
  END AS quality_band,
  count(*) AS candidate_count,
  round(avg(total_experience_years)::numeric, 1) AS avg_experience_years
FROM profile.candidate_profile
WHERE deleted_at IS NULL
GROUP BY 1
ORDER BY 1 DESC;
