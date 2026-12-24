-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 14_indexes.sql  (Rule 1 Naming: idx_<table>_<column>)
-- Covers foreign keys, search paths, RLS predicates, and partial indexes.
-- Note: Module-tuned indexes evaluated with before/after benchmarks in
--       scripts/run_benchmarks.py.
-- ============================================================================

-- master_data
CREATE INDEX IF NOT EXISTS idx_state_country_id ON master_data.state (country_id);
CREATE INDEX IF NOT EXISTS idx_city_state_id ON master_data.city (state_id);
CREATE INDEX IF NOT EXISTS idx_enum_value_type_id ON master_data.enum_value (enum_type_id, is_active);
CREATE INDEX IF NOT EXISTS idx_ui_translation_lang_id ON master_data.ui_translation (language_id);
CREATE INDEX IF NOT EXISTS idx_skill_name_trgm ON master_data.skill USING gin (skill_name gin_trgm_ops);

-- admin_security
CREATE INDEX IF NOT EXISTS idx_user_role_user_id ON admin_security.user_role (app_user_id) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_block_list_blocked_user ON admin_security.block_list (blocked_user_id, blocker_user_id) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_block_list_blocked_org ON admin_security.block_list (blocked_organisation_id, blocker_user_id) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_audit_log_actor_time ON admin_security.audit_log (actor_user_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_log_action_time ON admin_security.audit_log (action_code, occurred_at DESC);

-- organisation
CREATE INDEX IF NOT EXISTS idx_org_account_id ON organisation.organisation (account_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_org_location_org_city ON organisation.organisation_location (organisation_id, city_id);
CREATE INDEX IF NOT EXISTS idx_recruiter_map_user_active ON organisation.recruiter_organisation_map (recruiter_user_id, organisation_id, effective_from, effective_to) WHERE is_active = true;

-- profile
CREATE INDEX IF NOT EXISTS idx_candidate_profile_city_exp ON profile.candidate_profile (city_id, total_experience_years) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_candidate_profile_name_trgm ON profile.candidate_profile USING gin ((first_name || ' ' || COALESCE(last_name, '')) gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_candidate_profile_dup ON profile.candidate_profile (is_duplicate_flag) WHERE is_duplicate_flag = true;
CREATE INDEX IF NOT EXISTS idx_candidate_education_cand ON profile.candidate_education (candidate_profile_id);
CREATE INDEX IF NOT EXISTS idx_candidate_experience_cand ON profile.candidate_experience (candidate_profile_id);
CREATE INDEX IF NOT EXISTS idx_candidate_skill_skill_cand ON profile.candidate_skill (skill_id, candidate_profile_id);
CREATE INDEX IF NOT EXISTS idx_candidate_skill_cand ON profile.candidate_skill (candidate_profile_id);
CREATE INDEX IF NOT EXISTS idx_resume_version_cand ON profile.resume_version (candidate_profile_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_profile_view_cand_time ON profile.profile_view_history (candidate_profile_id, viewed_at DESC);

-- recruitment
CREATE INDEX IF NOT EXISTS idx_job_req_org_status ON recruitment.job_requirement (organisation_id, job_status_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_job_req_cat_city_open ON recruitment.job_requirement (job_category_id, city_id, is_open_to_consultants) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_job_req_title_trgm ON recruitment.job_requirement USING gin (job_title gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_job_req_skill_skill ON recruitment.job_requirement_skill (skill_id, job_requirement_id);
CREATE INDEX IF NOT EXISTS idx_job_app_job_stage ON recruitment.job_application (job_requirement_id, current_stage_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_job_app_candidate_time ON recruitment.job_application (candidate_profile_id, applied_at DESC);
CREATE INDEX IF NOT EXISTS idx_job_app_status ON recruitment.job_application (application_status_id, applied_at DESC);
CREATE INDEX IF NOT EXISTS idx_app_hist_app_time ON recruitment.application_status_history (job_application_id, changed_at DESC);
CREATE INDEX IF NOT EXISTS idx_interview_scheduled_at ON recruitment.interview (scheduled_at);

-- gig_marketplace
CREATE INDEX IF NOT EXISTS idx_gig_req_status_window ON gig_marketplace.gig_request (gig_status_id, window_start, window_end) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_gig_req_org ON gig_marketplace.gig_request (organisation_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_gig_app_req_worker ON gig_marketplace.gig_application (gig_request_id, gig_worker_profile_id);
CREATE INDEX IF NOT EXISTS idx_gig_assign_worker_active ON gig_marketplace.gig_assignment (gig_worker_profile_id, assignment_start, assignment_end) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_gig_earning_assign_snap ON gig_marketplace.gig_external_earning (gig_assignment_id, external_snapshot_at DESC);

-- licensing
CREATE INDEX IF NOT EXISTS idx_user_session_active_lookup ON licensing.user_session (app_user_id, licence_id, expires_at) WHERE ended_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_login_attempt_user_time ON licensing.login_attempt (app_user_id, attempted_at DESC);

-- sourcing
CREATE INDEX IF NOT EXISTS idx_sourcing_req_job_status ON sourcing.sourcing_request (job_requirement_id, request_status_id);
CREATE INDEX IF NOT EXISTS idx_outreach_recip_cand ON sourcing.outreach_recipient (candidate_profile_id);

-- billing
CREATE INDEX IF NOT EXISTS idx_sub_period_licence_dates ON billing.subscription_period (licence_id, start_date, end_date) WHERE is_enforced_active = true;
CREATE INDEX IF NOT EXISTS idx_payment_order_account_time ON billing.payment_order (account_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_wallet_ledger_wallet_time ON billing.wallet_ledger_entry (wallet_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_profile_dl_org_time ON billing.profile_download_history (organisation_id, downloaded_at DESC);

-- notifications
CREATE INDEX IF NOT EXISTS idx_notification_user_unread ON notifications.notification (recipient_user_id, created_at DESC) WHERE is_read = false;
CREATE INDEX IF NOT EXISTS idx_notif_delivery_status_time ON notifications.notification_delivery (delivery_status_id, queued_at DESC);
CREATE INDEX IF NOT EXISTS idx_support_ticket_status ON notifications.support_ticket (ticket_status_id, created_at DESC);

-- analytics
CREATE INDEX IF NOT EXISTS idx_fact_app_date_cat ON analytics.fact_application (date_key, dim_job_category_id);
CREATE INDEX IF NOT EXISTS idx_fact_app_org_stage ON analytics.fact_application (dim_organisation_id, stage_code);
CREATE INDEX IF NOT EXISTS idx_fact_gig_date ON analytics.fact_gig_assignment (date_key);
