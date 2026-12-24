# Talentra Auto-Generated Data Dictionary

Generated directly from live **PostgreSQL 19.0** catalogs (`1323` columns across all non-partition logical tables).

Sensitivity classes follow Section 5 Rule 6: `Public`, `Internal`, `Personal`, `Sensitive`.


## `admin_security.app_user`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `email` | `character varying(254)` | NO | Sensitivity: Personal / Stored lowercase per Rule 3 |
| `phone_e164` | `character varying(20)` | YES | Sensitivity: Personal / E.164 format with separate country FK |
| `phone_country_id` | `bigint` | YES | Sensitivity: Personal |
| `full_name` | `character varying(150)` | NO | Sensitivity: Personal / UTF-8 up to 150 chars, script-agnostic |
| `preferred_language_id` | `bigint` | NO | Sensitivity: Internal |
| `account_status_id` | `bigint` | NO | Sensitivity: Internal |
| `is_email_verified` | `boolean` | NO | Sensitivity: Personal |
| `is_phone_verified` | `boolean` | NO | Sensitivity: Personal |
| `last_login_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `source_timezone` | `character varying(64)` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.audit_log`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `occurred_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `actor_user_id` | `bigint` | YES | Sensitivity: Internal |
| `actor_role_code` | `character varying(50)` | YES | Sensitivity: Internal |
| `action_code` | `character varying(80)` | NO | Sensitivity: Internal |
| `target_schema` | `character varying(64)` | NO | Sensitivity: Internal |
| `target_table` | `character varying(64)` | NO | Sensitivity: Internal |
| `target_record_id` | `bigint` | YES | Sensitivity: Internal |
| `outcome_code` | `character varying(30)` | NO | Sensitivity: Internal |
| `request_id` | `uuid` | YES | Sensitivity: Internal |
| `ip_address_hash` | `character varying(64)` | YES | Sensitivity: Personal |
| `detail_payload` | `jsonb` | YES | Sensitivity: Sensitive / Must contain redacted/tokenised metadata only |

## `admin_security.block_list`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `blocker_user_id` | `bigint` | NO | Sensitivity: Internal |
| `blocked_user_id` | `bigint` | YES | Sensitivity: Internal |
| `blocked_organisation_id` | `bigint` | YES | Sensitivity: Internal |
| `block_scope_id` | `bigint` | NO | Sensitivity: Internal |
| `reason_text` | `character varying(500)` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `blocked_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `unblocked_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.consent_record`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `consent_type_id` | `bigint` | NO | Sensitivity: Internal |
| `policy_version` | `character varying(30)` | NO | Sensitivity: Internal |
| `is_granted` | `boolean` | NO | Sensitivity: Internal |
| `source_channel` | `character varying(50)` | NO | Sensitivity: Internal |
| `ip_address_hash` | `character varying(64)` | YES | Sensitivity: Personal / SHA-256 salted hash of client IP |
| `recorded_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `withdrawn_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.permission`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `permission_code` | `character varying(100)` | NO | Sensitivity: Internal |
| `module_name` | `character varying(80)` | NO | Sensitivity: Internal |
| `description` | `character varying(300)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.role`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `role_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `description` | `character varying(300)` | YES | Sensitivity: Internal |
| `is_system_role` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.role_permission`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `role_id` | `bigint` | NO | Sensitivity: Internal |
| `permission_id` | `bigint` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.system_error_log`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `occurred_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `severity_code` | `character varying(20)` | NO | Sensitivity: Internal |
| `module_name` | `character varying(80)` | NO | Sensitivity: Internal |
| `error_code` | `character varying(50)` | YES | Sensitivity: Internal |
| `error_message` | `character varying(2000)` | NO | Sensitivity: Internal |
| `stack_context` | `jsonb` | YES | Sensitivity: Internal |
| `actor_user_id` | `bigint` | YES | Sensitivity: Internal |
| `request_id` | `uuid` | YES | Sensitivity: Internal |

## `admin_security.user_credential`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `credential_type_id` | `bigint` | NO | Sensitivity: Internal |
| `password_hash` | `character varying(255)` | NO | Sensitivity: Sensitive / Argon2id/bcrypt salted hash, never plaintext |
| `hash_algorithm` | `character varying(30)` | NO | Sensitivity: Internal |
| `mfa_secret_token` | `character varying(255)` | YES | Sensitivity: Sensitive / Encrypted/tokenised TOTP reference |
| `is_mfa_enabled` | `boolean` | NO | Sensitivity: Internal |
| `password_changed_at` | `timestamp with time zone` | NO | Sensitivity: Sensitive |
| `failed_attempt_count` | `smallint` | NO | Sensitivity: Internal |
| `locked_until` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `admin_security.user_role`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `role_id` | `bigint` | NO | Sensitivity: Internal |
| `granted_by_user_id` | `bigint` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `effective_from` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `effective_until` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `analytics.agg_daily_funnel`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `dim_job_category_id` | `bigint` | YES | Sensitivity: Internal |
| `applied_count` | `bigint` | NO | Sensitivity: Internal |
| `shortlisted_count` | `bigint` | NO | Sensitivity: Internal |
| `interviewed_count` | `bigint` | NO | Sensitivity: Internal |
| `offered_count` | `bigint` | NO | Sensitivity: Internal |
| `joined_count` | `bigint` | NO | Sensitivity: Internal |
| `rejected_count` | `bigint` | NO | Sensitivity: Internal |
| `refreshed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `analytics.agg_daily_revenue`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `currency_code` | `character(3)` | NO | Sensitivity: Internal |
| `recharge_total` | `numeric` | NO | Sensitivity: Internal |
| `credit_spend_total` | `numeric` | NO | Sensitivity: Internal |
| `gig_reconciled_total` | `numeric` | NO | Sensitivity: Internal |
| `refreshed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `analytics.dim_candidate`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `experience_band` | `character varying(30)` | NO | Sensitivity: Internal |
| `city_name` | `character varying(100)` | YES | Sensitivity: Internal |
| `country_code` | `character(2)` | YES | Sensitivity: Internal |
| `completion_band` | `character varying(30)` | NO | Sensitivity: Internal |
| `is_duplicate_flag` | `boolean` | NO | Sensitivity: Internal |
| `valid_from` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `valid_to` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `is_current` | `boolean` | NO | Sensitivity: Internal |

## `analytics.dim_date`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `calendar_date` | `date` | NO | Sensitivity: Internal |
| `year_num` | `smallint` | NO | Sensitivity: Internal |
| `quarter_num` | `smallint` | NO | Sensitivity: Internal |
| `month_num` | `smallint` | NO | Sensitivity: Internal |
| `month_name` | `character varying(20)` | NO | Sensitivity: Internal |
| `week_of_year` | `smallint` | NO | Sensitivity: Internal |
| `day_of_week` | `smallint` | NO | Sensitivity: Internal |
| `is_weekend` | `boolean` | NO | Sensitivity: Internal |

## `analytics.dim_job_category`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_category_id` | `bigint` | NO | Sensitivity: Internal |
| `job_category_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `is_primary_revenue` | `boolean` | NO | Sensitivity: Internal |

## `analytics.dim_location`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `city_id` | `bigint` | NO | Sensitivity: Internal |
| `city_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `state_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `country_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `country_code` | `character(2)` | NO | Sensitivity: Internal |

