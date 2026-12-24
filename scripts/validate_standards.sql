-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- scripts/validate_standards.sql
-- Automated Section 5 Data Standards Compliance & Seed Validation Checks
-- ============================================================================

\echo '=== 1. TABLES IN PUBLIC SCHEMA (must be 0) ==='
SELECT count(*) AS public_table_count
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

\echo '=== 2. TOTAL BASE TABLES & PARTITIONS BY SCHEMA ==='
SELECT table_schema, count(*) AS table_count
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
  AND table_type IN ('BASE TABLE', 'PARTITIONED TABLE')
GROUP BY table_schema
ORDER BY table_schema;

\echo '=== 3. SINGULAR/SNAKE_CASE NAMING CHECK ==='
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
  AND table_type = 'BASE TABLE'
  AND table_name ~ '[^a-z0-9_]'
ORDER BY table_schema, table_name;

\echo '=== 4. PRIMARY KEY NAMING CHECK (non-id PKs, excl. dim_date.date_key) ==='
SELECT tc.table_schema, tc.table_name, kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
WHERE tc.constraint_type = 'PRIMARY KEY'
  AND tc.table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
  AND tc.table_name NOT LIKE '%\_p\_%' ESCAPE '\'
  AND kcu.column_name NOT IN ('id', 'applied_at', 'queued_at', 'occurred_at', 'date_key');

\echo '=== 5. SENSITIVE DATA TAG COVERAGE ==='
SELECT count(*) AS tagged_columns
FROM pg_catalog.pg_description d
JOIN pg_catalog.pg_class c ON c.oid = d.objoid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
WHERE d.objsubid > 0
  AND n.nspname NOT IN ('pg_catalog', 'information_schema', 'public')
  AND d.description LIKE 'Sensitivity:%';

\echo '=== 6. SEEDED ROW COUNTS (KEY TABLES) ==='
SELECT 'profile.candidate_profile' AS entity, count(*) FROM profile.candidate_profile
UNION ALL SELECT 'profile.candidate_profile (duplicates)', count(*) FROM profile.candidate_profile WHERE is_duplicate_flag = true
UNION ALL SELECT 'profile.candidate_skill', count(*) FROM profile.candidate_skill
UNION ALL SELECT 'recruitment.job_requirement', count(*) FROM recruitment.job_requirement
UNION ALL SELECT 'recruitment.job_application', count(*) FROM recruitment.job_application
UNION ALL SELECT 'gig_marketplace.gig_assignment', count(*) FROM gig_marketplace.gig_assignment
UNION ALL SELECT 'notifications.notification_delivery', count(*) FROM notifications.notification_delivery
UNION ALL SELECT 'analytics.fact_application', count(*) FROM analytics.fact_application
UNION ALL SELECT 'billing.wallet_ledger_entry', count(*) FROM billing.wallet_ledger_entry
ORDER BY entity;

\echo '=== 7. WALLET RECONCILIATION CHECK (variance must be 0 rows) ==='
SELECT count(*) AS mismatched_wallets
FROM reporting_views.vw_wallet_balance_check
WHERE variance_amount <> 0;

\echo '=== 8. MULTILINGUAL UTF-8 CHECK ==='
SELECT language_code, native_name FROM master_data.language ORDER BY id;
SELECT count(*) AS multilingual_candidates
FROM profile.candidate_profile
WHERE first_name ~ '[^\x00-\x7F]';

\echo '=== 9. PARTITION DISTRIBUTION CHECK ==='
SELECT tableoid::regclass AS partition_name, count(*) AS row_count
FROM recruitment.job_application
GROUP BY tableoid::regclass
ORDER BY partition_name;
