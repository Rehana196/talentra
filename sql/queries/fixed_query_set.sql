-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- sql/queries/fixed_query_set.sql
-- Fixed 12-query benchmark set (functional, transactional, lookup, performance)
-- ============================================================================

-- Q01 [Lookup/Search]: Published permanent/staffing jobs in a city matching title trigram
SELECT jr.id, jr.job_title, o.organisation_name, c.city_name, jr.minimum_salary, jr.maximum_salary
FROM recruitment.job_requirement jr
JOIN organisation.organisation o ON o.id = jr.organisation_id
JOIN master_data.city c ON c.id = jr.city_id
JOIN master_data.enum_value ev ON ev.id = jr.job_status_id
WHERE jr.deleted_at IS NULL
  AND ev.enum_code = 'published'
  AND jr.city_id = 1
  AND jr.job_title ILIKE '%Engineer%'
ORDER BY jr.posted_at DESC NULLS LAST
LIMIT 25;

-- Q02 [Candidate Search]: Candidates by city, experience band, and skill
SELECT cp.id, cp.first_name, cp.last_name, cp.total_experience_years, cs.years_of_experience
FROM profile.candidate_profile cp
JOIN profile.candidate_skill cs ON cs.candidate_profile_id = cp.id
WHERE cp.deleted_at IS NULL
  AND cp.city_id = 1
  AND cp.total_experience_years BETWEEN 2 AND 8
  AND cs.skill_id = 1
ORDER BY cp.profile_completion_pct DESC
LIMIT 50;

-- Q03 [Pipeline Aggregation]: Application funnel counts per stage for a job category (partition-pruned)
SELECT rs.stage_code, rs.stage_order, count(*) AS total_applications
FROM recruitment.job_application ja
JOIN recruitment.job_requirement jr ON jr.id = ja.job_requirement_id
JOIN master_data.recruitment_stage rs ON rs.id = ja.current_stage_id
WHERE ja.deleted_at IS NULL
  AND ja.applied_at >= '2026-07-01 00:00:00+00'
  AND ja.applied_at <  '2026-10-01 00:00:00+00'
  AND jr.job_category_id = 1
GROUP BY rs.stage_code, rs.stage_order
ORDER BY rs.stage_order;

-- Q04 [Candidate Application History]: Latest 20 applications for a candidate
SELECT ja.id, jr.job_title, rs.stage_code, ev.enum_code AS status_code, ja.applied_at
FROM recruitment.job_application ja
JOIN recruitment.job_requirement jr ON jr.id = ja.job_requirement_id
JOIN master_data.recruitment_stage rs ON rs.id = ja.current_stage_id
JOIN master_data.enum_value ev ON ev.id = ja.application_status_id
WHERE ja.candidate_profile_id = 100
  AND ja.deleted_at IS NULL
ORDER BY ja.applied_at DESC
LIMIT 20;

-- Q05 [Employer Recruiter Pipeline]: All active applications across an org's jobs
SELECT jr.id AS job_id, jr.job_title, count(ja.id) AS app_count
FROM recruitment.job_requirement jr
LEFT JOIN recruitment.job_application ja
    ON ja.job_requirement_id = jr.id
   AND ja.deleted_at IS NULL
   AND ja.applied_at >= '2026-01-01 00:00:00+00'
WHERE jr.organisation_id = 1
  AND jr.deleted_at IS NULL
GROUP BY jr.id, jr.job_title
ORDER BY app_count DESC
LIMIT 25;

-- Q06 [Multilingual UI Lookup]: Translation with fallback to default English
SELECT
    ul.label_key,
    COALESCE(t_req.translated_text, t_en.translated_text) AS display_text
FROM master_data.ui_label ul
LEFT JOIN master_data.ui_translation t_req
    ON t_req.ui_label_id = ul.id
   AND t_req.language_id = (SELECT id FROM master_data.language WHERE language_code = 'hi')
LEFT JOIN master_data.ui_translation t_en
    ON t_en.ui_label_id = ul.id
   AND t_en.language_id = (SELECT id FROM master_data.language WHERE language_code = 'en')
WHERE ul.module_name = 'recruitment';

-- Q07 [Gig Marketplace]: Available gig requests with external reconciled earnings summary
SELECT gr.id, gr.gig_title, gr.defined_price, cur.currency_code,
       count(DISTINCT ga.id) AS assigned_workers,
       COALESCE(sum(gee.total_reconciled_amount), 0) AS total_reconciled
FROM gig_marketplace.gig_request gr
JOIN master_data.currency cur ON cur.id = gr.currency_id
LEFT JOIN gig_marketplace.gig_assignment ga ON ga.gig_request_id = gr.id
LEFT JOIN gig_marketplace.gig_external_earning gee ON gee.gig_assignment_id = ga.id
WHERE gr.deleted_at IS NULL
GROUP BY gr.id, gr.gig_title, gr.defined_price, cur.currency_code
ORDER BY total_reconciled DESC
LIMIT 20;

-- Q08 [Sourcing & Consultants]: Consultant-open jobs with active sourcing request counts
SELECT jr.id, jr.job_title, o.organisation_name, count(sr.id) AS sourcing_requests
FROM recruitment.job_requirement jr
JOIN organisation.organisation o ON o.id = jr.organisation_id
LEFT JOIN sourcing.sourcing_request sr ON sr.job_requirement_id = jr.id
WHERE jr.is_open_to_consultants = true
  AND jr.deleted_at IS NULL
GROUP BY jr.id, jr.job_title, o.organisation_name
ORDER BY sourcing_requests DESC
LIMIT 20;

-- Q09 [Wallet Ledger Reconciliation]: Verify cached wallet balance matches append-only ledger
SELECT wallet_id, account_id, currency_code, cached_balance, ledger_sum, variance_amount
FROM reporting_views.vw_wallet_balance_check
WHERE variance_amount <> 0
LIMIT 20;

-- Q10 [Notifications High-Volume Write Path]: Unread notifications & delivery status breakdown
SELECT ev.enum_code AS delivery_status, count(*) AS delivery_count
FROM notifications.notification_delivery nd
JOIN master_data.enum_value ev ON ev.id = nd.delivery_status_id
WHERE nd.queued_at >= '2026-11-01 00:00:00+00'
  AND nd.queued_at <  '2026-12-01 00:00:00+00'
GROUP BY ev.enum_code
ORDER BY delivery_count DESC;

-- Q11 [Analytics Star Schema]: Monthly hires & avg time-to-shortlist by job category
SELECT dd.year_num, dd.month_num, djc.job_category_code,
       count(*) AS total_apps,
       count(*) FILTER (WHERE fa.is_hired) AS hired_count,
       round(avg(fa.time_to_shortlist_hours), 2) AS avg_hrs_to_shortlist
FROM analytics.fact_application fa
JOIN analytics.dim_date dd ON dd.date_key = fa.date_key
JOIN analytics.dim_job_category djc ON djc.id = fa.dim_job_category_id
GROUP BY dd.year_num, dd.month_num, djc.job_category_code
ORDER BY dd.year_num, dd.month_num, hired_count DESC;

-- Q12 [Fuzzy Name / Duplicate Detection]: Trigram search for potential duplicate candidate names
SELECT cp.id, cp.first_name, cp.last_name, cp.email, cp.is_duplicate_flag
FROM profile.candidate_profile cp
WHERE cp.deleted_at IS NULL
  AND (cp.first_name || ' ' || COALESCE(cp.last_name, '')) ILIKE '%Aarav Sharma%'
LIMIT 25;