## `analytics.dim_organisation`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `organisation_name` | `character varying(255)` | NO | Sensitivity: Internal |
| `org_type_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `industry_name` | `character varying(150)` | YES | Sensitivity: Internal |
| `verification_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `effective_from` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `effective_to` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `is_current` | `boolean` | NO | Sensitivity: Internal |

## `analytics.fact_application`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_application_id` | `bigint` | NO | Sensitivity: Internal |
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `dim_candidate_id` | `bigint` | YES | Sensitivity: Internal |
| `dim_organisation_id` | `bigint` | YES | Sensitivity: Internal |
| `dim_job_category_id` | `bigint` | YES | Sensitivity: Internal |
| `dim_location_id` | `bigint` | YES | Sensitivity: Internal |
| `stage_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `application_status_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `time_to_shortlist_hours` | `numeric` | YES | Sensitivity: Internal |
| `time_to_offer_days` | `numeric` | YES | Sensitivity: Internal |
| `is_hired` | `boolean` | NO | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `analytics.fact_gig_assignment`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_assignment_id` | `bigint` | NO | Sensitivity: Internal |
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `dim_organisation_id` | `bigint` | YES | Sensitivity: Internal |
| `estimated_amount` | `numeric` | NO | Sensitivity: Internal |
| `reconciled_amount` | `numeric` | NO | Sensitivity: Internal |
| `projected_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_code` | `character(3)` | NO | Sensitivity: Internal |
| `rating_score` | `numeric` | YES | Sensitivity: Internal |
| `duration_hours` | `numeric` | YES | Sensitivity: Internal |

## `analytics.fact_wallet_transaction`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `wallet_ledger_entry_id` | `bigint` | NO | Sensitivity: Internal |
| `date_key` | `integer` | NO | Sensitivity: Internal |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `entry_type_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `amount_signed` | `numeric` | NO | Sensitivity: Internal |
| `currency_code` | `character(3)` | NO | Sensitivity: Internal |
| `recorded_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `billing.invoice`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `payment_order_id` | `bigint` | NO | Sensitivity: Internal |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `invoice_number` | `character varying(80)` | NO | Sensitivity: Internal |
| `invoice_date` | `date` | NO | Sensitivity: Internal |
| `due_date` | `date` | YES | Sensitivity: Internal |
| `subtotal_amount` | `numeric` | NO | Sensitivity: Internal |
| `tax_amount` | `numeric` | NO | Sensitivity: Sensitive |
| `total_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `invoice_status_id` | `bigint` | NO | Sensitivity: Internal |
| `storage_path` | `character varying(500)` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.payment_order`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `subscription_period_id` | `bigint` | YES | Sensitivity: Internal |
| `order_number` | `character varying(80)` | NO | Sensitivity: Internal |
| `gateway_name` | `character varying(60)` | NO | Sensitivity: Internal |
| `gateway_reference_id` | `character varying(150)` | YES | Sensitivity: Sensitive / Tokenised external payment reference |
| `idempotency_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `order_purpose_id` | `bigint` | NO | Sensitivity: Internal |
| `gross_amount` | `numeric` | NO | Sensitivity: Internal |
| `tax_amount` | `numeric` | NO | Sensitivity: Sensitive |
| `net_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `payment_status_id` | `bigint` | NO | Sensitivity: Internal |
| `paid_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.payment_refund`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `payment_order_id` | `bigint` | NO | Sensitivity: Internal |
| `refund_reference` | `character varying(120)` | NO | Sensitivity: Internal |
| `idempotency_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `refund_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `refund_status_id` | `bigint` | NO | Sensitivity: Internal |
| `reason_text` | `character varying(500)` | NO | Sensitivity: Internal |
| `refunded_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.plan`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `plan_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `billing_cycle_id` | `bigint` | NO | Sensitivity: Internal |
| `price_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `default_max_users` | `integer` | NO | Sensitivity: Internal |
| `default_max_devices` | `integer` | NO | Sensitivity: Internal |
| `included_credits` | `numeric` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.plan_entitlement`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `plan_id` | `bigint` | NO | Sensitivity: Internal |
| `entitlement_code` | `character varying(80)` | NO | Sensitivity: Internal |
| `limit_value` | `numeric` | YES | Sensitivity: Internal |
| `is_unlimited` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.profile_download_history`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `actor_user_id` | `bigint` | NO | Sensitivity: Internal |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `wallet_ledger_entry_id` | `bigint` | YES | Sensitivity: Internal |
| `credits_deducted` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | YES | Sensitivity: Internal |
| `download_format` | `character varying(20)` | NO | Sensitivity: Internal |
| `downloaded_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `billing.subscription_period`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `licence_id` | `bigint` | NO | Sensitivity: Internal |
| `plan_id` | `bigint` | NO | Sensitivity: Internal |
| `subscription_status_id` | `bigint` | NO | Sensitivity: Internal |
| `start_date` | `date` | NO | Sensitivity: Internal |
| `end_date` | `date` | NO | Sensitivity: Internal |
| `auto_renew` | `boolean` | NO | Sensitivity: Internal |
| `cancelled_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `is_enforced_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.wallet`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `cached_balance` | `numeric` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `billing.wallet_ledger_entry`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `wallet_id` | `bigint` | NO | Sensitivity: Internal |
| `entry_type_id` | `bigint` | NO | Sensitivity: Internal |
| `amount_signed` | `numeric` | NO | Sensitivity: Internal |
| `balance_after` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `reference_entity` | `character varying(80)` | YES | Sensitivity: Internal |
| `reference_id` | `bigint` | YES | Sensitivity: Internal |
| `reverses_entry_id` | `bigint` | YES | Sensitivity: Internal |
| `idempotency_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `description` | `character varying(500)` | NO | Sensitivity: Internal |
| `actor_user_id` | `bigint` | YES | Sensitivity: Internal |
| `recorded_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `gig_marketplace.gig_application`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_request_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `application_status_id` | `bigint` | NO | Sensitivity: Internal |
| `worker_note` | `character varying(1000)` | YES | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `decided_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `decided_by_user_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_assignment`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_request_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_application_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `assignment_start` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `assignment_end` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `external_handoff_ref` | `character varying(150)` | NO | Sensitivity: Internal |
| `external_system_name` | `character varying(80)` | NO | Sensitivity: Internal |
| `reconcile_status_id` | `bigint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `handed_off_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `last_reconciled_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_external_earning`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_assignment_id` | `bigint` | NO | Sensitivity: Internal |
| `idempotency_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `estimated_amount` | `numeric` | NO | Sensitivity: Internal |
| `total_reconciled_amount` | `numeric` | NO | Sensitivity: Sensitive / Sourced from external fulfilment system |
| `projected_amount` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `external_snapshot_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `reconciled_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_rating`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_assignment_id` | `bigint` | NO | Sensitivity: Internal |
| `rater_user_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `rating_score` | `numeric` | NO | Sensitivity: Internal |
| `review_comment` | `character varying(1500)` | YES | Sensitivity: Internal |
| `rated_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_request`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `requester_user_id` | `bigint` | NO | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `work_mode_id` | `bigint` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_title` | `character varying(200)` | NO | Sensitivity: Internal |
| `gig_description` | `text` | NO | Sensitivity: Internal |
| `window_start` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `window_end` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `pricing_model_id` | `bigint` | NO | Sensitivity: Internal |
| `defined_price` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `workers_needed` | `integer` | NO | Sensitivity: Internal |
| `gig_status_id` | `bigint` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_worker_availability`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `window_start` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `window_end` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `availability_type_id` | `bigint` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_worker_list`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `list_type_id` | `bigint` | NO | Sensitivity: Internal |
| `reason_text` | `character varying(500)` | YES | Sensitivity: Internal |
| `added_by_user_id` | `bigint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_worker_profile`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `display_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `headline` | `character varying(250)` | YES | Sensitivity: Internal |
| `bio_text` | `character varying(2000)` | YES | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `hourly_rate` | `numeric` | YES | Sensitivity: Internal |
| `daily_rate` | `numeric` | YES | Sensitivity: Internal |
| `rate_currency_id` | `bigint` | YES | Sensitivity: Internal |
| `average_rating` | `numeric` | NO | Sensitivity: Internal |
| `completed_gigs_count` | `integer` | NO | Sensitivity: Internal |
| `is_available` | `boolean` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `gig_marketplace.gig_worker_service`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `gig_worker_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `skill_id` | `bigint` | NO | Sensitivity: Internal |
| `service_title` | `character varying(200)` | NO | Sensitivity: Internal |
| `service_rate` | `numeric` | NO | Sensitivity: Internal |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `rate_unit_id` | `bigint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `licensing.licence`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `licence_key_token` | `character varying(120)` | NO | Sensitivity: Sensitive / Tokenised licence identifier |
| `max_users` | `integer` | NO | Sensitivity: Internal |
| `max_devices_per_user` | `integer` | NO | Sensitivity: Internal |
| `licence_status_id` | `bigint` | NO | Sensitivity: Internal |
| `issued_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `expires_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `licensing.login_attempt`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | YES | Sensitivity: Internal |
| `attempted_email` | `character varying(254)` | NO | Sensitivity: Personal |
| `device_identifier` | `character varying(200)` | YES | Sensitivity: Internal |
| `outcome_code` | `character varying(40)` | NO | Sensitivity: Internal |
| `failure_reason` | `character varying(200)` | YES | Sensitivity: Internal |
| `ip_address_hash` | `character varying(64)` | YES | Sensitivity: Personal |
| `attempted_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `licensing.registered_device`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `device_identifier` | `character varying(200)` | NO | Sensitivity: Internal / Hashed/fingerprinted device identifier |
| `device_name` | `character varying(150)` | YES | Sensitivity: Internal |
| `platform_name` | `character varying(60)` | YES | Sensitivity: Internal |
| `is_trusted` | `boolean` | NO | Sensitivity: Internal |
| `is_revoked` | `boolean` | NO | Sensitivity: Internal |
| `first_seen_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `last_seen_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `revoked_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `licensing.revocation_event`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `target_type_code` | `character varying(30)` | NO | Sensitivity: Internal |
| `target_record_id` | `bigint` | NO | Sensitivity: Internal |
| `revoked_by_user_id` | `bigint` | NO | Sensitivity: Internal |
| `reason_text` | `character varying(500)` | NO | Sensitivity: Internal |
| `revoked_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `licensing.seat_allocation`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `licence_id` | `bigint` | NO | Sensitivity: Internal |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `seat_status_id` | `bigint` | NO | Sensitivity: Internal |
| `allocated_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `revoked_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `licensing.user_session`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `licence_id` | `bigint` | YES | Sensitivity: Internal |
| `registered_device_id` | `bigint` | NO | Sensitivity: Internal |
| `session_token_hash` | `character varying(128)` | NO | Sensitivity: Sensitive / SHA-256 hash of opaque session token |
| `session_status_id` | `bigint` | NO | Sensitivity: Internal |
| `started_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `last_activity_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `expires_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `ended_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `ip_address_hash` | `character varying(64)` | YES | Sensitivity: Personal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.city`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `state_id` | `bigint` | NO | Sensitivity: Internal |
| `city_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `latitude` | `numeric` | YES | Sensitivity: Public / Coordinates precision numeric(9,6) WGS84 |
| `longitude` | `numeric` | YES | Sensitivity: Public / Coordinates precision numeric(9,6) WGS84 |
| `coord_source` | `character varying(50)` | YES | Sensitivity: Internal |
| `timezone_name` | `character varying(64)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.country`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `country_code` | `character(2)` | NO | Sensitivity: Public / ISO 3166-1 alpha-2 |
| `country_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `dial_code` | `character varying(8)` | NO | Sensitivity: Internal |
| `default_currency_id` | `bigint` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.currency`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `currency_code` | `character(3)` | NO | Sensitivity: Public / ISO 4217 alpha-3 |
| `currency_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `currency_symbol` | `character varying(10)` | YES | Sensitivity: Internal |
| `minor_unit` | `smallint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.employment_type`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `employment_type_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.enum_type`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `enum_type_code` | `character varying(80)` | NO | Sensitivity: Internal |
| `description` | `character varying(300)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.enum_value`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `enum_type_id` | `bigint` | NO | Sensitivity: Internal |
| `enum_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.enum_value_translation`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `enum_value_id` | `bigint` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `display_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.industry`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `industry_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `industry_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.job_category`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_category_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `is_primary_revenue` | `boolean` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.job_role`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `industry_id` | `bigint` | YES | Sensitivity: Internal |
| `job_role_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `job_role_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.language`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `language_code` | `character varying(10)` | NO | Sensitivity: Internal |
| `language_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `native_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `is_rtl` | `boolean` | NO | Sensitivity: Internal |
| `is_default` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.qualification`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `qualification_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `qualification_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `education_level` | `character varying(60)` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.recruitment_stage`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `stage_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `stage_order` | `integer` | NO | Sensitivity: Internal |
| `is_terminal` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.retention_policy`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `schema_name` | `character varying(64)` | NO | Sensitivity: Internal |
| `table_name` | `character varying(64)` | NO | Sensitivity: Internal |
| `delete_mode` | `character varying(20)` | NO | Sensitivity: Internal |
| `inactivity_retain_days` | `integer` | YES | Sensitivity: Internal |
| `deletion_request_days` | `integer` | YES | Sensitivity: Internal |
| `legal_basis` | `character varying(250)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.skill`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `skill_name` | `character varying(100)` | NO | Sensitivity: Public / Standardized skill taxonomy term |
| `skill_category` | `character varying(100)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.state`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `country_id` | `bigint` | NO | Sensitivity: Internal |
| `state_code` | `character varying(20)` | YES | Sensitivity: Internal |
| `state_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.ui_label`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `module_name` | `character varying(80)` | NO | Sensitivity: Internal |
| `description` | `character varying(300)` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.ui_translation`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `ui_label_id` | `bigint` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `translated_text` | `character varying(1000)` | NO | Sensitivity: Public / Localized UI string |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `master_data.work_mode`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `work_mode_code` | `character varying(50)` | NO | Sensitivity: Internal |
| `label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.community_post`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `author_user_id` | `bigint` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `post_title` | `character varying(200)` | NO | Sensitivity: Internal |
| `post_body` | `text` | NO | Sensitivity: Public / Unbounded text justified for user-authored forum posts |
| `post_status_id` | `bigint` | NO | Sensitivity: Internal |
| `reaction_count` | `integer` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.community_reaction`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `community_post_id` | `bigint` | NO | Sensitivity: Internal |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `reaction_type_id` | `bigint` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.faq`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `faq_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `category_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `question_text` | `character varying(500)` | NO | Sensitivity: Internal |
| `answer_text` | `text` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `is_published` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.job_alert_preference`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `alert_name` | `character varying(120)` | NO | Sensitivity: Internal |
| `keywords` | `character varying(300)` | YES | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `job_category_id` | `bigint` | YES | Sensitivity: Internal |
| `frequency_id` | `bigint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `last_sent_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.notification`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `recipient_user_id` | `bigint` | NO | Sensitivity: Internal |
| `event_category_id` | `bigint` | NO | Sensitivity: Internal |
| `title_label_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `payload_json` | `jsonb` | NO | Sensitivity: Internal |
| `is_read` | `boolean` | NO | Sensitivity: Internal |
| `read_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.notification_delivery`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `notification_id` | `bigint` | NO | Sensitivity: Internal |
| `channel_type_id` | `bigint` | NO | Sensitivity: Internal |
| `provider_name` | `character varying(80)` | NO | Sensitivity: Internal |
| `external_message_ref` | `character varying(150)` | YES | Sensitivity: Internal |
| `delivery_status_id` | `bigint` | NO | Sensitivity: Internal |
| `error_code` | `character varying(60)` | YES | Sensitivity: Internal |
| `attempt_count` | `smallint` | NO | Sensitivity: Internal |
| `queued_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `sent_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `delivered_at` | `timestamp with time zone` | YES | Sensitivity: Internal |

