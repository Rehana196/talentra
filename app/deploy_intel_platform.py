"""
Audits existing analytics schema, deploys 15_enrich_analytics_seed.sql +
16_executive_analytics_views.sql, and exports complete 8-category intelligence
JSON for the Talentra Login + Executive Intelligence Platform (localhost:5174).
"""
import csv
import io
import json
import subprocess
from pathlib import Path

ROOT = Path(r"C:\Users\H.Rehana\.gemini\antigravity\scratch\talentra_db")
PG_BIN = Path(r"C:\Program Files\PostgreSQL\19\bin")
PGDATA = ROOT / ".pgdata"
PGLOG = ROOT / "outputs" / "pg_server.log"
PORT = "55439"
DB_NAME = "talentra_db"
PLAT = ROOT / "platform"
PLAT.mkdir(parents=True, exist_ok=True)


def psql_file(p: Path):
    res = subprocess.run(
        [str(PG_BIN / "psql.exe"), "-h", "127.0.0.1", "-p", PORT, "-U", "postgres",
         "-d", DB_NAME, "-v", "ON_ERROR_STOP=1", "-f", str(p)],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        text=True, encoding="utf-8", errors="replace",
    )
    if res.returncode != 0:
        raise RuntimeError(f"{p.name} failed:\n{res.stderr}\n{res.stdout}")
    return res.stdout


def q(sql: str):
    res = subprocess.run(
        [str(PG_BIN / "psql.exe"), "-h", "127.0.0.1", "-p", PORT, "-U", "postgres",
         "-d", DB_NAME, "-v", "ON_ERROR_STOP=1", "--csv", "-c", sql],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        text=True, encoding="utf-8", errors="replace",
    )
    if res.returncode != 0:
        raise RuntimeError(f"Query failed:\n{sql}\nSTDERR:\n{res.stderr}")
    return list(csv.DictReader(io.StringIO(res.stdout)))


