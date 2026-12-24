-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 00_extensions_and_schemas.sql
-- Purpose: Extensions, domain schemas, and base timestamp trigger function.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 11 Mandatory Module Schemas + Tier 3 + Support Schemas
-- Nothing resides in public.
CREATE SCHEMA IF NOT EXISTS master_data;
CREATE SCHEMA IF NOT EXISTS admin_security;
CREATE SCHEMA IF NOT EXISTS organisation;
CREATE SCHEMA IF NOT EXISTS profile;
CREATE SCHEMA IF NOT EXISTS recruitment;
CREATE SCHEMA IF NOT EXISTS gig_marketplace;
CREATE SCHEMA IF NOT EXISTS licensing;
CREATE SCHEMA IF NOT EXISTS sourcing;
CREATE SCHEMA IF NOT EXISTS billing;
CREATE SCHEMA IF NOT EXISTS notifications;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS tier3_optional;
CREATE SCHEMA IF NOT EXISTS stored_procedures;
CREATE SCHEMA IF NOT EXISTS reporting_views;

COMMENT ON SCHEMA master_data IS 'Phase 1 Common: Geography, currencies, languages, skills, reference lookups, UI translations, retention policies.';
COMMENT ON SCHEMA admin_security IS 'Phase 2A & 4: Users, credentials, RBAC, consent, blocking lists, append-only audit trail, system error logs.';
COMMENT ON SCHEMA organisation IS 'Phase 2B: Accounts, employers, clients, hierarchy, locations, tax IDs, verification, recruiter mapping.';
COMMENT ON SCHEMA profile IS 'Phase 1 Common: Candidate profiles, contacts, education, experience, skills, resumes, assessments, activity logs.';
COMMENT ON SCHEMA recruitment IS 'Phase 1 Common: Job requirements, questionnaires, partitioned applications, pipeline, interviews, offers.';
COMMENT ON SCHEMA gig_marketplace IS 'Phase 2C: Gig worker profiles, availability, requests, single-direction bids, non-overlap assignments, external earnings.';
COMMENT ON SCHEMA licensing IS 'Phase 3A: Licences, seat allocations, registered devices, active sessions, login attempts, revocations.';
COMMENT ON SCHEMA sourcing IS 'Phase 3B: Consultant profiles, sourcing requests, bulk outreach batches and recipients.';
COMMENT ON SCHEMA billing IS 'Phase 3C: Plans, entitlements, non-overlap subscriptions, payment orders, invoices, refunds, append-only wallet ledger.';
COMMENT ON SCHEMA notifications IS 'Phase 4: Preferences, job alerts, privacy, partitioned deliveries, community, support tickets, FAQs, referrals.';
COMMENT ON SCHEMA analytics IS 'Phase 4: Star schema dimensions (SCD Type 2 candidate), facts, aggregates, and materialized views.';
COMMENT ON SCHEMA tier3_optional IS 'Optional Stretch: Salary benchmarks, company ratings, trending snapshots, dashboard aggregates, feature flags.';
COMMENT ON SCHEMA stored_procedures IS 'Concurrency-safe transactional procedures and RLS helper functions.';
COMMENT ON SCHEMA reporting_views IS 'Operational and executive reporting views (prefixed vw_).';

-- Base audit updated_at trigger function
CREATE OR REPLACE FUNCTION master_data.fn_set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- Helper to enforce append-only tables (audit logs, ledgers, download/view history)
CREATE OR REPLACE FUNCTION admin_security.fn_prevent_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Table %.% is append-only; % operations are prohibited.',
        TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP
        USING ERRCODE = '55000';
END;
$$;
