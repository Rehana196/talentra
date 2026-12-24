"""
Exports live KPI, funnel, gig marketplace, multilingual, notification, licensing,
wallet, and benchmark aggregates from PostgreSQL 19 (talentra_db) into
dashboard/data.json so the Analytics Dashboard displays 100% real database data.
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
DASH_DIR = ROOT / "dashboard"
DASH_DIR.mkdir(parents=True, exist_ok=True)


def query_csv(sql: str):
    res = subprocess.run(
        [
            str(PG_BIN / "psql.exe"),
            "-h", "127.0.0.1", "-p", PORT, "-U", "postgres", "-d", DB_NAME,
            "-v", "ON_ERROR_STOP=1", "--csv", "-c", sql,
        ],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        encoding="utf-8",
        check=True,
    )
    return list(csv.DictReader(io.StringIO(res.stdout)))


def main():
    print("Starting PostgreSQL 19 cluster to export live analytics...", flush=True)
    subprocess.run(
        [str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "-l", str(PGLOG), "-w", "start"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True,
    )
    try:
        kpis = query_csv("""
SELECT
  (SELECT count(*) FROM profile.candidate_profile WHERE deleted_at IS NULL) AS candidates,
  (SELECT count(*) FROM profile.candidate_profile WHERE is_duplicate_flag = true) AS duplicate_candidates,
  (SELECT count(*) FROM profile.candidate_profile WHERE first_name ~ '[^\\x00-\\x7F]') AS multilingual_candidates,
  (SELECT count(*) FROM recruitment.job_requirement WHERE deleted_at IS NULL) AS jobs,
  (SELECT count(*) FROM recruitment.job_requirement WHERE is_open_to_consultants = true AND deleted_at IS NULL) AS consultant_open_jobs,
  (SELECT count(*) FROM recruitment.job_application WHERE deleted_at IS NULL) AS applications,
  (SELECT count(*) FROM gig_marketplace.gig_assignment) AS gig_assignments,
  (SELECT COALESCE(sum(total_reconciled_amount),0) FROM gig_marketplace.gig_external_earning) AS gig_reconciled_inr,
  (SELECT COALESCE(sum(cached_balance),0) FROM billing.wallet) AS wallet_balance_total,
  (SELECT count(*) FROM notifications.notification_delivery) AS notification_deliveries,
  (SELECT count(*) FROM organisation.organisation WHERE deleted_at IS NULL) AS organisations,
  (SELECT count(*) FROM admin_security.audit_log) AS audit_events;
""")[0]

        funnel = query_csv("""
SELECT stage_code, stage_order, total_applications
FROM reporting_views.vw_recruitment_pipeline
ORDER BY stage_order;
""")

        by_category = query_csv("""
SELECT job_category_code, stage_code, stage_order, total_applications
FROM analytics.mv_recruitment_pipeline
ORDER BY job_category_code, stage_order;
""")

        monthly_apps = query_csv("""
SELECT
  to_char(applied_at, 'YYYY-MM') AS month_key,
  count(*) AS total_apps,
  count(*) FILTER (WHERE current_stage_id = 5) AS joined_count,
  count(*) FILTER (WHERE current_stage_id = 2) AS shortlisted_count
FROM recruitment.job_application
WHERE deleted_at IS NULL
GROUP BY 1
ORDER BY 1;
""")

        candidates_by_city = query_csv("""
SELECT c.city_name, co.country_code, count(cp.id) AS candidate_count,
       round(avg(cp.profile_completion_pct)::numeric, 1) AS avg_completion
FROM profile.candidate_profile cp
JOIN master_data.city c ON c.id = cp.city_id
JOIN master_data.state s ON s.id = c.state_id
JOIN master_data.country co ON co.id = s.country_id
WHERE cp.deleted_at IS NULL
GROUP BY c.city_name, co.country_code
ORDER BY candidate_count DESC;
""")

        top_skills = query_csv("""
SELECT s.skill_name, s.skill_category, count(cs.id) AS candidate_count
FROM profile.candidate_skill cs
JOIN master_data.skill s ON s.id = cs.skill_id
GROUP BY s.skill_name, s.skill_category
ORDER BY candidate_count DESC
LIMIT 12;
""")

        gig_earnings = query_csv("""
SELECT gig_title, organisation_name, gig_worker_name,
       estimated_amount, total_reconciled_amount, projected_amount, currency_code
FROM reporting_views.vw_gig_earnings_reconciliation
ORDER BY total_reconciled_amount DESC
LIMIT 12;
""")

        notif_status = query_csv("""
SELECT ev.enum_code AS status_code, count(*) AS delivery_count
FROM notifications.notification_delivery nd
JOIN master_data.enum_value ev ON ev.id = nd.delivery_status_id
GROUP BY ev.enum_code
ORDER BY delivery_count DESC;
""")

        partitions = query_csv("""
SELECT tableoid::regclass::text AS partition_name, count(*) AS row_count
FROM recruitment.job_application
GROUP BY tableoid::regclass
ORDER BY partition_name;
""")

        languages = query_csv("""
SELECT l.language_name, l.native_name, l.language_code, count(cp.id) AS candidate_count
FROM master_data.language l
LEFT JOIN profile.candidate_profile cp ON cp.preferred_language_id = l.id AND cp.deleted_at IS NULL
GROUP BY l.id, l.language_name, l.native_name, l.language_code
ORDER BY candidate_count DESC;
""")

        bench_path = ROOT / "outputs" / "benchmark_results.json"
        benchmarks = json.loads(bench_path.read_text(encoding="utf-8")) if bench_path.exists() else {}

        payload = {
            "kpis": {k: float(v) if "." in str(v) else int(v) for k, v in kpis.items()},
            "funnel": funnel,
            "by_category": by_category,
            "monthly_apps": monthly_apps,
            "candidates_by_city": candidates_by_city,
            "top_skills": top_skills,
            "gig_earnings": gig_earnings,
            "notif_status": notif_status,
            "partitions": partitions,
            "languages": languages,
            "benchmarks": benchmarks.get("benchmarks", []),
            "index_before_after": benchmarks.get("index_before_after", []),
            "sizes": benchmarks.get("sizes", {}),
        }

        out_file = DASH_DIR / "data.json"
        out_file.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"Exported live analytics to {out_file} ({out_file.stat().st_size} bytes)", flush=True)
    finally:
        subprocess.run(
            [str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "stop", "-m", "fast"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )


if __name__ == "__main__":
    main()
