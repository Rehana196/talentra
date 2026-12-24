-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- scripts/seed_data.sql
-- Fast, reproducible synthetic data generator using PostgreSQL generate_series.
-- Default scale (fits comfortably in 2 GB free RAM on laptop):
--   - 100,000 candidate profiles (with multilingual UTF-8 names & 2% legacy duplicates)
--   -  10,000 job requirements (all 8 job categories)
--   - 500,000 job applications (across all 4 quarterly partitions & full pipeline)
--   - Full operational data across all 11 mandatory + Tier 3 modules
-- Note: Scale multipliers can be overridden via psql -v n_candidates=1000000 ...
-- ============================================================================

\if :{?n_candidates}
\else
  \set n_candidates 100000
\endif
\if :{?n_jobs}
\else
  \set n_jobs 10000
\endif
\if :{?n_apps}
\else
  \set n_apps 500000
\endif

SELECT setseed(0.42);
\timing on

-- 1. Master Data: Languages, Currencies, Countries, States, Cities
INSERT INTO master_data.language (language_code, language_name, native_name, is_rtl, is_default) VALUES
  ('en', 'English',  'English',  false, true),
  ('hi', 'Hindi',    'हिन्दी',    false, false),
  ('ta', 'Tamil',    'தமிழ்',    false, false),
  ('te', 'Telugu',   'తెలుగు',   false, false),
  ('ar', 'Arabic',   'العربية',  true,  false),
  ('ja', 'Japanese', '日本語',    false, false)
ON CONFLICT (language_code) DO NOTHING;

INSERT INTO master_data.currency (currency_code, currency_name, currency_symbol, minor_unit) VALUES
  ('INR', 'Indian Rupee',     '₹', 2),
  ('USD', 'US Dollar',        '$', 2),
  ('EUR', 'Euro',             '€', 2),
  ('GBP', 'British Pound',    '£', 2),
  ('AED', 'UAE Dirham',       'د.إ', 2)
ON CONFLICT (currency_code) DO NOTHING;

INSERT INTO master_data.country (country_code, country_name, dial_code, default_currency_id) VALUES
  ('IN', 'India',          '+91',  (SELECT id FROM master_data.currency WHERE currency_code='INR')),
  ('US', 'United States',  '+1',   (SELECT id FROM master_data.currency WHERE currency_code='USD')),
  ('GB', 'United Kingdom', '+44',  (SELECT id FROM master_data.currency WHERE currency_code='GBP')),
  ('AE', 'UAE',            '+971', (SELECT id FROM master_data.currency WHERE currency_code='AED'))
ON CONFLICT (country_code) DO NOTHING;

INSERT INTO master_data.state (country_id, state_code, state_name) VALUES
  ((SELECT id FROM master_data.country WHERE country_code='IN'), 'KA', 'Karnataka'),
  ((SELECT id FROM master_data.country WHERE country_code='IN'), 'MH', 'Maharashtra'),
  ((SELECT id FROM master_data.country WHERE country_code='IN'), 'TN', 'Tamil Nadu'),
  ((SELECT id FROM master_data.country WHERE country_code='IN'), 'TS', 'Telangana'),
  ((SELECT id FROM master_data.country WHERE country_code='US'), 'CA', 'California'),
  ((SELECT id FROM master_data.country WHERE country_code='GB'), 'LN', 'London')
ON CONFLICT (country_id, state_name) DO NOTHING;

INSERT INTO master_data.city (state_id, city_name, latitude, longitude, coord_source, timezone_name) VALUES
  ((SELECT id FROM master_data.state WHERE state_name='Karnataka'),   'Bengaluru',  12.971599, 77.594566, 'geonames', 'Asia/Kolkata'),
  ((SELECT id FROM master_data.state WHERE state_name='Maharashtra'), 'Mumbai',     19.075984, 72.877656, 'geonames', 'Asia/Kolkata'),
  ((SELECT id FROM master_data.state WHERE state_name='Maharashtra'), 'Pune',       18.520430, 73.856744, 'geonames', 'Asia/Kolkata'),
  ((SELECT id FROM master_data.state WHERE state_name='Tamil Nadu'),  'Chennai',    13.082680, 80.270718, 'geonames', 'Asia/Kolkata'),
  ((SELECT id FROM master_data.state WHERE state_name='Telangana'),   'Hyderabad',  17.385044, 78.486671, 'geonames', 'Asia/Kolkata'),
  ((SELECT id FROM master_data.state WHERE state_name='California'),  'San Jose',   37.338208,-121.886329,'geonames', 'America/Los_Angeles'),
  ((SELECT id FROM master_data.state WHERE state_name='London'),      'London',     51.507351, -0.127758, 'geonames', 'Europe/London')
ON CONFLICT (state_id, city_name) DO NOTHING;

