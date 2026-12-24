# Legacy Dump Audit (`talentra_db` Prototype)

## 1. Source Audited
The uploaded `PGDMP talentra_db` (PostgreSQL 19.0) dump contains an early-stage prototype with:
- **13 empty/partial schemas**: `analytics`, `candidate_recruitment`, `common`, `constraint_management`, `finance`, `gig_marketplace`, `index_management`, `master_data`, `notifications`, `organisation_security`, `reporting_views`, `stored_procedures`, `subscriptions_licences`.
- **20 tables** across `common` (5), `public` (4), and `candidate_recruitment` (11).
- **4 views**: `v_application_tracking`, `v_candidate_profile_report`, `v_interview_schedule`, `v_recruitment_pipeline`.
- **1 function + 4 triggers**: `candidate_recruitment.set_updated_at()`.
- **Sequence high-water marks** indicating minimal smoke data (1 candidate, 1 job posting, 1 application, 1 interview, 5 skills, 6 recruitment stages, 8 roles, 4 permissions, org ID 500, user ID 2000).

## 2. Rule Compliance Defects Found in Legacy Dump

| Section 5 Rule Group | Defect in Legacy Dump | Resolution in Rebuilt `talentra_db` |
|---|---|---|
| 1: Naming conventions | Plural table names (`candidate_profiles`, `job_postings`, `users`, `roles`, `cities`). PKs named `<table>_id` instead of `id`. Views named `v_*` instead of `vw_*`. | All tables singular (`candidate_profile`, `job_requirement`, `app_user`, `role`, `city`). All PKs named `id`. FKs named `<table>_id`. Views prefixed `vw_`, matviews `mv_`. |
| 1: Reserved keywords | Table `users` and columns like `code`, `status`, `rating` risk reserved-word friction across engines (MySQL/PostgreSQL). | Renamed `users` → `app_user`; qualified/replaced ambiguous names (`code` → `<entity>_code`, `status` → `<entity>_status_code`). Verified against PG 19 & MySQL 8.4 reserved lists. |
| 2: Keys & constraints | No `btree_gist` exclusion constraints; no concurrency/device-limit locking; `job_applications` lacks `ON DELETE` explicit policy; `application_status_history` & `interviews` FK missing explicit rules on other tables. | All FKs have explicit `ON UPDATE`/`ON DELETE`. Exclusion constraints prevent overlapping gig assignments, recruiter mappings, and subscription periods. Login procedure uses `FOR UPDATE` locking. |
| 3: Standard domains | Free-text enumerations in CHECK arrays (`'submitted'`, `'under_review'`, `'scheduled'`, `'onsite'`, `'draft'`). Missing companion `currency_code` on salary columns. Phone not split into E.164 + country. Emails not lowercased/checked. | All enumerations moved to lookup tables (`master_data.enum_value` + `enum_value_translation` or dedicated domain lookups). Money columns paired with `currency_code`. E.164 phone + `phone_country_code` CHECKs. Lowercase email CHECK. |
| 4: Audit & lifecycle | Missing `created_by`, `updated_by`, `deleted_at` on all tables. No `audit_log`, no `system_error_log`, no `retention_policy`. | Every business table carries `created_at`, `created_by`, `updated_at`, `updated_by` and soft-delete `deleted_at` (or documented hard-delete / append-only rule). Append-only enforced via triggers & role privileges. |
| 5: Nullability & unknowns | Nullable columns undocumented; no distinction between undisclosed salary vs not applicable. | Added `salary_disclosure_code` (`disclosed`, `not_disclosed`, `not_applicable`) and full nullability justification in Data Dictionary. |
| 6: Sensitive data classification | Only 8 columns had `COMMENT ON COLUMN` tags; non-standard labels (`Personal - Confidential`, `Internal`). | 100% of columns tagged in Data Dictionary and PG comments using the four standard classes: `Public`, `Internal`, `Personal`, `Sensitive`. |
| 7: Multilingual data | `common.languages` exists, but no `ui_label` / `ui_translation` tables and no `language_id` on user-entered content. | Full `ui_label` + `ui_translation` schema with fallback to `'en'`, plus `language_id` on job descriptions, resumes, FAQs, and community posts. |
| 8: Physical objects | Views in `candidate_recruitment` as `v_*`; no partitioning; no `analytics` star schema. | Partitioned `job_application`, `notification_delivery`, and `audit_log`. Star schema in `analytics` (`dim_*`, `fact_*`, `agg_*`, `mv_*`). |
| 9: Licensing, devices, sessions | Completely missing. | Full `licensing` schema with positive-integer checks, device registration, session tracking, login attempts, revocation events, and transactional limit enforcement. |
| 10: Money, subscriptions, history | Completely missing (`finance` and `subscriptions_licences` schemas were empty). | Full `billing` schema with append-only `wallet_ledger_entry`, non-overlapping `subscription_period`, payment orders, invoices, refunds, and append-only `profile_download_history`. |
| Schema placement | `roles`, `permissions`, `organisations`, `users` created inside `public`. | Moved to `admin_security` and `organisation`. Nothing lives in `public`. |
| Missing core modules | Missing Gig Marketplace, Sourcing & Consultant Requests, Notifications/Preferences/Community, Consent, Blocking, Analytics, Tier 3 Stretch. | All 11 mandatory modules + Tier 3 stretch module implemented completely. |

## 3. Legacy-to-Canonical Mapping
See [99_legacy_migration_map.sql](file:///C:/Users/H.Rehana/.gemini/antigravity/scratch/talentra_db/sql/99_legacy_migration_map.sql) for the exact SQL mapping to migrate data from the prototype dump into the canonical schema.
