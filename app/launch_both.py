"""
Single-command live launcher for BOTH Talentra web apps backed by PostgreSQL 19:
  - http://localhost:5173  -> Talentra DB Visualization Studio (Dark theme)
  - http://localhost:5174  -> Talentra Login + 8-Category Executive Intelligence Platform
"""
import functools
import json
import subprocess
import threading
import time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(r"C:\Users\H.Rehana\.gemini\antigravity\scratch\talentra_db")
PG_BIN = Path(r"C:\Program Files\PostgreSQL\19\bin")
PGDATA = ROOT / ".pgdata"
PGLOG = ROOT / "outputs" / "pg_server.log"
PGPORT = "55439"
DB_NAME = "talentra_db"


def pg_exec(sql: str):
    return subprocess.run(
        [str(PG_BIN / "psql.exe"), "-h", "127.0.0.1", "-p", PGPORT, "-U", "postgres", "-d", DB_NAME,
         "-v", "ON_ERROR_STOP=1", "-c", sql],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, check=True,
    )


class PlatformHandler(SimpleHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode("utf-8") if length else "{}"
        body = json.loads(raw)

        if self.path == "/api/auth/login":
            email = body.get("email", "").replace("'", "").strip().lower()
            role = body.get("role", "guest").replace("'", "").strip()
            sql = (
                f"INSERT INTO licensing.login_attempt (attempted_email, device_identifier, outcome_code) "
                f"VALUES ('{email}', 'web-browser-session', 'success'); "
                f"INSERT INTO admin_security.audit_log (actor_role_code, action_code, target_schema, target_table, outcome_code, detail_payload) "
                f"VALUES ('{role}', 'user_login', 'admin_security', 'app_user', 'success', jsonb_build_object('email', '{email}'));"
            )
            try:
                pg_exec(sql)
                self._json(200, {"ok": True, "email": email, "role": role})
            except Exception as exc:
                self._json(500, {"ok": False, "error": str(exc)})
            return

        if self.path.startswith("/api/users/") and self.path.endswith("/status"):
            uid = self.path.split("/")[3]
            if not uid.isdigit():
                self.send_error(400, "Invalid user id")
                return
            status = body.get("status", "active")
            if status not in ("active", "suspended"):
                self.send_error(400, "Invalid status")
                return
            sql = (
                f"UPDATE admin_security.app_user "
                f"SET account_status_id = stored_procedures.fn_enum_id('account_status', '{status}') "
                f"WHERE id = {int(uid)}; "
                f"INSERT INTO admin_security.audit_log (actor_user_id, actor_role_code, action_code, target_schema, target_table, target_record_id, outcome_code, detail_payload) "
                f"VALUES (1, 'super_admin', 'user_status_changed', 'admin_security', 'app_user', {int(uid)}, 'success', jsonb_build_object('new_status', '{status}'));"
            )
            try:
                pg_exec(sql)
                self._json(200, {"ok": True, "id": int(uid), "status": status})
            except Exception as exc:
                self._json(500, {"ok": False, "error": str(exc)})
            return

        self.send_error(404)

    def _json(self, code, payload):
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(payload).encode("utf-8"))

    def log_message(self, format, *args):
        pass


class StudioHandler(SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass


def main():
    pid_file = PGDATA / "postmaster.pid"
    if pid_file.exists():
        st = subprocess.run([str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "status"],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if st.returncode != 0:
            pid_file.unlink(missing_ok=True)

    print("Starting PostgreSQL 19 (localhost:55439)...", flush=True)
    subprocess.run(
        [str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "-l", str(PGLOG), "-w", "start"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False,
    )
    studio_handler = functools.partial(StudioHandler, directory=str(ROOT / "studio"))
    platform_handler = functools.partial(PlatformHandler, directory=str(ROOT / "platform"))

    s1 = ThreadingHTTPServer(("127.0.0.1", 5173), studio_handler)
    s2 = ThreadingHTTPServer(("127.0.0.1", 5174), platform_handler)

    threading.Thread(target=s1.serve_forever, daemon=True).start()
    threading.Thread(target=s2.serve_forever, daemon=True).start()

    print("", flush=True)
    print("==================================================================", flush=True)
    print("  TALENTRA LIVE WEB APPS ARE RUNNING!", flush=True)
    print("  1) DB Visualization Studio          : http://localhost:5173", flush=True)
    print("  2) Login + Executive Intel Platform : http://localhost:5174", flush=True)
    print("  Press Ctrl+C to stop servers.", flush=True)
    print("==================================================================", flush=True)
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\nStopping servers...", flush=True)
        s1.shutdown()
        s2.shutdown()
        subprocess.run(
            [str(PG_BIN / "pg_ctl.exe"), "-D", str(PGDATA), "stop", "-m", "fast"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )


if __name__ == "__main__":
    main()