-- Enum Types & Values (Rule 3: zero free-text enums!)
WITH et(code, descr) AS (VALUES
  ('account_status','User or account lifecycle status'),
  ('credential_type','Authentication credential type'),
  ('consent_type','Privacy consent category'),
  ('block_scope','Scope of user/org block'),
  ('org_type','Employer/client/agency type'),
  ('verification_status','External verification status'),
  ('company_size_band','Employee headcount band'),
  ('tax_id_type','National tax/registration ID type'),
  ('salary_disclosure','Salary disclosed vs unknown vs N/A'),
  ('availability_status','Candidate availability'),
  ('contact_type','Candidate contact channel'),
  ('proficiency_level','Skill or language proficiency'),
  ('enrolment_status','Course enrolment status'),
  ('referral_status','Referral lifecycle status'),
  ('job_status','Job requirement status'),
  ('publish_state','Job publication state'),
  ('question_type','Questionnaire input type'),
  ('application_status','Job application status'),
  ('source_channel','Application origin channel'),
  ('interview_type','Interview format'),
  ('interview_status','Interview lifecycle status'),
  ('offer_status','Job offer status'),
  ('pricing_model','Gig fixed vs rate-based'),
  ('rate_unit','Hourly/daily/project unit'),
  ('availability_type','Gig worker availability block'),
  ('gig_status','Gig request status'),
  ('gig_app_status','Gig application status'),
  ('reconcile_status','External fulfilment reconcile status'),
  ('gig_list_type','Favourite or blacklisted gig worker'),
  ('licence_status','Subscription licence status'),
  ('seat_status','Licence seat status'),
  ('session_status','Active/expired/revoked session'),
  ('sourcing_status','Consultant sourcing request status'),
  ('channel_type','Notification/outreach channel'),
  ('delivery_status','Delivery status from external provider'),
  ('batch_status','Bulk outreach batch status'),
  ('billing_cycle','Subscription billing frequency'),
  ('subscription_status','Subscription period status'),
  ('order_purpose','Payment order purpose'),
  ('payment_status','Payment gateway status'),
  ('invoice_status','Invoice status'),
  ('refund_status','Refund status'),
  ('wallet_entry_type','Append-only wallet ledger entry type'),
  ('activity_type','Candidate activity event type'),
  ('event_category','Notification event category'),
  ('alert_frequency','Job alert cadence'),
  ('profile_visibility','Candidate privacy visibility'),
  ('post_status','Community post moderation status'),
  ('reaction_type','Community reaction type'),
  ('ticket_category','Support ticket category'),
  ('ticket_priority','Support ticket priority'),
  ('ticket_status','Support ticket status'),
  ('referral_event_type','Referral milestone event')
)
INSERT INTO master_data.enum_type (enum_type_code, description)
SELECT code, descr FROM et ON CONFLICT DO NOTHING;

WITH ev(tcode, vcode, ord) AS (VALUES
  ('account_status','active',1),('account_status','suspended',2),('account_status','pending',3),
  ('credential_type','password',1),('credential_type','sso_oidc',2),
  ('consent_type','privacy_policy',1),('consent_type','marketing',2),('consent_type','data_sharing',3),
  ('block_scope','full_profile',1),('block_scope','outreach_only',2),
  ('org_type','employer',1),('org_type','staffing_agency',2),('org_type','client',3),('org_type','campus',4),
  ('verification_status','pending',1),('verification_status','verified',2),('verification_status','rejected',3),
  ('company_size_band','startup_1_50',1),('company_size_band','mid_51_500',2),('company_size_band','enterprise_500_plus',3),
  ('tax_id_type','GSTIN',1),('tax_id_type','CIN',2),('tax_id_type','EIN',3),('tax_id_type','PAN',4),
  ('salary_disclosure','disclosed',1),('salary_disclosure','not_disclosed',2),('salary_disclosure','not_applicable',3),
  ('availability_status','immediate',1),('availability_status','notice_30d',2),('availability_status','passive',3),
  ('contact_type','secondary_email',1),('contact_type','mobile',2),('contact_type','whatsapp',3),
  ('proficiency_level','beginner',1),('proficiency_level','intermediate',2),('proficiency_level','advanced',3),('proficiency_level','expert',4),
  ('enrolment_status','enrolled',1),('enrolment_status','in_progress',2),('enrolment_status','completed',3),
  ('referral_status','invited',1),('referral_status','registered',2),('referral_status','hired',3),
  ('job_status','draft',1),('job_status','published',2),('job_status','closed',3),('job_status','cancelled',4),
  ('publish_state','private',1),('publish_state','public',2),('publish_state','archived',3),
  ('question_type','single_choice',1),('question_type','multi_choice',2),('question_type','free_text',3),
  ('application_status','applied',1),('application_status','shortlisted',2),('application_status','interviewed',3),('application_status','offered',4),('application_status','joined',5),('application_status','rejected',6),
  ('source_channel','direct_portal',1),('source_channel','consultant',2),('source_channel','referral',3),('source_channel','bulk_outreach',4),
  ('interview_type','phone',1),('interview_type','video',2),('interview_type','onsite',3),
  ('interview_status','scheduled',1),('interview_status','completed',2),('interview_status','cancelled',3),
  ('offer_status','extended',1),('offer_status','accepted',2),('offer_status','declined',3),('offer_status','joined',4),
  ('pricing_model','fixed',1),('pricing_model','rate_based',2),
  ('rate_unit','hourly',1),('rate_unit','daily',2),('rate_unit','project',3),
  ('availability_type','available',1),('availability_type','unavailable',2),
  ('gig_status','open',1),('gig_status','filled',2),('gig_status','closed',3),
  ('gig_app_status','applied',1),('gig_app_status','accepted',2),('gig_app_status','rejected',3),
  ('reconcile_status','handed_off',1),('reconcile_status','in_progress',2),('reconcile_status','completed',3),('reconcile_status','reconciled',4),
  ('gig_list_type','favourite',1),('gig_list_type','blacklisted',2),
  ('licence_status','active',1),('licence_status','suspended',2),('licence_status','expired',3),
  ('seat_status','active',1),('seat_status','revoked',2),
  ('session_status','active',1),('session_status','expired',2),('session_status','revoked',3),
  ('sourcing_status','pending',1),('sourcing_status','accepted',2),('sourcing_status','declined',3),
  ('channel_type','email',1),('channel_type','sms',2),('channel_type','whatsapp',3),('channel_type','in_app',4),
  ('delivery_status','queued',1),('delivery_status','sent',2),('delivery_status','delivered',3),('delivery_status','failed',4),
  ('batch_status','draft',1),('batch_status','sending',2),('batch_status','completed',3),
  ('billing_cycle','monthly',1),('billing_cycle','quarterly',2),('billing_cycle','annual',3),
  ('subscription_status','active',1),('subscription_status','cancelled',2),('subscription_status','expired',3),
  ('order_purpose','subscription',1),('order_purpose','wallet_recharge',2),
  ('payment_status','pending',1),('payment_status','paid',2),('payment_status','failed',3),('payment_status','refunded',4),
  ('invoice_status','issued',1),('invoice_status','paid',2),('invoice_status','void',3),
  ('refund_status','initiated',1),('refund_status','processed',2),('refund_status','failed',3),
  ('wallet_entry_type','recharge_credit',1),('wallet_entry_type','profile_download_debit',2),('wallet_entry_type','outreach_debit',3),('wallet_entry_type','job_post_debit',4),('wallet_entry_type','reversal_credit',5),
  ('activity_type','login',1),('activity_type','profile_update',2),('activity_type','resume_download',3),
  ('event_category','application_update',1),('event_category','job_alert',2),('event_category','security_alert',3),
  ('alert_frequency','instant',1),('alert_frequency','daily',2),('alert_frequency','weekly',3),
  ('profile_visibility','public',1),('profile_visibility','employers_only',2),('profile_visibility','private',3),
  ('post_status','published',1),('post_status','hidden',2),
  ('reaction_type','like',1),('reaction_type','helpful',2),('reaction_type','celebrate',3),
  ('ticket_category','billing',1),('ticket_category','technical',2),('ticket_category','account',3),
  ('ticket_priority','low',1),('ticket_priority','medium',2),('ticket_priority','high',3),
  ('ticket_status','open',1),('ticket_status','in_progress',2),('ticket_status','resolved',3),
  ('referral_event_type','signup',1),('referral_event_type','hire_bonus',2)
)
INSERT INTO master_data.enum_value (enum_type_id, enum_code, sort_order)
SELECT et.id, ev.vcode, ev.ord
FROM ev JOIN master_data.enum_type et ON et.enum_type_code = ev.tcode
ON CONFLICT DO NOTHING;