## `notifications.referral_event`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `referral_tracking_id` | `bigint` | NO | Sensitivity: Internal |
| `event_type_id` | `bigint` | NO | Sensitivity: Internal |
| `reward_credits` | `numeric` | NO | Sensitivity: Internal |
| `occurred_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `notifications.social_share_event`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | YES | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | YES | Sensitivity: Internal |
| `platform_name` | `character varying(60)` | NO | Sensitivity: Internal |
| `outbound_url` | `character varying(500)` | NO | Sensitivity: Internal |
| `shared_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `notifications.support_ticket`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `reporter_user_id` | `bigint` | NO | Sensitivity: Internal |
| `assigned_to_user_id` | `bigint` | YES | Sensitivity: Internal |
| `ticket_number` | `character varying(40)` | NO | Sensitivity: Internal |
| `category_id` | `bigint` | NO | Sensitivity: Internal |
| `priority_id` | `bigint` | NO | Sensitivity: Internal |
| `ticket_status_id` | `bigint` | NO | Sensitivity: Internal |
| `subject_text` | `character varying(200)` | NO | Sensitivity: Internal |
| `description_text` | `text` | NO | Sensitivity: Personal / May contain user issue context; unbounded justified |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `resolved_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.user_notification_preference`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `channel_type_id` | `bigint` | NO | Sensitivity: Internal |
| `event_category_id` | `bigint` | NO | Sensitivity: Internal |
| `is_enabled` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `notifications.user_privacy_setting`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `profile_visibility_id` | `bigint` | NO | Sensitivity: Internal |
| `show_salary_expectation` | `boolean` | NO | Sensitivity: Sensitive |
| `allow_recruiter_outreach` | `boolean` | NO | Sensitivity: Internal |
| `allow_consultant_view` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.account`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_name` | `character varying(200)` | NO | Sensitivity: Internal |
| `account_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `account_status_id` | `bigint` | NO | Sensitivity: Internal |
| `billing_email` | `character varying(254)` | NO | Sensitivity: Internal / Lowercase billing contact |
| `primary_currency_id` | `bigint` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.account_administrator`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `is_primary` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `assigned_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.organisation`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `account_id` | `bigint` | NO | Sensitivity: Internal |
| `parent_organisation_id` | `bigint` | YES | Sensitivity: Internal |
| `organisation_name` | `character varying(255)` | NO | Sensitivity: Internal |
| `legal_name` | `character varying(255)` | YES | Sensitivity: Internal |
| `org_type_id` | `bigint` | NO | Sensitivity: Internal |
| `industry_id` | `bigint` | YES | Sensitivity: Internal |
| `verification_status_id` | `bigint` | NO | Sensitivity: Internal |
| `org_status_id` | `bigint` | NO | Sensitivity: Internal |
| `website_url` | `character varying(500)` | YES | Sensitivity: Internal |
| `company_size_band_id` | `bigint` | YES | Sensitivity: Internal |
| `founded_year` | `smallint` | YES | Sensitivity: Internal |
| `company_description` | `text` | YES | Sensitivity: Public / Unbounded text justified for company overview |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.organisation_location`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `city_id` | `bigint` | NO | Sensitivity: Internal |
| `location_label` | `character varying(100)` | NO | Sensitivity: Internal |
| `address_line_1` | `character varying(255)` | NO | Sensitivity: Personal |
| `address_line_2` | `character varying(255)` | YES | Sensitivity: Personal |
| `postal_code` | `character varying(20)` | YES | Sensitivity: Internal |
| `latitude` | `numeric` | YES | Sensitivity: Internal |
| `longitude` | `numeric` | YES | Sensitivity: Internal |
| `coord_source` | `character varying(50)` | YES | Sensitivity: Internal |
| `is_headquarters` | `boolean` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.organisation_tax_identifier`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `country_id` | `bigint` | NO | Sensitivity: Internal |
| `identifier_type_id` | `bigint` | NO | Sensitivity: Internal |
| `identifier_value` | `character varying(100)` | NO | Sensitivity: Sensitive / GST/CIN/EIN/PAN tax ID; encrypted at rest / masked on read |
| `masked_display` | `character varying(40)` | NO | Sensitivity: Internal / Masked display string (e.g. ****1234) |
| `is_primary` | `boolean` | NO | Sensitivity: Internal |
| `verified_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.organisation_verification`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `provider_name` | `character varying(100)` | NO | Sensitivity: Internal |
| `external_reference_id` | `character varying(150)` | YES | Sensitivity: Internal |
| `idempotency_key` | `character varying(150)` | NO | Sensitivity: Internal |
| `verification_status_id` | `bigint` | NO | Sensitivity: Internal |
| `verified_by_user_id` | `bigint` | YES | Sensitivity: Internal |
| `outcome_summary` | `character varying(500)` | YES | Sensitivity: Internal |
| `submitted_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `decided_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `organisation.recruiter_organisation_map`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `recruiter_user_id` | `bigint` | NO | Sensitivity: Internal |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `effective_from` | `date` | NO | Sensitivity: Internal |
| `effective_to` | `date` | YES | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.assessment`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `assessment_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `title` | `character varying(200)` | NO | Sensitivity: Internal |
| `skill_id` | `bigint` | YES | Sensitivity: Internal |
| `max_score` | `numeric` | NO | Sensitivity: Internal |
| `pass_score` | `numeric` | NO | Sensitivity: Internal |
| `duration_minutes` | `integer` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_activity_log`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `activity_type_id` | `bigint` | NO | Sensitivity: Internal |
| `reference_entity` | `character varying(80)` | YES | Sensitivity: Internal |
| `reference_id` | `bigint` | YES | Sensitivity: Internal |
| `occurred_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `profile.candidate_assessment`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `assessment_id` | `bigint` | NO | Sensitivity: Internal |
| `score_obtained` | `numeric` | NO | Sensitivity: Internal |
| `percentage_score` | `numeric` | NO | Sensitivity: Internal |
| `is_passed` | `boolean` | NO | Sensitivity: Internal |
| `attempted_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_contact`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `contact_type_id` | `bigint` | NO | Sensitivity: Internal |
| `contact_value` | `character varying(254)` | NO | Sensitivity: Personal / Secondary email/phone/messaging handle |
| `country_id` | `bigint` | YES | Sensitivity: Internal |
| `is_primary` | `boolean` | NO | Sensitivity: Internal |
| `is_verified` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_education`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `qualification_id` | `bigint` | YES | Sensitivity: Internal |
| `institution_name` | `character varying(255)` | NO | Sensitivity: Internal |
| `degree_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `specialization` | `character varying(150)` | YES | Sensitivity: Internal |
| `start_date` | `date` | YES | Sensitivity: Internal |
| `end_date` | `date` | YES | Sensitivity: Internal |
| `is_current` | `boolean` | NO | Sensitivity: Internal |
| `grade_text` | `character varying(50)` | YES | Sensitivity: Internal |
| `language_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_experience`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `employment_type_id` | `bigint` | YES | Sensitivity: Internal |
| `company_name` | `character varying(255)` | NO | Sensitivity: Internal |
| `job_title` | `character varying(150)` | NO | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `start_date` | `date` | YES | Sensitivity: Internal |
| `end_date` | `date` | YES | Sensitivity: Internal |
| `is_current` | `boolean` | NO | Sensitivity: Internal |
| `description_text` | `character varying(4000)` | YES | Sensitivity: Internal |
| `language_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_language`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `proficiency_level_id` | `bigint` | NO | Sensitivity: Internal |
| `can_read` | `boolean` | NO | Sensitivity: Internal |
| `can_write` | `boolean` | NO | Sensitivity: Internal |
| `can_speak` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_profile`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | YES | Sensitivity: Internal |
| `first_name` | `character varying(150)` | NO | Sensitivity: Personal |
| `last_name` | `character varying(150)` | YES | Sensitivity: Personal |
| `email` | `character varying(254)` | NO | Sensitivity: Personal / Primary lowercase email |
| `phone_e164` | `character varying(20)` | YES | Sensitivity: Personal / E.164 phone |
| `phone_country_id` | `bigint` | YES | Sensitivity: Personal |
| `date_of_birth` | `date` | YES | Sensitivity: Personal / Restricted birth date |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `preferred_language_id` | `bigint` | NO | Sensitivity: Internal |
| `headline` | `character varying(250)` | YES | Sensitivity: Internal |
| `professional_summary` | `text` | YES | Sensitivity: Internal |
| `total_experience_years` | `numeric` | YES | Sensitivity: Internal |
| `current_salary` | `numeric` | YES | Sensitivity: Personal / Distinguishes undisclosed vs zero via salary_disclosure_id |
| `expected_salary` | `numeric` | YES | Sensitivity: Sensitive |
| `salary_currency_id` | `bigint` | YES | Sensitivity: Sensitive |
| `salary_disclosure_id` | `bigint` | NO | Sensitivity: Sensitive |
| `notice_period_days` | `smallint` | YES | Sensitivity: Internal |
| `availability_status_id` | `bigint` | YES | Sensitivity: Internal |
| `national_id_token` | `character varying(150)` | YES | Sensitivity: Sensitive / Verification token only; raw national ID never stored |
| `linkedin_url` | `character varying(500)` | YES | Sensitivity: Internal |
| `github_url` | `character varying(500)` | YES | Sensitivity: Internal |
| `source_system` | `character varying(60)` | NO | Sensitivity: Internal |
| `legacy_source_id` | `character varying(100)` | YES | Sensitivity: Internal |
| `is_duplicate_flag` | `boolean` | NO | Sensitivity: Internal |
| `profile_completion_pct` | `numeric` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_project`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `project_title` | `character varying(255)` | NO | Sensitivity: Internal |
| `role_title` | `character varying(150)` | YES | Sensitivity: Internal |
| `project_description` | `character varying(4000)` | YES | Sensitivity: Internal |
| `outcome_summary` | `character varying(1000)` | YES | Sensitivity: Internal |
| `technologies_used` | `character varying(1000)` | YES | Sensitivity: Internal |
| `project_url` | `character varying(500)` | YES | Sensitivity: Internal |
| `start_date` | `date` | YES | Sensitivity: Internal |
| `end_date` | `date` | YES | Sensitivity: Internal |
| `language_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.candidate_skill`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `skill_id` | `bigint` | NO | Sensitivity: Internal |
| `proficiency_level_id` | `bigint` | NO | Sensitivity: Internal |
| `years_of_experience` | `numeric` | YES | Sensitivity: Internal |
| `is_primary` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.course_enrolment`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `course_provider` | `character varying(120)` | NO | Sensitivity: Internal |
| `course_title` | `character varying(250)` | NO | Sensitivity: Internal |
| `skill_id` | `bigint` | YES | Sensitivity: Internal |
| `enrolment_status_id` | `bigint` | NO | Sensitivity: Internal |
| `progress_pct` | `numeric` | NO | Sensitivity: Internal |
| `enrolled_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `completed_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.profile_completion_score`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `total_score_pct` | `numeric` | NO | Sensitivity: Internal |
| `has_summary` | `boolean` | NO | Sensitivity: Internal |
| `has_education` | `boolean` | NO | Sensitivity: Internal |
| `has_experience` | `boolean` | NO | Sensitivity: Internal |
| `has_skills` | `boolean` | NO | Sensitivity: Internal |
| `has_resume` | `boolean` | NO | Sensitivity: Internal |
| `calculated_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.profile_view_history`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `viewer_user_id` | `bigint` | NO | Sensitivity: Internal |
| `viewer_organisation_id` | `bigint` | YES | Sensitivity: Internal |
| `view_source` | `character varying(60)` | NO | Sensitivity: Internal |
| `viewed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `profile.referral_tracking`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `referrer_user_id` | `bigint` | NO | Sensitivity: Internal |
| `referred_email` | `character varying(254)` | NO | Sensitivity: Personal |
| `referred_candidate_id` | `bigint` | YES | Sensitivity: Internal |
| `referral_code` | `character varying(40)` | NO | Sensitivity: Internal |
| `referral_status_id` | `bigint` | NO | Sensitivity: Internal |
| `referred_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `converted_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.resume_template`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `template_code` | `character varying(60)` | NO | Sensitivity: Internal |
| `template_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `category_label` | `character varying(80)` | NO | Sensitivity: Internal |
| `preview_url` | `character varying(500)` | YES | Sensitivity: Internal |
| `is_premium` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `profile.resume_version`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `resume_template_id` | `bigint` | YES | Sensitivity: Internal |
| `version_number` | `integer` | NO | Sensitivity: Internal |
| `file_name` | `character varying(255)` | NO | Sensitivity: Internal |
| `file_type` | `character varying(50)` | NO | Sensitivity: Internal |
| `file_size_bytes` | `bigint` | YES | Sensitivity: Internal |
| `storage_provider` | `character varying(50)` | NO | Sensitivity: Internal |
| `storage_path` | `character varying(1000)` | NO | Sensitivity: Internal |
| `parsed_body_text` | `text` | YES | Sensitivity: Personal / Unbounded text justified for full-text resume body search |
| `language_id` | `bigint` | YES | Sensitivity: Internal |
| `is_primary` | `boolean` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.application_status_history`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_application_id` | `bigint` | NO | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `previous_status_id` | `bigint` | YES | Sensitivity: Internal |
| `new_status_id` | `bigint` | NO | Sensitivity: Internal |
| `changed_by_user_id` | `bigint` | YES | Sensitivity: Internal |
| `remarks` | `character varying(1000)` | YES | Sensitivity: Internal |
| `changed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `recruitment.application_uniqueness_guard`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `job_application_id` | `bigint` | NO | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `recruitment.bookmark`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `candidate_profile_id` | `bigint` | YES | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.interview`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_application_id` | `bigint` | NO | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `interview_round` | `smallint` | NO | Sensitivity: Internal |
| `interview_type_id` | `bigint` | NO | Sensitivity: Internal |
| `interviewer_user_id` | `bigint` | YES | Sensitivity: Internal |
| `interviewer_name` | `character varying(150)` | YES | Sensitivity: Internal |
| `scheduled_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `duration_minutes` | `integer` | NO | Sensitivity: Internal |
| `meeting_link` | `character varying(500)` | YES | Sensitivity: Internal |
| `interview_status_id` | `bigint` | NO | Sensitivity: Internal |
| `feedback_text` | `character varying(4000)` | YES | Sensitivity: Internal |
| `rating_score` | `numeric` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.job_application`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `resume_version_id` | `bigint` | YES | Sensitivity: Internal |
| `current_stage_id` | `bigint` | NO | Sensitivity: Internal |
| `application_status_id` | `bigint` | NO | Sensitivity: Internal |
| `source_channel_id` | `bigint` | YES | Sensitivity: Internal |
| `cover_note` | `character varying(2000)` | YES | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.job_offer`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_application_id` | `bigint` | NO | Sensitivity: Internal |
| `applied_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `offered_salary` | `numeric` | NO | Sensitivity: Sensitive / Confidential compensation offer |
| `salary_currency_id` | `bigint` | NO | Sensitivity: Sensitive |
| `offer_status_id` | `bigint` | NO | Sensitivity: Internal |
| `offered_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `expected_join_date` | `date` | YES | Sensitivity: Internal |
| `responded_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `joined_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.job_requirement`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `job_category_id` | `bigint` | NO | Sensitivity: Internal |
| `job_role_id` | `bigint` | YES | Sensitivity: Internal |
| `industry_id` | `bigint` | YES | Sensitivity: Internal |
| `employment_type_id` | `bigint` | NO | Sensitivity: Internal |
| `work_mode_id` | `bigint` | NO | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `language_id` | `bigint` | NO | Sensitivity: Internal |
| `job_title` | `character varying(200)` | NO | Sensitivity: Internal |
| `department` | `character varying(150)` | YES | Sensitivity: Internal |
| `job_description` | `text` | NO | Sensitivity: Public / Unbounded text justified for rich job descriptions |
| `min_experience_years` | `numeric` | YES | Sensitivity: Internal |
| `max_experience_years` | `numeric` | YES | Sensitivity: Internal |
| `minimum_salary` | `numeric` | YES | Sensitivity: Sensitive |
| `maximum_salary` | `numeric` | YES | Sensitivity: Sensitive |
| `salary_currency_id` | `bigint` | YES | Sensitivity: Sensitive |
| `salary_disclosure_id` | `bigint` | NO | Sensitivity: Sensitive |
| `positions_count` | `integer` | NO | Sensitivity: Internal |
| `job_status_id` | `bigint` | NO | Sensitivity: Internal |
| `publish_state_id` | `bigint` | NO | Sensitivity: Internal |
| `is_open_to_consultants` | `boolean` | NO | Sensitivity: Internal / Enforced via RLS/trigger for consultant sourcing access |
| `posted_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `closing_date` | `date` | YES | Sensitivity: Internal |
| `source_system` | `character varying(60)` | NO | Sensitivity: Internal |
| `legacy_source_id` | `character varying(100)` | YES | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.job_requirement_skill`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `skill_id` | `bigint` | NO | Sensitivity: Internal |
| `is_mandatory` | `boolean` | NO | Sensitivity: Internal |
| `min_years` | `numeric` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.job_search_history`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `candidate_profile_id` | `bigint` | YES | Sensitivity: Internal |
| `app_user_id` | `bigint` | YES | Sensitivity: Internal |
| `search_query_text` | `character varying(500)` | YES | Sensitivity: Internal |
| `filters_json` | `jsonb` | YES | Sensitivity: Internal |
| `result_count` | `integer` | NO | Sensitivity: Internal |
| `searched_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `recruitment.questionnaire`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `title` | `character varying(200)` | NO | Sensitivity: Internal |
| `is_mandatory` | `boolean` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.questionnaire_question`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `questionnaire_id` | `bigint` | NO | Sensitivity: Internal |
| `question_text` | `character varying(1000)` | NO | Sensitivity: Internal |
| `question_type_id` | `bigint` | NO | Sensitivity: Internal |
| `options_json` | `jsonb` | YES | Sensitivity: Internal |
| `is_required` | `boolean` | NO | Sensitivity: Internal |
| `sort_order` | `integer` | NO | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.shortlist`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | YES | Sensitivity: Internal |
| `owner_user_id` | `bigint` | NO | Sensitivity: Internal |
| `shortlist_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `recruitment.shortlist_candidate`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `shortlist_id` | `bigint` | NO | Sensitivity: Internal |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `added_by_user_id` | `bigint` | NO | Sensitivity: Internal |
| `notes` | `character varying(500)` | YES | Sensitivity: Internal |
| `added_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `sourcing.consultant_profile`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `app_user_id` | `bigint` | NO | Sensitivity: Internal |
| `agency_name` | `character varying(200)` | YES | Sensitivity: Internal |
| `specialization_summary` | `character varying(1000)` | YES | Sensitivity: Internal |
| `commission_rate_pct` | `numeric` | YES | Sensitivity: Internal |
| `verification_status_id` | `bigint` | NO | Sensitivity: Internal |
| `is_active` | `boolean` | NO | Sensitivity: Internal |
| `deleted_at` | `timestamp with time zone` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `sourcing.outreach_batch`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | YES | Sensitivity: Internal |
| `sender_user_id` | `bigint` | NO | Sensitivity: Internal |
| `batch_name` | `character varying(150)` | NO | Sensitivity: Internal |
| `channel_type_id` | `bigint` | NO | Sensitivity: Internal |
| `message_subject` | `character varying(250)` | YES | Sensitivity: Internal |
| `message_template_key` | `character varying(150)` | YES | Sensitivity: Internal |
| `recipient_count` | `integer` | NO | Sensitivity: Internal |
| `credits_charged` | `numeric` | NO | Sensitivity: Internal |
| `batch_status_id` | `bigint` | NO | Sensitivity: Internal |
| `sent_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `sourcing.outreach_recipient`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `outreach_batch_id` | `bigint` | NO | Sensitivity: Internal |
| `candidate_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `delivery_status_id` | `bigint` | NO | Sensitivity: Internal |
| `external_message_ref` | `character varying(150)` | YES | Sensitivity: Internal |
| `sent_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `responded_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `sourcing.sourcing_request`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `consultant_profile_id` | `bigint` | NO | Sensitivity: Internal |
| `request_status_id` | `bigint` | NO | Sensitivity: Internal |
| `proposal_note` | `character varying(1000)` | YES | Sensitivity: Internal |
| `employer_decision_note` | `character varying(1000)` | YES | Sensitivity: Internal |
| `decided_by_user_id` | `bigint` | YES | Sensitivity: Internal |
| `requested_at` | `timestamp with time zone` | NO | Sensitivity: Internal |
| `decided_at` | `timestamp with time zone` | YES | Sensitivity: Internal |
| `shortlist_id` | `bigint` | YES | Sensitivity: Internal |
| `created_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `created_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `updated_by` | `bigint` | YES | Sensitivity: Internal (surrogate/audit metadata) |

## `tier3_optional.company_rating`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `organisation_id` | `bigint` | NO | Sensitivity: Internal |
| `overall_rating` | `numeric` | NO | Sensitivity: Internal |
| `review_count` | `integer` | NO | Sensitivity: Internal |
| `source_attribution` | `character varying(150)` | NO | Sensitivity: Internal |
| `refreshed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `tier3_optional.dashboard_aggregate`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `metric_key` | `character varying(100)` | NO | Sensitivity: Internal |
| `dimension_scope` | `character varying(100)` | NO | Sensitivity: Internal |
| `metric_value` | `numeric` | NO | Sensitivity: Internal |
| `computed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `tier3_optional.feature_flag`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `flag_key` | `character varying(100)` | NO | Sensitivity: Internal |
| `description` | `character varying(300)` | NO | Sensitivity: Internal |
| `is_enabled` | `boolean` | NO | Sensitivity: Internal |
| `rollout_pct` | `numeric` | NO | Sensitivity: Internal |
| `updated_at` | `timestamp with time zone` | NO | Sensitivity: Internal (surrogate/audit metadata) |

## `tier3_optional.salary_benchmark`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `job_role_id` | `bigint` | NO | Sensitivity: Internal |
| `city_id` | `bigint` | YES | Sensitivity: Internal |
| `experience_band` | `character varying(30)` | NO | Sensitivity: Internal |
| `p25_salary` | `numeric` | NO | Sensitivity: Sensitive |
| `p50_salary` | `numeric` | NO | Sensitivity: Sensitive |
| `p75_salary` | `numeric` | NO | Sensitivity: Sensitive |
| `currency_id` | `bigint` | NO | Sensitivity: Internal |
| `source_attribution` | `character varying(150)` | NO | Sensitivity: Internal |
| `refreshed_at` | `timestamp with time zone` | NO | Sensitivity: Internal |

## `tier3_optional.trending_job_snapshot`

| Column | Type | Nullable | Sensitivity / Notes |
|---|---|---|---|
| `id` | `bigint` | NO | Sensitivity: Internal (surrogate/audit metadata) |
| `snapshot_date` | `date` | NO | Sensitivity: Internal |
| `job_requirement_id` | `bigint` | NO | Sensitivity: Internal |
| `applications_24h` | `integer` | NO | Sensitivity: Internal |
| `views_24h` | `integer` | NO | Sensitivity: Internal |
| `trend_score` | `numeric` | NO | Sensitivity: Internal |
