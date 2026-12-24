-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- sql/queries/module_validation_queries.sql
-- Module-by-module validation queries (Milestone 20: B67, B68, B69)
-- ============================================================================

-- [B67] Administration, Organisation & Gig Marketplace
SELECT r.role_code, count(ur.id) AS assigned_users
FROM admin_security.role r
LEFT JOIN admin_security.user_role ur ON ur.role_id = r.id AND ur.is_active = true
GROUP BY r.role_code
ORDER BY r.role_code;

SELECT o.id, o.organisation_name, count(rom.id) AS mapped_recruiters, count(DISTINCT jr.id) AS job_count
FROM organisation.organisation o
LEFT JOIN organisation.recruiter_organisation_map rom ON rom.organisation_id = o.id AND rom.is_active = true
LEFT JOIN recruitment.job_requirement jr ON jr.organisation_id = o.id AND jr.deleted_at IS NULL
GROUP BY o.id, o.organisation_name
ORDER BY job_count DESC
LIMIT 10;

SELECT ga.id, ga.external_handoff_ref, gr.gig_title, gee.estimated_amount,
       gee.total_reconciled_amount, gee.projected_amount, rat.rating_score
FROM gig_marketplace.gig_assignment ga
JOIN gig_marketplace.gig_request gr ON gr.id = ga.gig_request_id
LEFT JOIN gig_marketplace.gig_external_earning gee ON gee.gig_assignment_id = ga.id
LEFT JOIN gig_marketplace.gig_rating rat ON rat.gig_assignment_id = ga.id
ORDER BY ga.id
LIMIT 10;

-- [B68] Licences, Sourcing & Subscriptions
SELECT l.id, l.max_users, l.max_devices_per_user,
       count(sa.id) FILTER (WHERE sa.is_active) AS allocated_seats
FROM licensing.licence l
LEFT JOIN licensing.seat_allocation sa ON sa.licence_id = l.id
GROUP BY l.id, l.max_users, l.max_devices_per_user
ORDER BY l.id
LIMIT 10;

SELECT ev.enum_code AS sourcing_status, count(*) AS request_count
FROM sourcing.sourcing_request sr
JOIN master_data.enum_value ev ON ev.id = sr.request_status_id
GROUP BY ev.enum_code;

SELECT sp.id, p.plan_code, sp.start_date, sp.end_date, sp.is_enforced_active
FROM billing.subscription_period sp
JOIN billing.plan p ON p.id = sp.plan_id
ORDER BY sp.id
LIMIT 10;

-- [B69] Notifications, Analytics & Shared Items
SELECT tableoid::regclass AS notif_partition, count(*) AS delivery_rows
FROM notifications.notification_delivery
GROUP BY tableoid::regclass
ORDER BY notif_partition;

SELECT job_category_code, stage_code, total_applications
FROM analytics.mv_recruitment_pipeline
ORDER BY job_category_code, stage_order
LIMIT 24;

SELECT count(*) AS active_blocks FROM admin_security.block_list WHERE is_active = true;
SELECT count(*) AS audit_events FROM admin_security.audit_log;