def main():
    pid_file = PGDATA / "postmaster.pid"
    if pid_file.exists():
        status = subprocess.run([str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "status"],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if status.returncode != 0:
            pid_file.unlink(missing_ok=True)

    print("Starting PostgreSQL 19 (55439)...", flush=True)
    subprocess.run([str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "-l", str(PGLOG), "-w", "start"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
    try:
        print("[1/4] Auditing existing database & analytics layer...", flush=True)
        audit = q("""
SELECT 'logical_tables' AS metric, count(*) AS value FROM information_schema.tables
  WHERE table_schema NOT IN ('pg_catalog','information_schema','public') AND table_type='BASE TABLE' AND table_name NOT LIKE '%\\_p\\_%' ESCAPE '\\'
UNION ALL SELECT 'partitions', count(*) FROM pg_class WHERE relispartition=true
UNION ALL SELECT 'existing_views_before', count(*) FROM information_schema.views WHERE table_schema NOT IN ('pg_catalog','information_schema','public')
UNION ALL SELECT 'existing_matviews', count(*) FROM pg_matviews
UNION ALL SELECT 'analytics_schema_tables', count(*) FROM information_schema.tables WHERE table_schema='analytics' AND table_type='BASE TABLE'
UNION ALL SELECT 'total_est_rows', COALESCE(sum(GREATEST(reltuples,0))::bigint,0) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname NOT IN ('pg_catalog','information_schema','public','pg_toast') AND c.relkind IN ('r','m');
""")
        for row in audit:
            print(f"   {row['metric']}: {row['value']}", flush=True)

        print("[2/4] Enriching Finance, Subscriptions, HR/Interviews/Offers & Security rows...", flush=True)
        psql_file(ROOT / "sql" / "15_enrich_analytics_seed.sql")

        print("[3/4] Deploying 8-category Executive Analytics SQL views...", flush=True)
        psql_file(ROOT / "sql" / "16_executive_analytics_views.sql")

        print("[4/4] Exporting live 8-category intelligence JSON...", flush=True)
        rec = q("SELECT * FROM reporting_views.vw_analytics_recruitment_summary;")[0]
        fin = q("SELECT * FROM reporting_views.vw_analytics_financial_summary;")[0]
        gig = q("SELECT * FROM reporting_views.vw_analytics_gig_summary;")[0]
        subs_plan = q("SELECT * FROM reporting_views.vw_analytics_subscription_summary;")
        depts = q("SELECT * FROM reporting_views.vw_analytics_hr_departments;")
        recruiters = q("SELECT * FROM reporting_views.vw_analytics_recruiter_scorecard;")
        sec_logins = q("SELECT * FROM reporting_views.vw_analytics_security_logins;")
        cand_quality = q("SELECT * FROM reporting_views.vw_analytics_candidate_quality;")

        kpis = q("""
SELECT
  (SELECT count(*) FROM profile.candidate_profile WHERE deleted_at IS NULL) AS candidates,
  (SELECT count(*) FROM admin_security.app_user WHERE deleted_at IS NULL) AS users,
  (SELECT count(*) FROM organisation.organisation WHERE deleted_at IS NULL) AS organisations,
  (SELECT count(*) FROM recruitment.job_requirement WHERE deleted_at IS NULL) AS jobs,
  (SELECT count(*) FROM recruitment.job_application WHERE deleted_at IS NULL) AS applications,
  (SELECT count(*) FROM gig_marketplace.gig_request WHERE deleted_at IS NULL) AS gigs,
  (SELECT count(*) FROM billing.subscription_period WHERE is_enforced_active = true) AS active_subscriptions,
  (SELECT count(*) FROM sourcing.consultant_profile WHERE deleted_at IS NULL) AS consultancies,
  (SELECT count(*) FROM admin_security.audit_log) AS audit_events,
  (SELECT COALESCE(sum(cached_balance),0) FROM billing.wallet) AS wallet_pool,
  (SELECT count(*) FROM notifications.notification_delivery) AS notifications,
  (SELECT count(*) FROM information_schema.views WHERE table_schema='reporting_views') AS total_views;
""")[0]

        monthly_funnel = q("""
SELECT to_char(applied_at,'YYYY-MM') AS period,
       count(*) AS submitted,
       count(*) FILTER (WHERE current_stage_id IN (2,3,4,5)) AS shortlisted,
       count(*) FILTER (WHERE current_stage_id IN (3,4,5)) AS interviews,
       count(*) FILTER (WHERE current_stage_id IN (4,5)) AS offers,
       count(*) FILTER (WHERE current_stage_id = 5) AS hires
FROM recruitment.job_application WHERE deleted_at IS NULL
GROUP BY 1 ORDER BY 1;
""")

        monthly_revenue = q("""
SELECT to_char(po.created_at,'YYYY-MM') AS period,
       COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code='paid'),0)::numeric(14,2) AS revenue,
       COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code='paid' AND pur.enum_code='subscription'),0)::numeric(14,2) AS sub_rev,
       COALESCE(sum(po.net_amount) FILTER (WHERE ev.enum_code='paid' AND pur.enum_code='wallet_recharge'),0)::numeric(14,2) AS wallet_rev,
       count(*) AS tx_count
FROM billing.payment_order po
JOIN master_data.enum_value ev ON ev.id = po.payment_status_id
JOIN master_data.enum_value pur ON pur.id = po.order_purpose_id
GROUP BY 1 ORDER BY 1;
""")

        cat_funnel = q("""
SELECT jc.job_category_code,
       count(ja.id) AS total_apps,
       count(ja.id) FILTER (WHERE ja.current_stage_id = 5) AS hired,
       count(DISTINCT jr.id) AS jobs
FROM master_data.job_category jc
LEFT JOIN recruitment.job_requirement jr ON jr.job_category_id = jc.id AND jr.deleted_at IS NULL
LEFT JOIN recruitment.job_application ja ON ja.job_requirement_id = jr.id AND ja.deleted_at IS NULL
GROUP BY jc.job_category_code
ORDER BY total_apps DESC;
""")

        geo = q("""
SELECT c.city_name, co.country_code,
       count(DISTINCT cp.id) AS candidates,
       (SELECT count(*) FROM recruitment.job_requirement jr WHERE jr.city_id = c.id AND jr.deleted_at IS NULL) AS jobs
FROM master_data.city c
JOIN master_data.state s ON s.id = c.state_id
JOIN master_data.country co ON co.id = s.country_id
LEFT JOIN profile.candidate_profile cp ON cp.city_id = c.id AND cp.deleted_at IS NULL
GROUP BY c.id, c.city_name, co.country_code
ORDER BY candidates DESC;
""")

        org_hiring = q("""
SELECT o.id, o.organisation_name,
       COALESCE(i.industry_name,'General') AS industry_name,
       count(DISTINCT jr.id) AS jobs,
       count(ja.id) AS applications,
       count(ja.id) FILTER (WHERE ja.current_stage_id = 5) AS hires,
       COALESCE(c.city_name,'-') AS city_name
FROM organisation.organisation o
LEFT JOIN master_data.industry i ON i.id = o.industry_id
LEFT JOIN organisation.organisation_location ol ON ol.organisation_id = o.id AND ol.is_headquarters = true
LEFT JOIN master_data.city c ON c.id = ol.city_id
LEFT JOIN recruitment.job_requirement jr ON jr.organisation_id = o.id AND jr.deleted_at IS NULL
LEFT JOIN recruitment.job_application ja ON ja.job_requirement_id = jr.id AND ja.deleted_at IS NULL
WHERE o.deleted_at IS NULL
GROUP BY o.id, o.organisation_name, i.industry_name, c.city_name
ORDER BY hires DESC
LIMIT 25;
""")

        users = q("""
SELECT u.id, u.full_name, u.email, ev.enum_code AS status,
       COALESCE(string_agg(DISTINCT r.role_code, ', '), 'candidate') AS roles,
       to_char(COALESCE(u.last_login_at, u.created_at), 'DD/MM/YYYY HH24:MI') AS last_login
FROM admin_security.app_user u
JOIN master_data.enum_value ev ON ev.id = u.account_status_id
LEFT JOIN admin_security.user_role ur ON ur.app_user_id = u.id AND ur.is_active = true
LEFT JOIN admin_security.role r ON r.id = ur.role_id
WHERE u.deleted_at IS NULL
GROUP BY u.id, u.full_name, u.email, ev.enum_code, u.last_login_at, u.created_at
ORDER BY u.id LIMIT 100;
""")

        audit_logs = q("""
SELECT id, to_char(occurred_at,'DD/MM/YYYY HH24:MI:SS') AS occurred_at,
       actor_user_id, COALESCE(actor_role_code,'system') AS role_code,
       action_code, target_schema || '.' || target_table AS target, outcome_code
FROM admin_security.audit_log
ORDER BY occurred_at DESC LIMIT 80;
""")

        audit_actions = q("""
SELECT action_code, outcome_code, count(*) AS cnt
FROM admin_security.audit_log
GROUP BY action_code, outcome_code
ORDER BY cnt DESC;
""")

        gig_list = q("""
SELECT gig_assignment_id, external_handoff_ref, gig_title, organisation_name,
       gig_worker_name, estimated_amount, total_reconciled_amount, projected_amount
FROM reporting_views.vw_gig_earnings_reconciliation
ORDER BY gig_assignment_id LIMIT 25;
""")

        languages = q("""
SELECT l.language_name, l.native_name, count(cp.id) AS cnt
FROM master_data.language l
LEFT JOIN profile.candidate_profile cp ON cp.preferred_language_id = l.id AND cp.deleted_at IS NULL
GROUP BY l.id, l.language_name, l.native_name
ORDER BY cnt DESC;
""")

        payload = {
            "audit": audit,
            "kpis": kpis,
            "recruitment": rec,
            "financial": fin,
            "gig": gig,
            "subscriptions": subs_plan,
            "departments": depts,
            "recruiters": recruiters,
            "security_logins": sec_logins,
            "candidate_quality": cand_quality,
            "monthly_funnel": monthly_funnel,
            "monthly_revenue": monthly_revenue,
            "cat_funnel": cat_funnel,
            "geo": geo,
            "org_hiring": org_hiring,
            "users": users,
            "audit_logs": audit_logs,
            "audit_actions": audit_actions,
            "gig_list": gig_list,
            "languages": languages,
        }
        out = PLAT / "intel_data.json"
        out.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"SUCCESS: Exported {out} ({out.stat().st_size} bytes)", flush=True)
    finally:
        subprocess.run([str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "stop", "-m", "fast"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


if __name__ == "__main__":
    main()