-- UI Labels + Multilingual Translations (English + Hindi + Tamil)
INSERT INTO master_data.ui_label (label_key, module_name, description) VALUES
  ('recruitment.apply_now', 'recruitment', 'Primary apply button'),
  ('recruitment.status_shortlisted', 'recruitment', 'Shortlisted badge'),
  ('recruitment.open_to_consultants', 'recruitment', 'Consultant sourcing flag'),
  ('billing.wallet_balance', 'billing', 'Wallet balance heading'),
  ('gig.accept_application', 'gig_marketplace', 'Accept gig worker application')
ON CONFLICT DO NOTHING;

INSERT INTO master_data.ui_translation (ui_label_id, language_id, translated_text) VALUES
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.apply_now'), (SELECT id FROM master_data.language WHERE language_code='en'), 'Apply Now'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.apply_now'), (SELECT id FROM master_data.language WHERE language_code='hi'), 'अभी आवेदन करें'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.apply_now'), (SELECT id FROM master_data.language WHERE language_code='ta'), 'இப்போது விண்ணப்பிக்கவும்'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.status_shortlisted'), (SELECT id FROM master_data.language WHERE language_code='en'), 'Shortlisted'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.status_shortlisted'), (SELECT id FROM master_data.language WHERE language_code='hi'), 'शॉर्टलिस्ट किया गया'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='recruitment.open_to_consultants'), (SELECT id FROM master_data.language WHERE language_code='en'), 'Open to Consultants'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='billing.wallet_balance'), (SELECT id FROM master_data.language WHERE language_code='en'), 'Wallet Balance'),
  ((SELECT id FROM master_data.ui_label WHERE label_key='gig.accept_application'), (SELECT id FROM master_data.language WHERE language_code='en'), 'Accept Gig Application')
ON CONFLICT DO NOTHING;

-- Taxonomies
INSERT INTO master_data.skill (skill_name, skill_category) VALUES
  ('PostgreSQL','database'),('Python','programming'),('SQL','database'),('Java','programming'),
  ('React','frontend'),('TypeScript','frontend'),('Node.js','backend'),('Kubernetes','devops'),
  ('AWS','cloud'),('Data Engineering','data'),('Welding','trade'),('Logistics','operations'),
  ('Forklift Operation','trade'),('Customer Support','operations'),('Digital Marketing','marketing'),
  ('Accounting','finance'),('Project Management','management'),('UI/UX Design','design'),
  ('Machine Learning','data'),('Security Operations','security')
ON CONFLICT DO NOTHING;

