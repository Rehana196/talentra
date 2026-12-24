# Talentra — Enterprise Job Search & Demand Management Database (PostgreSQL 19)

Complete end-to-end implementation of the **Northbridge Workforce Systems — Talentra: Database Design Hackathon** project docket.

## Highlights
- **Engine**: PostgreSQL 19.0 (with `btree_gist`, `pg_trgm`, `pgcrypto`)
- **Coverage**: All **11 mandatory modules** + **Tier 3 optional stretch module** + **13 schemas** + **~95 normalized tables** (with partitioned high-volume tables & SCD Type 2 analytics warehouse)
- **Standards Compliance**: Full Section 5 compliance (`snake_case`, singular nouns, `id` surrogate PKs, lookup-based enums, UTC `timestamptz`, E.164 phones, companion `currency_code`, audit columns, soft-delete, column-level sensitivity tags, multilingual UI translations)
- **Security & Enforcement**: Row-Level Security (RLS) for recruiter tenant isolation, consultant openness, candidate blocking, RBAC roles (`super_admin`, `admin`, `account_admin`, `guest`, `candidate`, `employer`, `recruiter`, `consultant`, `placement_officer`), append-only audit & ledger triggers, and concurrency-safe stored procedures
- **Data Generator & Validation**: Reproducible Python/SQL synthetic data generator (with multilingual names, intentional legacy duplicate candidates, overlapping gig-attempt tests, full pipeline distributions), standards validation suite, and RBAC/RLS security test suite
- **Performance & Benchmarks**: Fixed 12-query benchmark set with `EXPLAIN (ANALYZE, BUFFERS)`, before/after index justification per module, partition pruning proofs, measured `p50`/`p95`/`p99` latencies, backup/restore RTO measurement, and full-scale mathematical extrapolation to **10M candidates / 1M jobs / 100M applications**

## Directory Layout
```text
talentra_db/
├── README.md
├── docs/
│   ├── 00_legacy_dump_audit.md          # Audit of uploaded prototype PGDMP
│   ├── 01_architecture_decisions.md     # ADRs (DB choice, gig subsystem, partitioning, out-of-scope)
│   ├── 02_data_standards_compliance.md  # Section 5 compliance table & reserved keyword check
│   ├── 03_integration_boundaries.md     # All 9 external integration boundaries table
│   ├── 04_competitor_benchmark.md       # Naukri vs Monster vs LinkedIn vs Talentra
│   ├── 05_security_and_pii_design.md    # Threat model, PII handling, RLS & audit architecture
│   ├── 06_data_dictionary.md            # Auto-generated full column dictionary + sensitivity tags
│   ├── 07_performance_and_extrapolation.md # Measured benchmarks, index proof, 10M/100M projection
│   └── 08_gate2_signoff_report.md       # Milestone B1–B82 traceability & backup/restore RTO log
├── sql/
│   ├── 00_extensions_and_schemas.sql    # Extensions & 13 schemas
│   ├── 01_master_data.sql               # Phase 1: Lookups, geo, skills, multilingual UI, retention
│   ├── 02_admin_security.sql            # Phase 2A & 4: Users, creds, RBAC, consent, block, audit
│   ├── 03_organisation.sql              # Phase 2B: Accounts, org hierarchy, tax IDs, recruiter map
│   ├── 04_profile.sql                   # Phase 1: Candidate core, resumes, assessments, logs
│   ├── 05_recruitment.sql               # Phase 1: Job reqs, questionnaires, partitioned apps, offers
│   ├── 06_gig_marketplace.sql           # Phase 2C: Gig profiles, requests, non-overlap assignments
│   ├── 07_licensing.sql                 # Phase 3A: Licences, seats, devices, sessions, revocations
│   ├── 08_sourcing.sql                  # Phase 3B: Consultant profiles, sourcing, bulk outreach
│   ├── 09_billing.sql                   # Phase 3C: Plans, non-overlap subs, invoices, append-only wallet
│   ├── 10_notifications_community.sql   # Phase 4: Prefs, alerts, partitioned deliveries, tickets, FAQ
│   ├── 11_analytics_and_tier3.sql       # Phase 4 + Tier 3: Star schema, SCD2, MVs, feature flags
│   ├── 12_views_and_procedures.sql      # Reporting views & transactional stored procedures
│   ├── 13_security_rls_and_triggers.sql # RBAC roles, grants, RLS policies, append-only triggers
│   ├── 14_indexes.sql                   # Baseline & tuned indexes (with drop/create toggle)
│   ├── 99_legacy_migration_map.sql      # Migration SQL from prototype dump
│   └── queries/
│       ├── fixed_query_set.sql          # 12 core benchmark queries (functional + perf)
│       ├── module_validation_queries.sql # Module-by-module checks
│       └── security_access_tests.sql    # RBAC, RLS, blocking, overlap & append-only tests
├── scripts/
│   ├── run_local_pg.ps1                 # Helpers to manage local PG19 cluster
│   ├── seed_data.py                     # Reproducible synthetic data generator (--scale demo|laptop)
│   ├── validate_standards.py            # Automated Section 5 schema validator + data dictionary gen
│   ├── run_benchmarks.py                # Latency runner (p50/p95/p99), EXPLAIN plans, before/after idx
│   └── run_backup_restore.py            # pg_dump/pg_restore RTO timing & row-count verification
└── outputs/                             # Generated CSV/JSON/MD logs from live execution
```
