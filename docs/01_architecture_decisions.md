# Architecture Decision Records (ADRs)

## ADR-001: Database Engine Selection — PostgreSQL 19.0
- **Decision**: Standardize on **PostgreSQL 19.0** (over MySQL 8.4).
- **Justification**:
  1. **Exclusion constraints (`btree_gist`)**: Natively enforces non-overlapping gig assignments (`gig_marketplace.gig_assignment`), non-overlapping subscription periods (`billing.subscription_period`), and non-overlapping effective-dated recruiter mappings (`organisation.recruiter_organisation_map`) inside the database engine.
  2. **Row-Level Security (RLS)**: Natively enforces recruiter company isolation, consultant openness, and candidate blocking at the storage/query-planner boundary rather than trusting application code alone.
  3. **Declarative Partitioning**: Native range partitioning for `job_application` (100M+ target), `notification_delivery`, and `audit_log` with partition pruning and instant drop-based archival.
  4. **Multilingual & Fuzzy Search**: Native UTF-8, `pg_trgm` GIN indexes for fuzzy multilingual candidate/job search, and JSONB indexing.
  5. **Strict Standards**: Native `timestamptz` (UTC), `bigint GENERATED ALWAYS AS IDENTITY`, transactional DDL, and `pgcrypto`.
- **Trade-off**: Partitioned tables require the partition key in PK/unique constraints (handled cleanly with composite PK `(id, applied_at)` and `recruitment.application_uniqueness_guard`).

## ADR-002: Gig Marketplace — Separate Subsystem (`gig_marketplace`)
- **Decision**: Model gig work as a dedicated subsystem (`gig_marketplace.*`) rather than overloading `recruitment.job_requirement` and `recruitment.job_application`.
- **Trade-offs Analysis**:
  - **Integrity (Win)**: Gig workers have distinct attributes (availability windows, hourly/daily charge rates, service offerings, favourite/blacklist per requester). Single-direction gig applications (no two-way bidding) and non-overlapping `tstzrange` assignment windows via GiST exclusion cannot be cleanly enforced on a shared permanent-job table without sparse nullable columns and complex conditional constraints.
  - **Integration Boundary (Win)**: Gig fulfilment happens externally; `gig_assignment` stores only the `external_handoff_ref` and reconciliation state, and `gig_external_earning` isolates externally-sourced estimated/reconciled/projected earnings.
  - **Reporting (Managed)**: Executive KPIs unify permanent/staffing hiring and gig demand in the `analytics` star schema (`fact_application` + `fact_gig_assignment` + `agg_daily_revenue`).
  - **Future Change (Win)**: Allows independent partitioning, pricing model evolution, and external fulfilment webhook changes without risking regression on the 100M-row core recruitment pipeline.

## ADR-003: Core vs. Secondary Workflows
- **Central (Transactional Hot Path)**: Candidate registration/profile, job requirement posting, partitioned applications & pipeline stages, gig requests/assignments, wallet/credits ledger, licences/device sessions, audit trail.
- **Secondary (Decoupled / Async Write Path)**: Community posts/reactions, FAQs, support tickets, referral events, social share events, and notification deliveries (partitioned separately to isolate write bursts from core hiring transactions).

## ADR-004: Out-of-Scope Sub-Roles Inside an Employer Organisation
- **Scope Note (per Section 3)**: This version does **not** split employer users into sub-roles (e.g., separate posting, interviewing, and pipeline roles).
- **Extension Path**: Add `organisation.organisation_member_role (organisation_id, app_user_id, role_id, scope_department, is_active)` referencing `admin_security.role_permission` with fine-grained permissions (`job.post`, `interview.schedule`, `offer.approve`), and update `stored_procedures.fn_is_recruiter_mapped_to_org` to accept an optional `p_permission_code` parameter. Zero changes needed to core `job_requirement` or `job_application` tables.

## ADR-005: Legacy Multi-System Unification & Duplicate Strategy
- Legacy migrations retain `source_system` and `legacy_source_id` on `candidate_profile` and `job_requirement`, plus `is_duplicate_flag` on `candidate_profile` so duplicates are surfaced cleanly via partial index `idx_candidate_profile_dup` and trigram matching rather than silently dropped.