INSERT INTO master_data.qualification (qualification_code, qualification_name, education_level, sort_order) VALUES
  ('BTECH','Bachelor of Technology','undergraduate',1),
  ('BSC','Bachelor of Science','undergraduate',2),
  ('MBA','Master of Business Administration','postgraduate',3),
  ('DIPLOMA','Technical Diploma','diploma',4),
  ('HS','High School','secondary',5)
ON CONFLICT DO NOTHING;

INSERT INTO master_data.industry (industry_code, industry_name) VALUES
  ('IT_SW','Information Technology & Software'),
  ('MFG','Manufacturing & Industrial'),
  ('LOG','Logistics & Supply Chain'),
  ('FIN','Banking & Financial Services'),
  ('HC','Healthcare & Pharma'),
  ('RETAIL','Retail & E-Commerce')
ON CONFLICT DO NOTHING;

INSERT INTO master_data.job_role (industry_id, job_role_code, job_role_name) VALUES
  (1,'DATA_ENG','Data Engineer'),(1,'SW_ENG','Software Engineer'),(1,'DB_ADMIN','Database Administrator'),
  (2,'PLANT_OP','Plant Operator'),(3,'WH_SUP','Warehouse Supervisor'),(4,'FIN_ANL','Financial Analyst'),
  (5,'NURSE','Registered Nurse'),(6,'STORE_MGR','Store Manager')
ON CONFLICT DO NOTHING;

INSERT INTO master_data.employment_type (employment_type_code, label_key, sort_order) VALUES
  ('full_time','emp.full_time',1),('contract','emp.contract',2),
  ('apprentice','emp.apprentice',3),('gig','emp.gig',4),('internship','emp.internship',5)
ON CONFLICT DO NOTHING;

INSERT INTO master_data.work_mode (work_mode_code, label_key, sort_order) VALUES
  ('onsite','mode.onsite',1),('remote','mode.remote',2),('hybrid','mode.hybrid',3)
ON CONFLICT DO NOTHING;

-- All 8 Job Categories in Scope (Section 2)
INSERT INTO master_data.job_category (job_category_code, label_key, is_primary_revenue, sort_order) VALUES
  ('gig_project','cat.gig_project',true,1),
  ('general_staffing','cat.general_staffing',false,2),
  ('professional_staffing','cat.professional_staffing',false,3),
  ('permanent_full_time','cat.permanent_full_time',false,4),
  ('apprentice_hiring','cat.apprentice_hiring',false,5),
  ('campus_fresher','cat.campus_fresher',false,6),
  ('consultant_marketplace','cat.consultant_marketplace',false,7),
  ('managed_remote_workforce','cat.managed_remote_workforce',false,8)
ON CONFLICT DO NOTHING;

INSERT INTO master_data.recruitment_stage (stage_code, label_key, stage_order, is_terminal) VALUES
  ('applied','stage.applied',1,false),
  ('shortlisted','stage.shortlisted',2,false),
  ('interviewed','stage.interviewed',3,false),
  ('offered','stage.offered',4,false),
  ('joined','stage.joined',5,true),
  ('rejected','stage.rejected',6,true)
ON CONFLICT DO NOTHING;

-- Retention Policy Registry
INSERT INTO master_data.retention_policy (schema_name, table_name, delete_mode, inactivity_retain_days, deletion_request_days, legal_basis) VALUES
  ('profile','candidate_profile','soft_delete',1095,30,'DPDP/GDPR right to erasure after 30d grace'),
  ('admin_security','audit_log','append_only',2555,NULL,'7-year statutory security audit retention'),
  ('billing','wallet_ledger_entry','append_only',3650,NULL,'10-year financial ledger retention'),
  ('notifications','notification_delivery','hard_delete',180,0,'Transient delivery telemetry'),
  ('recruitment','job_application','soft_delete',1095,30,'Recruiting compliance & analytics')
ON CONFLICT DO NOTHING;

-- 2. Roles, Permissions, Accounts, Organisations, Users
INSERT INTO admin_security.role (role_code, label_key, description, is_system_role) VALUES
  ('super_admin','role.super_admin','Full platform governance',true),
  ('admin','role.admin','Operations administrator',true),
  ('account_admin','role.account_admin','Customer account administrator',true),
  ('guest','role.guest','Unauthenticated visitor',true),
  ('candidate','role.candidate','Job seeker / candidate',true),
  ('employer','role.employer','Employer organisation owner',true),
  ('recruiter','role.recruiter','Recruiter mapped to assigned companies',true),
  ('consultant','role.consultant','Freelance sourcing consultant',true),
  ('placement_officer','role.placement_officer','Campus Training & Placement Officer (TPO)',true)
ON CONFLICT DO NOTHING;

INSERT INTO admin_security.permission (permission_code, module_name, description) VALUES
  ('job.create','recruitment','Create job requirement'),
  ('job.read_open_consultant','sourcing','Read jobs open to consultants'),
  ('candidate.view','profile','View unblocked candidate profile'),
  ('wallet.debit','billing','Consume credits from account wallet'),
  ('audit.read','admin_security','Read append-only audit trail'),
  ('session.revoke','licensing','Revoke active device sessions')
ON CONFLICT DO NOTHING;

