# Security Design Note, PII Handling & Threat Model

## 1. Access Control Architecture (Defense in Depth)
All privileges in Section 3 are enforced inside PostgreSQL — **never solely in the UI**:
- **9 Database Roles** (`NOINHERIT`, `NOLOGIN` group roles): `role_super_admin`, `role_admin`, `role_account_admin`, `role_guest`, `role_candidate`, `role_employer`, `role_recruiter`, `role_consultant`, `role_placement_officer`.
- **Recruiter Tenant Isolation (RLS)**: `pol_job_req_recruiter` restricts `recruitment.job_requirement` to organisations linked via active, effective-dated rows in `organisation.recruiter_organisation_map`.
- **Consultant Openness (RLS + Trigger)**: `pol_job_req_consultant` filters `is_open_to_consultants = true`; trigger `trg_sourcing_req_open_check` raises `42501` on any attempt to create a `sourcing_request` against a closed job.
- **Candidate Blocking (RLS)**: `pol_cand_visibility_unblocked` calls `SECURITY DEFINER` helper `fn_is_blocked_by_candidate()` (`SET search_path = ''`) so blocked users or recruiters of blocked organisations see **0 rows**.
- **No Recruiter-Created Candidates (RBAC + Trigger)**: `role_recruiter` has no `INSERT` privilege on `profile.candidate_profile`, AND `trg_block_recruiter_candidate_insert` blocks and audit-logs any attempted bypass.

## 2. PII & Sensitive Data Handling by Module

| Module Group | Sensitive / Personal Elements | Protection Strategy |
|---|---|---|
| **Administration, Organisation & Gig** (`admin_security`, `organisation`, `gig_marketplace`) | `app_user.email`, `phone_e164`, `password_hash`, `mfa_secret_token`, `ip_address_hash`, `organisation_tax_identifier.identifier_value`, `gig_external_earning.total_reconciled_amount` | Argon2id salted hashing for passwords; TOTP secrets tokenised; IPs stored strictly as salted SHA-256 hashes; tax IDs encrypted at rest (TDE/envelope KMS) with pre-masked `masked_display` (`****1234`) exposed to standard queries; gig earnings restricted to account/admin roles. |
| **Licences, Sourcing & Subscriptions** (`licensing`, `sourcing`, `billing`) | `licence_key_token`, `session_token_hash`, `payment_order.gateway_reference_id`, `device_identifier`, `wallet_ledger_entry` | Opaque licence tokens; session tokens stored strictly as SHA-256 hashes; **zero raw card/bank numbers stored**; device IDs fingerprinted; wallet ledger strictly append-only (no UPDATE/DELETE). |
| **Notifications, Analytics & Shared Items** (`notifications`, `analytics`, `profile`) | `candidate_profile.date_of_birth`, `national_id_token`, `current_salary`, `expected_salary`, `resume_version.parsed_body_text`, `support_ticket.description_text` | Raw national IDs **never stored** (opaque token only); `analytics.dim_candidate` strips **all PII** (only experience band, city, country, completion band); notification bodies not persisted past transient delivery; audit payloads redacted. |

## 3. Threat Model & Applied Controls

| Threat | Impact | Control Implemented | Verified? |
|---|---|---|---|
| **T1: Cross-tenant recruiter data leak** | High | RLS on `job_requirement` via `recruiter_organisation_map` | YES (`[T01]`) |
| **T2: Unauthorized candidate creation by recruiter** | Medium | Missing `INSERT` grant + `trg_block_recruiter_candidate_insert` + audit log | YES (`[T02]`) |
| **T3: Consultant scraping closed jobs** | High | RLS `is_open_to_consultants = true` + `trg_sourcing_req_open_check` | YES (`[T03]`, `[T04]`) |
| **T4: Blocked employer/recruiter viewing candidate** | High | `block_list` enforced via RLS `fn_is_blocked_by_candidate()` | YES (`[T05]`) |
| **T5: Tampering with audit trail or financial ledger** | Critical | `fn_prevent_mutation()` triggers + revoked UPDATE/DELETE grants | YES (`[T06]`, `[T07]`) |
| **T6: Race-condition device-limit bypass at login** | Medium | `FOR UPDATE` row lock on `app_user` inside `sp_login_create_session` | YES (`[T10]`) |
| **T7: Double-charging wallet on retry** | High | Unique `idempotency_key` + `FOR UPDATE` wallet lock | YES (`[T11]`) |
| **T8: Overlapping gig assignments or subscription billing** | High | `btree_gist` `EXCLUDE USING gist` constraints | YES (`[T08]`, `[T09]`) |
| **T9: SQL injection / privilege escalation in `SECURITY DEFINER`** | Critical | All `SECURITY DEFINER` helpers declare `SET search_path = ''` and fully-qualified object names | YES (code audit) |
| **T10: Data retention / right-to-erasure violation** | High | `master_data.retention_policy` + soft-delete `deleted_at` + anonymisation path | Documented & schema-ready |