-- Seed 20 Accounts & 50 Organisations
INSERT INTO organisation.account (account_name, account_code, account_status_id, billing_email, primary_currency_id)
SELECT
  'Account ' || g,
  'ACC-' || lpad(g::text, 4, '0'),
  stored_procedures.fn_enum_id('account_status', 'active'),
  'billing' || g || '@talentra-demo.in',
  CASE WHEN g % 5 = 0 THEN 2 ELSE 1 END
FROM generate_series(1, 20) g;

INSERT INTO organisation.organisation (
  account_id, organisation_name, legal_name, org_type_id, industry_id,
  verification_status_id, org_status_id, website_url, company_size_band_id, founded_year
)
SELECT
  ((g - 1) % 20) + 1,
  'Northbridge Client ' || g,
  'Northbridge Client ' || g || ' Pvt Ltd',
  stored_procedures.fn_enum_id('org_type', CASE WHEN g % 5 = 0 THEN 'staffing_agency' WHEN g % 7 = 0 THEN 'campus' ELSE 'employer' END),
  ((g - 1) % 6) + 1,
  stored_procedures.fn_enum_id('verification_status', CASE WHEN g % 10 = 0 THEN 'pending' ELSE 'verified' END),
  stored_procedures.fn_enum_id('account_status', 'active'),
  'https://client' || g || '.example.com',
  stored_procedures.fn_enum_id('company_size_band', CASE WHEN g % 3 = 0 THEN 'enterprise_500_plus' WHEN g % 2 = 0 THEN 'mid_51_500' ELSE 'startup_1_50' END),
  1990 + (g % 35)
FROM generate_series(1, 50) g;

INSERT INTO organisation.organisation_location (organisation_id, city_id, location_label, address_line_1, is_headquarters)
SELECT g, ((g - 1) % 7) + 1, 'HQ', g || ' Tech Park Road', true
FROM generate_series(1, 50) g;

INSERT INTO organisation.organisation_tax_identifier (organisation_id, country_id, identifier_type_id, identifier_value, masked_display, is_primary, verified_at)
SELECT g, 1, stored_procedures.fn_enum_id('tax_id_type', 'GSTIN'),
       '29ABCDE' || lpad(g::text, 4, '0') || 'F1Z5', '****' || lpad(g::text, 4, '0') || 'F1Z5', true, CURRENT_TIMESTAMP
FROM generate_series(1, 50) g;

-- Staff/Recruiter/Consultant/Gig/Demo Users (first 200 users = platform actors)
INSERT INTO admin_security.app_user (email, phone_e164, phone_country_id, full_name, preferred_language_id, account_status_id, is_email_verified)
SELECT
  'user' || g || '@talentra.example.com',
  '+9198' || lpad(g::text, 8, '0'),
  1,
  (ARRAY['Aarav Sharma','Priya Nair','आरव वर्मा','தமிழ் செல்வி','Mohammed Ali','田中 太郎','Elena Rossi','Vikram Patel'])[((g-1)%8)+1] || ' #' || g,
  ((g - 1) % 6) + 1,
  stored_procedures.fn_enum_id('account_status', 'active'),
  true
FROM generate_series(1, 200) g;

INSERT INTO admin_security.user_credential (app_user_id, credential_type_id, password_hash, hash_algorithm)
SELECT g, stored_procedures.fn_enum_id('credential_type', 'password'), '$argon2id$v=19$m=65536,t=3,p=4$' || encode(digest('pw-'||g, 'sha256'), 'base64'), 'argon2id'
FROM generate_series(1, 200) g;

-- Map recruiters (users 1..40) to organisations (1..50)
INSERT INTO organisation.recruiter_organisation_map (recruiter_user_id, organisation_id, effective_from, is_active)
SELECT g, ((g - 1) % 50) + 1, '2026-01-01'::date, true
FROM generate_series(1, 40) g;

-- 3. Seed Candidate Profiles (:n_candidates rows, UTF-8 multilingual + 2% intentional duplicates!)
INSERT INTO profile.candidate_profile (
  app_user_id, first_name, last_name, email, phone_e164, phone_country_id,
  city_id, preferred_language_id, headline, total_experience_years,
  current_salary, expected_salary, salary_currency_id, salary_disclosure_id,
  availability_status_id, source_system, legacy_source_id, is_duplicate_flag, profile_completion_pct
)
SELECT
  CASE WHEN g <= 100 THEN 100 + g ELSE NULL END,
  (ARRAY['Aarav','Diya','आरव','கார்த்திக்','Zainab','さくら','Lucas','Ananya','Rohan','Sneha'])[((g-1)%10)+1],
  (ARRAY['Sharma','Patel','वर्मा','முருகன்','Khan','佐藤','Silva','Reddy','Iyer','Mehta'])[((g/3)%10)+1],
  'cand' || g || '@example.org',
  '+919' || lpad((100000000 + g)::text, 9, '0'),
  1,
  ((g - 1) % 7) + 1,
  ((g - 1) % 6) + 1,
  (ARRAY['Backend Engineer','Data Analyst','Warehouse Operator','Full Stack Developer','Cloud Architect','Finance Executive'])[((g-1)%6)+1],
  round((random() * 18)::numeric, 1),
  CASE WHEN g % 4 = 0 THEN NULL ELSE round((300000 + random() * 2500000)::numeric, 2) END,
  CASE WHEN g % 5 = 0 THEN NULL ELSE round((400000 + random() * 3000000)::numeric, 2) END,
  CASE WHEN g % 4 = 0 AND g % 5 = 0 THEN NULL ELSE 1 END,
  stored_procedures.fn_enum_id('salary_disclosure', CASE WHEN g % 4 = 0 THEN 'not_disclosed' ELSE 'disclosed' END),
  stored_procedures.fn_enum_id('availability_status', CASE WHEN g % 3 = 0 THEN 'immediate' WHEN g % 3 = 1 THEN 'notice_30d' ELSE 'passive' END),
  CASE WHEN g % 10 = 0 THEN 'legacy_v1_sync' ELSE 'talentra_web' END,
  CASE WHEN g % 10 = 0 THEN 'LEG-' || g ELSE NULL END,
  (g % 50 = 0), -- 2% flagged as duplicate candidates from legacy merge
  round((45 + random() * 55)::numeric, 2)
FROM generate_series(1, :n_candidates) g;

-- Seed Candidate Skills (2 skills per candidate -> 2x n_candidates)
INSERT INTO profile.candidate_skill (candidate_profile_id, skill_id, proficiency_level_id, years_of_experience, is_primary)
SELECT
  g,
  ((g + s) % 20) + 1,
  stored_procedures.fn_enum_id('proficiency_level', CASE WHEN (g+s)%4=0 THEN 'expert' WHEN (g+s)%3=0 THEN 'advanced' ELSE 'intermediate' END),
  round((0.5 + random() * 8)::numeric, 1),
  (s = 0)
FROM generate_series(1, :n_candidates) g
CROSS JOIN generate_series(0, 1) s;

-- 4. Seed Job Requirements (:n_jobs rows across all 8 categories)
INSERT INTO recruitment.job_requirement (
  organisation_id, job_category_id, job_role_id, industry_id, employment_type_id,
  work_mode_id, city_id, language_id, job_title, job_description,
  min_experience_years, max_experience_years, minimum_salary, maximum_salary,
  salary_currency_id, salary_disclosure_id, positions_count, job_status_id,
  publish_state_id, is_open_to_consultants, posted_at, closing_date
)
SELECT
  ((g - 1) % 50) + 1,
  ((g - 1) % 8) + 1,
  ((g - 1) % 8) + 1,
  ((g - 1) % 6) + 1,
  ((g - 1) % 5) + 1,
  ((g - 1) % 3) + 1,
  ((g - 1) % 7) + 1,
  1,
  (ARRAY['Senior Data Engineer','Backend Software Engineer','Database Reliability Engineer','Warehouse Shift Supervisor','Digital Marketing Specialist','Contract Java Developer','Apprentice Technician','Campus Trainee Engineer'])[((g-1)%8)+1] || ' #' || g,
  'End-to-end delivery role requiring strong domain fundamentals and collaborative problem solving.',
  (g % 5),
  (g % 5) + 5,
  400000 + (g % 20) * 50000,
  900000 + (g % 20) * 75000,
  1,
  stored_procedures.fn_enum_id('salary_disclosure', 'disclosed'),
  1 + (g % 5),
  stored_procedures.fn_enum_id('job_status', CASE WHEN g % 10 = 0 THEN 'closed' ELSE 'published' END),
  stored_procedures.fn_enum_id('publish_state', 'public'),
  (g % 3 = 0), -- 33% open to consultants
  '2026-01-01 09:00:00+00'::timestamptz + make_interval(days => (g % 300)),
  '2027-03-31'::date
FROM generate_series(1, :n_jobs) g;

-- 5. Seed Partitioned Job Applications (:n_apps rows across Q1..Q4 2026)
WITH enum_cache AS (
  SELECT
    ARRAY[
      stored_procedures.fn_enum_id('application_status', 'applied'),
      stored_procedures.fn_enum_id('application_status', 'shortlisted'),
      stored_procedures.fn_enum_id('application_status', 'interviewed'),
      stored_procedures.fn_enum_id('application_status', 'offered'),
      stored_procedures.fn_enum_id('application_status', 'joined'),
      stored_procedures.fn_enum_id('application_status', 'rejected')
    ] AS app_statuses,
    ARRAY[
      stored_procedures.fn_enum_id('source_channel', 'direct_portal'),
      stored_procedures.fn_enum_id('source_channel', 'consultant'),
      stored_procedures.fn_enum_id('source_channel', 'referral'),
      stored_procedures.fn_enum_id('source_channel', 'bulk_outreach')
    ] AS src_channels
)
INSERT INTO recruitment.job_application (
  candidate_profile_id, job_requirement_id, current_stage_id,
  application_status_id, source_channel_id, applied_at
)
SELECT
  1 + ((g::bigint * 7919) % :n_candidates),
  1 + ((g::bigint * 104729) % :n_jobs),
  1 + (g % 6),
  ec.app_statuses[(g % 6) + 1],
  ec.src_channels[(g % 4) + 1],
  '2026-01-01 00:00:00+00'::timestamptz + make_interval(mins => (g % 520000))
FROM generate_series(1, :n_apps) g
CROSS JOIN enum_cache ec;

-- 6. Seed Gig Marketplace (requests, workers, non-overlapping assignments, external earnings, ratings)
INSERT INTO gig_marketplace.gig_worker_profile (app_user_id, display_name, headline, city_id, hourly_rate, daily_rate, rate_currency_id, is_available)
SELECT 40 + g, 'Gig Pro ' || g, 'On-demand Specialist', ((g-1)%7)+1, 800 + (g*25), 5000 + (g*100), 1, true
FROM generate_series(1, 30) g;

INSERT INTO gig_marketplace.gig_request (organisation_id, requester_user_id, city_id, work_mode_id, language_id, gig_title, gig_description, window_start, window_end, pricing_model_id, defined_price, currency_id, workers_needed, gig_status_id)
SELECT ((g-1)%50)+1, ((g-1)%20)+1, ((g-1)%7)+1, 2, 1, 'Gig Project #' || g, 'Short-duration project deliverable.',
       '2026-10-01 09:00:00+00'::timestamptz + make_interval(days => g),
       '2026-10-01 09:00:00+00'::timestamptz + make_interval(days => g + 7),
       stored_procedures.fn_enum_id('pricing_model', CASE WHEN g%2=0 THEN 'fixed' ELSE 'rate_based' END),
       15000 + (g * 500), 1, 2, stored_procedures.fn_enum_id('gig_status', 'open')
FROM generate_series(1, 50) g;

INSERT INTO gig_marketplace.gig_application (gig_request_id, gig_worker_profile_id, application_status_id, decided_at)
SELECT g, ((g-1)%30)+1, stored_procedures.fn_enum_id('gig_app_status', 'accepted'), CURRENT_TIMESTAMP
FROM generate_series(1, 25) g;

INSERT INTO gig_marketplace.gig_assignment (gig_request_id, gig_application_id, gig_worker_profile_id, assignment_start, assignment_end, external_handoff_ref, reconcile_status_id, is_active)
SELECT g, g, g,
       '2026-11-01 09:00:00+00'::timestamptz + make_interval(days => g),
       '2026-11-01 09:00:00+00'::timestamptz + make_interval(days => g + 5),
       'EXT-GIG-' || lpad(g::text, 6, '0'),
       stored_procedures.fn_enum_id('reconcile_status', 'reconciled'),
       true
FROM generate_series(1, 25) g;

INSERT INTO gig_marketplace.gig_external_earning (gig_assignment_id, idempotency_key, estimated_amount, total_reconciled_amount, projected_amount, currency_id, external_snapshot_at)
SELECT g, 'EARN-IDEM-' || g, 18000 + g*400, 17500 + g*400, 19000 + g*400, 1, CURRENT_TIMESTAMP
FROM generate_series(1, 25) g;

INSERT INTO gig_marketplace.gig_rating (gig_assignment_id, rater_user_id, gig_worker_profile_id, rating_score, review_comment)
SELECT g, 1, g, 4.0 + (g%10)*0.1, 'Reliable delivery on schedule.'
FROM generate_series(1, 20) g;

-- 7. Seed Licensing, Seats, Sessions, Sourcing, Billing, Wallets
INSERT INTO licensing.licence (account_id, licence_key_token, max_users, max_devices_per_user, licence_status_id)
SELECT g, 'LIC-TOK-' || lpad(g::text, 6, '0'), 25, 2, stored_procedures.fn_enum_id('licence_status', 'active')
FROM generate_series(1, 20) g;

INSERT INTO licensing.seat_allocation (licence_id, app_user_id, seat_status_id, is_active)
SELECT ((g-1)%20)+1, g, stored_procedures.fn_enum_id('seat_status', 'active'), true
FROM generate_series(1, 40) g;

INSERT INTO sourcing.consultant_profile (app_user_id, agency_name, commission_rate_pct, verification_status_id)
SELECT 70 + g, 'Consultant Group ' || g, 12.50, stored_procedures.fn_enum_id('verification_status', 'verified')
FROM generate_series(1, 15) g;

INSERT INTO sourcing.sourcing_request (job_requirement_id, consultant_profile_id, request_status_id)
SELECT jr.id, ((row_number() OVER ()) % 15) + 1, stored_procedures.fn_enum_id('sourcing_status', 'accepted')
FROM recruitment.job_requirement jr
WHERE jr.is_open_to_consultants = true
LIMIT 200;

INSERT INTO billing.plan (plan_code, label_key, billing_cycle_id, price_amount, currency_id, default_max_users, default_max_devices, included_credits) VALUES
  ('STARTER_M','plan.starter',stored_procedures.fn_enum_id('billing_cycle','monthly'),4999.00,1,5,2,100.00),
  ('GROWTH_Q','plan.growth',stored_procedures.fn_enum_id('billing_cycle','quarterly'),19999.00,1,25,2,1000.00),
  ('ENTERPRISE_A','plan.enterprise',stored_procedures.fn_enum_id('billing_cycle','annual'),99999.00,1,100,3,10000.00);

INSERT INTO billing.subscription_period (account_id, licence_id, plan_id, subscription_status_id, start_date, end_date, is_enforced_active)
SELECT g, g, ((g-1)%3)+1, stored_procedures.fn_enum_id('subscription_status', 'active'), '2026-01-01'::date, '2026-12-31'::date, true
FROM generate_series(1, 20) g;

INSERT INTO billing.wallet (account_id, currency_id, cached_balance)
SELECT g, CASE WHEN g%5=0 THEN 2 ELSE 1 END, 5000.00
FROM generate_series(1, 20) g;

INSERT INTO billing.wallet_ledger_entry (wallet_id, entry_type_id, amount_signed, balance_after, currency_id, idempotency_key, description, actor_user_id)
SELECT w.id, stored_procedures.fn_enum_id('wallet_entry_type', 'recharge_credit'), 5000.00, 5000.00, w.currency_id, 'SEED-RECH-' || w.id, 'Initial wallet recharge', 1
FROM billing.wallet w;

-- Seed Blocking entry & Audit event for security verification
INSERT INTO admin_security.block_list (blocker_user_id, blocked_user_id, block_scope_id, reason_text, is_active)
VALUES (101, 1, stored_procedures.fn_enum_id('block_scope', 'full_profile'), 'Candidate blocked recruiter #1', true);

INSERT INTO admin_security.audit_log (actor_user_id, actor_role_code, action_code, target_schema, target_table, target_record_id, outcome_code, detail_payload)
VALUES (1, 'super_admin', 'seed_initialized', 'master_data', 'retention_policy', 1, 'success', '{"scale":"seeded"}'::jsonb);

-- 8. Seed Notifications & High-Volume Partitioned Deliveries (50,000 rows)
INSERT INTO notifications.notification (recipient_user_id, event_category_id, title_label_key, payload_json, is_read)
SELECT ((g-1)%200)+1, stored_procedures.fn_enum_id('event_category', 'job_alert'), 'notif.new_match', jsonb_build_object('job_id', g), (g%3=0)
FROM generate_series(1, 10000) g;

INSERT INTO notifications.notification_delivery (notification_id, channel_type_id, provider_name, external_message_ref, delivery_status_id, queued_at)
SELECT ((g-1)%10000)+1,
       stored_procedures.fn_enum_id('channel_type', (ARRAY['email','sms','whatsapp','in_app'])[(g%4)+1]),
       'msg_gateway_primary', 'MSG-' || g,
       stored_procedures.fn_enum_id('delivery_status', (ARRAY['queued','sent','delivered','failed'])[(g%4)+1]),
       '2026-10-01 00:00:00+00'::timestamptz + make_interval(mins => (g % 130000))
FROM generate_series(1, 50000) g;

-- 9. Populate Analytics Star Schema & Refresh Materialized View
INSERT INTO analytics.dim_date (date_key, calendar_date, year_num, quarter_num, month_num, month_name, week_of_year, day_of_week, is_weekend)
SELECT to_char(d, 'YYYYMMDD')::int, d::date, extract(year from d)::int, extract(quarter from d)::int,
       extract(month from d)::int, to_char(d, 'Month'), extract(week from d)::int, extract(isodow from d)::int,
       extract(isodow from d) IN (6,7)
FROM generate_series('2026-01-01'::date, '2026-12-31'::date, '1 day'::interval) d
ON CONFLICT DO NOTHING;

INSERT INTO analytics.dim_job_category (job_category_id, job_category_code, is_primary_revenue)
SELECT id, job_category_code, is_primary_revenue FROM master_data.job_category ON CONFLICT DO NOTHING;

INSERT INTO analytics.dim_organisation (organisation_id, organisation_name, org_type_code, verification_code)
SELECT o.id, o.organisation_name, et.enum_code, ev.enum_code
FROM organisation.organisation o
JOIN master_data.enum_value et ON et.id = o.org_type_id
JOIN master_data.enum_value ev ON ev.id = o.verification_status_id;

INSERT INTO analytics.dim_location (city_id, city_name, state_name, country_name, country_code)
SELECT c.id, c.city_name, s.state_name, co.country_name, co.country_code
FROM master_data.city c
JOIN master_data.state s ON s.id = c.state_id
JOIN master_data.country co ON co.id = s.country_id
ON CONFLICT DO NOTHING;

-- Sample 50,000 facts for fast analytical benchmark
INSERT INTO analytics.fact_application (
  job_application_id, date_key, dim_organisation_id, dim_job_category_id,
  dim_location_id, stage_code, application_status_code, time_to_shortlist_hours, is_hired, applied_at
)
SELECT
  ja.id, to_char(ja.applied_at, 'YYYYMMDD')::int,
  do_.id, djc.id, dl.id, rs.stage_code, ev.enum_code,
  round((4 + random() * 96)::numeric, 2),
  (rs.stage_code = 'joined'),
  ja.applied_at
FROM recruitment.job_application ja
JOIN recruitment.job_requirement jr ON jr.id = ja.job_requirement_id
JOIN master_data.recruitment_stage rs ON rs.id = ja.current_stage_id
JOIN master_data.enum_value ev ON ev.id = ja.application_status_id
LEFT JOIN analytics.dim_organisation do_ ON do_.organisation_id = jr.organisation_id
LEFT JOIN analytics.dim_job_category djc ON djc.job_category_id = jr.job_category_id
LEFT JOIN analytics.dim_location dl ON dl.city_id = jr.city_id
LIMIT 50000;

-- Tier 3 Optional Feature Flags
INSERT INTO tier3_optional.feature_flag (flag_key, description, is_enabled, rollout_pct) VALUES
  ('ai_resume_scoring','Enable automated candidate profile scoring',true,100.00),
  ('gig_instant_payout','Show instant earnings preview from fulfilment partner',true,25.00),
  ('multilingual_search','Enable cross-lingual job search',false,0.00)
ON CONFLICT DO NOTHING;

REFRESH MATERIALIZED VIEW analytics.mv_recruitment_pipeline;
ANALYZE;
