"""Builds App 2: Talentra Enterprise Super Admin Portal (clean light theme, port 5174)."""
import json
from pathlib import Path

ROOT = Path(r"C:\Users\H.Rehana\.gemini\antigravity\scratch\talentra_db")
data = json.loads((ROOT / "portal" / "portal_data.json").read_text(encoding="utf-8"))
embedded = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")

HTML = r"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1.0" />
<title>Talentra — Enterprise Super Admin Portal</title>
<style>
  :root {
    --bg: #f8fafc;
    --card: #ffffff;
    --border: #e2e8f0;
    --text: #0f172a;
    --muted: #64748b;
    --primary: #0f172a;
    --teal: #0d9488;
    --blue: #2563eb;
    --green: #059669;
    --amber: #d97706;
    --rose: #dc2626;
  }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: Inter, "Segoe UI", Roboto, sans-serif; background: var(--bg); color: var(--text); display: flex; min-height: 100vh; }
  aside {
    width: 226px; min-width: 226px; background: #fff; border-right: 1px solid var(--border);
    display: flex; flex-direction: column; position: sticky; top: 0; height: 100vh;
  }
  .brand { padding: 18px 20px; font-size: 18px; font-weight: 800; letter-spacing: -0.03em; border-bottom: 1px solid var(--border); display: flex; justify-content: space-between; align-items: center; }
  nav { padding: 12px 10px; flex: 1; }
  .nav-btn {
    display: flex; align-items: center; gap: 10px; width: 100%; background: none; border: 0;
    color: #475569; padding: 9px 12px; border-radius: 8px; font-size: 13.5px; cursor: pointer;
    text-align: left; margin-bottom: 2px; font-weight: 500;
  }
  .nav-btn:hover { background: #f1f5f9; color: var(--text); }
  .nav-btn.active { background: #eff6ff; color: var(--blue); font-weight: 600; }
  .side-bottom { border-top: 1px solid var(--border); padding: 12px 14px; }
  .side-bottom a { display: block; padding: 7px 10px; font-size: 12.5px; color: var(--muted); text-decoration: none; border-radius: 6px; }
  .side-bottom a:hover { background: #f1f5f9; color: var(--text); }

  main { flex: 1; min-width: 0; display: flex; flex-direction: column; }
  header {
    height: 56px; background: #fff; border-bottom: 1px solid var(--border);
    display: flex; align-items: center; justify-content: space-between; padding: 0 28px;
    position: sticky; top: 0; z-index: 10;
  }
  .crumb { font-size: 13px; color: var(--muted); }
  .crumb strong { color: var(--text); }
  .avatar-row { display: flex; align-items: center; gap: 10px; font-size: 12.5px; }
  .avatar { width: 32px; height: 32px; border-radius: 999px; background: #0f172a; color: #fff; display: grid; place-items: center; font-weight: 700; font-size: 12px; }

  .wrap { padding: 24px 28px 40px; max-width: 1320px; width: 100%; }
  .page { display: none; }
  .page.active { display: block; }
  .top-row { display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 14px; margin-bottom: 20px; }
  h1 { margin: 0; font-size: 22px; font-weight: 700; letter-spacing: -0.02em; }
  .subtitle { margin: 4px 0 0; font-size: 13px; color: var(--muted); }
  .seg { display: inline-flex; background: #fff; border: 1px solid var(--border); border-radius: 8px; overflow: hidden; }
  .seg button { border: 0; background: none; padding: 6px 11px; font-size: 12px; color: #475569; cursor: pointer; font-weight: 500; }
  .seg button.active { background: #0f172a; color: #fff; }

  .kpis { display: grid; grid-template-columns: repeat(auto-fit, minmax(215px, 1fr)); gap: 16px; margin-bottom: 20px; }
  .kpi { background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 18px 20px; }
  .kpi .l { font-size: 12px; color: var(--muted); font-weight: 500; }
  .kpi .v { font-size: 28px; font-weight: 700; margin-top: 6px; letter-spacing: -0.025em; font-variant-numeric: tabular-nums; }
  .kpi .s { font-size: 12px; color: var(--muted); margin-top: 4px; }

  .grid-main { display: grid; grid-template-columns: 1.45fr 1fr; gap: 16px; margin-bottom: 16px; }
  .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px; }
  .card { background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 20px; margin-bottom: 16px; }
  .card h2 { margin: 0 0 3px; font-size: 15px; font-weight: 700; }
  .card .hint { margin: 0 0 14px; font-size: 12px; color: var(--muted); }
  .badge { display: inline-block; padding: 3px 9px; border-radius: 999px; font-size: 11px; font-weight: 600; text-transform: uppercase; letter-spacing: .02em; }
  .badge.active, .badge.verified, .badge.success, .badge.paid { background: #dcfce7; color: #166534; }
  .badge.suspended, .badge.denied, .badge.revoked, .badge.failed { background: #fee2e2; color: #991b1b; }
  .badge.pending { background: #fef3c7; color: #92400e; }

  .btn-sm { padding: 5px 11px; border-radius: 6px; font-size: 12px; font-weight: 600; cursor: pointer; border: 1px solid #fecaca; background: #fff; color: #b91c1c; }
  .btn-sm:hover { background: #fef2f2; }
  .btn-sm.ok { border-color: #bbf7d0; color: #15803d; }
  .btn-sm.ok:hover { background: #f0fdf4; }

  .filters { display: flex; gap: 10px; margin-bottom: 14px; flex-wrap: wrap; }
  input[type=search], select { padding: 8px 12px; border: 1px solid var(--border); border-radius: 8px; font-size: 13px; background: #fff; min-width: 240px; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; }
  th, td { padding: 11px 10px; border-bottom: 1px solid #f1f5f9; text-align: left; }
  th { font-size: 11px; color: var(--muted); text-transform: uppercase; letter-spacing: .04em; background: #f8fafc; }
  td.num, th.num { text-align: right; font-variant-numeric: tabular-nums; }
  tr:hover td { background: #f8fafc; }

  .f-row { display: grid; grid-template-columns: 100px 1fr 125px; align-items: center; gap: 10px; margin-bottom: 11px; font-size: 13px; }
  .f-track { height: 10px; background: #f1f5f9; border-radius: 999px; overflow: hidden; }
  .f-fill { height: 100%; border-radius: 999px; }
  .toast {
    position: fixed; right: 24px; bottom: 24px; background: #0f172a; color: #fff;
    padding: 10px 16px; border-radius: 8px; font-size: 13px; display: none; z-index: 99; box-shadow: 0 10px 25px rgba(0,0,0,.18);
  }
  @media (max-width: 960px) { .grid-main, .grid-2 { grid-template-columns: 1fr; } }
</style>
</head>
<body>
<aside>
  <div class="brand"><span>Talentra</span><span style="font-size:11px;color:#64748b;font-weight:600">PG19</span></div>
  <nav>
    <button class="nav-btn active" data-page="dashboard">⊞ Dashboard</button>
    <button class="nav-btn" data-page="users">♙ Users</button>
    <button class="nav-btn" data-page="orgs">▤ Organisations</button>
    <button class="nav-btn" data-page="consultancies">⛨ Consultancies</button>
    <button class="nav-btn" data-page="analytics">◔ Analytics</button>
    <button class="nav-btn" data-page="subs">▭ Subscriptions</button>
    <button class="nav-btn" data-page="gig">◈ Gig Marketplace</button>
    <button class="nav-btn" data-page="security">⚿ Security</button>
    <button class="nav-btn" data-page="audit">◷ Audit Logs</button>
  </nav>
  <div class="side-bottom">
    <a href="http://localhost:5173" target="_blank">↗ Open DB Studio (:5173)</a>
  </div>
</aside>

<main>
  <header>
    <div class="crumb">Super Admin &rsaquo; <strong id="crumb-title">Dashboard</strong></div>
    <div class="avatar-row">
      <div style="text-align:right"><div style="font-weight:600">Talentra Admin</div><div style="color:#64748b;font-size:11px">admin@talentra.example.com</div></div>
      <div class="avatar">TA</div>
    </div>
  </header>

  <div class="wrap">
    <!-- DASHBOARD -->
    <section id="page-dashboard" class="page active">
      <div class="top-row">
        <div>
          <h1>Super Admin Dashboard</h1>
          <p class="subtitle">Interactive executive analytics backed live by PostgreSQL 19 operational &amp; analytics warehouse.</p>
        </div>
        <div class="seg" id="period-seg">
          <button>Q1</button><button>Q2</button><button>Q3</button><button>Q4</button><button class="active">All 2026</button>
        </div>
      </div>
      <div class="kpis" id="dash-kpis"></div>
      <div class="grid-main">
        <div class="card">
          <h2>Monthly Hiring Funnel Trend</h2>
          <p class="hint">Submitted &middot; Shortlisted &middot; Interviews &middot; Hires (2026)</p>
          <div id="dash-area"></div>
        </div>
        <div class="card">
          <div style="display:flex;justify-content:space-between;align-items:center">
            <div><h2>Conversion Funnel</h2><p class="hint">Stage volume across all applications</p></div>
            <span class="badge active" id="hire-rate-pill"></span>
          </div>
          <div id="dash-funnel"></div>
        </div>
      </div>
    </section>

    <!-- USERS -->
    <section id="page-users" class="page">
      <div class="top-row"><div><h1>Platform Users</h1><p class="subtitle">Searchable user directory across the platform. Actions sync live when connected via <code>start_talentra_apps.ps1</code>.</p></div></div>
      <div class="card">
        <div class="filters">
          <input type="search" id="user-search" placeholder="Search email or display name..." />
          <select id="user-status"><option value="">All statuses</option><option value="active">Active</option><option value="suspended">Suspended</option></select>
        </div>
        <div style="overflow-x:auto;"><table id="user-table"></table></div>
      </div>
    </section>

    <!-- ORGS -->
    <section id="page-orgs" class="page">
      <div class="top-row"><div><h1>Organisations</h1><p class="subtitle">Employers, staffing agencies, clients, and campus institutions.</p></div></div>
      <div class="card">
        <div class="filters"><input type="search" id="org-search" placeholder="Search organisation or city..." /></div>
        <div style="overflow-x:auto;"><table id="org-table"></table></div>
      </div>
    </section>

    <!-- CONSULTANCIES -->
    <section id="page-consultancies" class="page">
      <div class="top-row"><div><h1>Consultancies &amp; Sourcing</h1><p class="subtitle">Freelance recruiters restricted by RLS &amp; trigger to <code>is_open_to_consultants = true</code> jobs.</p></div></div>
      <div class="card"><div style="overflow-x:auto;"><table id="cons-table"></table></div></div>
    </section>

    <!-- ANALYTICS -->
    <section id="page-analytics" class="page">
      <div class="top-row"><div><h1>Platform Analytics</h1><p class="subtitle">Deep hiring funnel trend, stage mix donut, and multilingual candidate reach.</p></div></div>
      <div class="kpis" id="an-kpis"></div>
      <div class="grid-main">
        <div class="card"><h2>Monthly Hiring Funnel Trend</h2><p class="hint">Interactive area trend (2026)</p><div id="an-area"></div></div>
        <div class="card"><h2>Funnel Stage Mix</h2><p class="hint">Proportional breakdown across pipeline stages</p><div id="an-donut" style="display:flex;flex-direction:column;align-items:center"></div></div>
      </div>
      <div class="card"><h2>Multilingual Reach (UTF-8)</h2><p class="hint">Preferred candidate UI languages</p><div id="an-langs"></div></div>
    </section>

    <!-- SUBSCRIPTIONS -->
    <section id="page-subs" class="page">
      <div class="top-row"><div><h1>Subscriptions, Licences &amp; Wallets</h1><p class="subtitle">GiST-enforced non-overlapping subscription periods and append-only wallet balances.</p></div></div>
      <div class="card"><div style="overflow-x:auto;"><table id="sub-table"></table></div></div>
    </section>

    <!-- GIG MARKETPLACE -->
    <section id="page-gig" class="page">
      <div class="top-row"><div><h1>Gig Marketplace</h1><p class="subtitle">External fulfilment boundary — reconciled earnings (estimated / total / projected).</p></div></div>
      <div class="card"><div style="overflow-x:auto;"><table id="gig-table"></table></div></div>
    </section>

    <!-- SECURITY -->
    <section id="page-security" class="page">
      <div class="top-row"><div><h1>Security, Devices &amp; Blocking</h1><p class="subtitle">Active concurrent device sessions (Rule 9) and candidate block list (RLS).</p></div></div>
      <div class="grid-2">
        <div class="card"><h2>Active Device Sessions</h2><table id="sess-table"></table></div>
        <div class="card"><h2>Candidate Block List (RLS)</h2><table id="blk-table"></table></div>
      </div>
    </section>

    <!-- AUDIT LOGS -->
    <section id="page-audit" class="page">
      <div class="top-row"><div><h1>Audit Logs (Append-Only)</h1><p class="subtitle">Protected by PostgreSQL <code>fn_prevent_mutation()</code> trigger — UPDATE/DELETE forbidden.</p></div></div>
      <div class="card"><div style="overflow-x:auto;"><table id="audit-table"></table></div></div>
    </section>
  </div>
</main>
<div class="toast" id="toast"></div>

<script id="portal-data" type="application/json">__EMBEDDED__</script>
<script>
const P = JSON.parse(document.getElementById("portal-data").textContent);
const fmt = n => Number(n).toLocaleString("en-IN");
const fmtINR = n => "₹" + Number(n).toLocaleString("en-IN", { maximumFractionDigits: 0 });
const API_BASE = location.protocol.startsWith("http") ? "" : null;

function toast(msg) {
  const el = document.getElementById("toast");
  el.textContent = msg; el.style.display = "block";
  clearTimeout(window._tt); window._tt = setTimeout(() => el.style.display = "none", 3200);
}

// Nav
document.querySelectorAll(".nav-btn").forEach(btn => {
  btn.addEventListener("click", () => {
    document.querySelectorAll(".nav-btn").forEach(b => b.classList.remove("active"));
    document.querySelectorAll(".page").forEach(p => p.classList.remove("active"));
    btn.classList.add("active");
    document.getElementById("page-" + btn.dataset.page).classList.add("active");
    document.getElementById("crumb-title").textContent = btn.textContent.trim().slice(2).trim();
  });
});

// KPIs
const k = P.kpis;
document.getElementById("dash-kpis").innerHTML = [
  ["Registered Users", fmt(k.registered_users), "Active platform identities"],
  ["Candidate Profiles", fmt(k.candidate_profiles), fmt(k.multilingual_candidates) + " multilingual UTF-8"],
  ["Organisations", fmt(k.organisations), fmt(k.consultancies) + " consultancies"],
  ["Job Requirements", fmt(k.job_requirements), fmt(k.consultant_open_jobs) + " open to consultants"],
].map(([l,v,s]) => `<div class="kpi"><div class="l">${l}</div><div class="v">${v}</div><div class="s">${s}</div></div>`).join("");

const totalApps = Math.max(Number(k.applications), 1);
const hired = Number((P.funnel.find(r => r.stage_code === "joined") || {}).total_applications || 0);
const shortlisted = Number((P.funnel.find(r => r.stage_code === "shortlisted") || {}).total_applications || 0);
const interviewed = Number((P.funnel.find(r => r.stage_code === "interviewed") || {}).total_applications || 0);
document.getElementById("hire-rate-pill").textContent = "Hire: " + (hired/totalApps*100).toFixed(1) + "%";

document.getElementById("an-kpis").innerHTML = [
  ["Total Applications", fmt(totalApps), "Partitioned across 2026"],
  ["Shortlisted", (shortlisted/totalApps*100).toFixed(1) + "%", fmt(shortlisted) + " candidates"],
  ["Interviewed", (interviewed/totalApps*100).toFixed(1) + "%", fmt(interviewed) + " candidates"],
  ["Joined / Hired", (hired/totalApps*100).toFixed(1) + "%", fmt(hired) + " hires"],
].map(([l,v,s]) => `<div class="kpi"><div class="l">${l}</div><div class="v">${v}</div><div class="s">${s}</div></div>`).join("");

// Smooth Area Chart SVG
function drawArea(elId, rows) {
  const w = 680, h = 250, p = { l: 48, r: 16, t: 18, b: 32 };
  const maxY = Math.max(...rows.map(r => Number(r.submitted)), 1) * 1.12;
  const xs = i => p.l + (rows.length > 1 ? i / (rows.length - 1) : 0.5) * (w - p.l - p.r);
  const ys = v => h - p.b - (Number(v) / maxY) * (h - p.t - p.b);

  function series(key, stroke, fill) {
    const pts = rows.map((r, i) => `${xs(i).toFixed(1)},${ys(r[key]).toFixed(1)}`).join(" ");
    const area = `${xs(0).toFixed(1)},${h-p.b} ${pts} ${xs(rows.length-1).toFixed(1)},${h-p.b}`;
    return `<polygon points="${area}" fill="${fill}" /><polyline points="${pts}" fill="none" stroke="${stroke}" stroke-width="2.2" stroke-linejoin="round" />`;
  }
  const labels = rows.map((r, i) => i % 2 === 0 || rows.length <= 6 ? `<text x="${xs(i)}" y="${h-10}" font-size="10" fill="#64748b" text-anchor="middle">${r.period.slice(2)}</text>` : "").join("");
  document.getElementById(elId).innerHTML = `
    <svg viewBox="0 0 ${w} ${h}" style="width:100%;height:auto">
      <line x1="${p.l}" y1="${h-p.b}" x2="${w-p.r}" y2="${h-p.b}" stroke="#e2e8f0"/>
      <text x="${p.l-6}" y="${p.t+4}" font-size="10" fill="#64748b" text-anchor="end">${Math.round(maxY/1000)}k</text>
      <text x="${p.l-6}" y="${ys(maxY/2)}" font-size="10" fill="#64748b" text-anchor="end">${Math.round(maxY/2000)}k</text>
      <text x="${p.l-6}" y="${h-p.b}" font-size="10" fill="#64748b" text-anchor="end">0</text>
      ${series("submitted", "#0f172a", "rgba(15,23,42,0.08)")}
      ${series("shortlisted", "#2563eb", "rgba(37,99,235,0.12)")}
      ${series("interviews", "#0d9488", "rgba(13,148,136,0.12)")}
      ${series("hires", "#059669", "rgba(5,150,105,0.15)")}
      ${labels}
    </svg>`;
}
drawArea("dash-area", P.monthly_funnel);
drawArea("an-area", P.monthly_funnel);

// Period filter
document.querySelectorAll("#period-seg button").forEach(btn => {
  btn.addEventListener("click", () => {
    document.querySelectorAll("#period-seg button").forEach(b => b.classList.remove("active"));
    btn.classList.add("active");
    const t = btn.textContent;
    const filtered = t === "Q1" ? P.monthly_funnel.filter(r => ["01","02","03"].includes(r.period.slice(5)))
      : t === "Q2" ? P.monthly_funnel.filter(r => ["04","05","06"].includes(r.period.slice(5)))
      : t === "Q3" ? P.monthly_funnel.filter(r => ["07","08","09"].includes(r.period.slice(5)))
      : t === "Q4" ? P.monthly_funnel.filter(r => ["10","11","12"].includes(r.period.slice(5)))
      : P.monthly_funnel;
    drawArea("dash-area", filtered.length ? filtered : P.monthly_funnel);
  });
});

// Conversion Funnel bars
const fColors = ["#0f172a", "#2563eb", "#0d9488", "#d97706", "#059669", "#dc2626"];
const maxF = Math.max(...P.funnel.map(r => Number(r.total_applications)), 1);
document.getElementById("dash-funnel").innerHTML = P.funnel.map((r, i) => {
  const v = Number(r.total_applications);
  return `<div class="f-row"><div style="font-weight:600;text-transform:capitalize">${r.stage_code}</div>
    <div class="f-track"><div class="f-fill" style="width:${(v/maxF*100).toFixed(1)}%;background:${fColors[i%fColors.length]}"></div></div>
    <div style="text-align:right;font-variant-numeric:tabular-nums;color:#475569">${fmt(v)} (${(v/totalApps*100).toFixed(1)}%)</div></div>`;
}).join("");

// Donut Chart (Analytics)
(function drawDonut() {
  const items = P.funnel.filter(r => r.stage_code !== "applied");
  const tot = items.reduce((s, r) => s + Number(r.total_applications), 0) || 1;
  let acc = 0; const r = 72, cx = 100, cy = 100, circ = 2 * Math.PI * r;
  const cols = ["#2563eb","#0d9488","#d97706","#059669","#dc2626"];
  const segs = items.map((it, i) => {
    const frac = Number(it.total_applications) / tot;
    const dash = `${(frac*circ).toFixed(2)} ${circ.toFixed(2)}`;
    const off = (-acc * circ).toFixed(2);
    acc += frac;
    return `<circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="${cols[i%cols.length]}" stroke-width="26" stroke-dasharray="${dash}" stroke-dashoffset="${off}" transform="rotate(-90 ${cx} ${cy})"/>`;
  }).join("");
  const leg = items.map((it, i) => `<span style="font-size:12px;margin:0 8px"><i style="display:inline-block;width:9px;height:9px;border-radius:2px;background:${cols[i%cols.length]};margin-right:4px"></i>${it.stage_code}</span>`).join("");
  document.getElementById("an-donut").innerHTML = `<svg viewBox="0 0 200 200" width="210" height="210">${segs}<text x="100" y="96" text-anchor="middle" font-size="11" fill="#64748b">Total</text><text x="100" y="114" text-anchor="middle" font-size="16" font-weight="700" fill="#0f172a">${Math.round(tot/1000)}k</text></svg><div style="margin-top:8px;text-align:center">${leg}</div>`;
})();

// Languages bars
const maxL = Math.max(...P.languages.map(l => Number(l.candidate_count)), 1);
document.getElementById("an-langs").innerHTML = P.languages.map((l, i) =>
  `<div class="f-row" style="grid-template-columns:160px 1fr 90px"><div>${l.language_name} (${l.native_name})</div><div class="f-track"><div class="f-fill" style="width:${(Number(l.candidate_count)/maxL*100).toFixed(1)}%;background:${fColors[i%fColors.length]}"></div></div><div style="text-align:right">${fmt(l.candidate_count)}</div></div>`
).join("");

// Users table + live toggle action
function renderUsers() {
  const q = document.getElementById("user-search").value.toLowerCase();
  const st = document.getElementById("user-status").value;
  const rows = P.users.filter(u => (!q || `${u.full_name} ${u.email}`.toLowerCase().includes(q)) && (!st || u.account_status === st));
  document.getElementById("user-table").innerHTML = `<thead><tr><th>User</th><th>Roles</th><th>Status</th><th>Last Login</th><th class="num">Action</th></tr></thead><tbody>` +
    rows.slice(0,50).map(u => `<tr>
      <td><div style="font-weight:600">${u.full_name}</div><div style="font-size:11.5px;color:#64748b">#${u.id} &middot; ${u.email}</div></td>
      <td style="font-size:11.5px;text-transform:uppercase;color:#475569">${u.roles}</td>
      <td><span class="badge ${u.account_status}">${u.account_status}</span></td>
      <td style="font-size:12px;color:#475569">${u.last_login}</td>
      <td class="num"><button class="btn-sm ${u.account_status==='suspended'?'ok':''}" onclick="toggleUser(${u.id},'${u.account_status==='suspended'?'active':'suspended'}')">${u.account_status==='suspended'?'Activate':'Suspend'}</button></td>
    </tr>`).join("") + `</tbody>`;
}
window.toggleUser = async (id, nextStatus) => {
  const u = P.users.find(x => Number(x.id) === Number(id));
  if (API_BASE !== null) {
    try {
      const res = await fetch("/api/users/" + id + "/status", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ status: nextStatus }) });
      if (res.ok) { u.account_status = nextStatus; renderUsers(); toast(`Updated user #${id} → ${nextStatus.toUpperCase()} in PostgreSQL!`); return; }
    } catch (_) {}
  }
  u.account_status = nextStatus; renderUsers(); toast(`Updated user #${id} → ${nextStatus.toUpperCase()} (snapshot mode)`);
};
renderUsers();
document.getElementById("user-search").addEventListener("input", renderUsers);
document.getElementById("user-status").addEventListener("change", renderUsers);

// Orgs
function renderOrgs() {
  const q = document.getElementById("org-search").value.toLowerCase();
  const rows = P.organisations.filter(o => !q || `${o.organisation_name} ${o.hq_city}`.toLowerCase().includes(q));
  document.getElementById("org-table").innerHTML = `<thead><tr><th>Organisation</th><th>Type</th><th>HQ City</th><th>Tax ID</th><th>Verified</th><th class="num">Recruiters</th><th class="num">Jobs</th></tr></thead><tbody>` +
    rows.map(o => `<tr><td><strong>${o.organisation_name}</strong><div style="font-size:11px;color:#64748b">${o.industry_name}</div></td><td>${o.org_type}</td><td>${o.hq_city}</td><td><code>${o.tax_id_masked}</code></td><td><span class="badge ${o.verification_status}">${o.verification_status}</span></td><td class="num">${o.recruiters}</td><td class="num">${o.active_jobs}</td></tr>`).join("") + `</tbody>`;
}
renderOrgs();
document.getElementById("org-search").addEventListener("input", renderOrgs);

// Consultancies
document.getElementById("cons-table").innerHTML = `<thead><tr><th>Agency</th><th>Owner</th><th>Commission</th><th>Verified</th><th class="num">Sourcing Requests</th></tr></thead><tbody>` +
  P.consultancies.map(c => `<tr><td><strong>${c.agency_name}</strong></td><td>${c.full_name}<div style="font-size:11px;color:#64748b">${c.email}</div></td><td>${c.commission_rate_pct}%</td><td><span class="badge ${c.verification_status}">${c.verification_status}</span></td><td class="num">${c.total_requests}</td></tr>`).join("") + `</tbody>`;

// Subscriptions
document.getElementById("sub-table").innerHTML = `<thead><tr><th>Account</th><th>Plan</th><th>Licence</th><th>Period</th><th>Devices/User</th><th class="num">Wallet</th><th>Status</th></tr></thead><tbody>` +
  P.subscriptions.map(s => `<tr><td><strong>${s.account_name}</strong></td><td><code>${s.plan_code}</code></td><td><code>${s.licence_key_token}</code></td><td>${s.start_date} → ${s.end_date}</td><td>${s.max_devices_per_user}</td><td class="num">${fmtINR(s.wallet_balance)}</td><td><span class="badge ${s.status_code}">${s.status_code}</span></td></tr>`).join("") + `</tbody>`;

// Gig
document.getElementById("gig-table").innerHTML = `<thead><tr><th>Handoff Ref</th><th>Gig Request</th><th>Organisation</th><th>Worker</th><th class="num">Estimated</th><th class="num">Reconciled</th><th class="num">Projected</th></tr></thead><tbody>` +
  P.gig_recon.map(g => `<tr><td><code>${g.external_handoff_ref}</code></td><td>${g.gig_title}</td><td>${g.organisation_name}</td><td>${g.gig_worker_name}</td><td class="num">${fmtINR(g.estimated_amount)}</td><td class="num" style="color:#059669;font-weight:700">${fmtINR(g.total_reconciled_amount)}</td><td class="num">${fmtINR(g.projected_amount)}</td></tr>`).join("") + `</tbody>`;

// Security
document.getElementById("sess-table").innerHTML = `<thead><tr><th>User</th><th>Device</th><th>Status</th><th>Expires</th></tr></thead><tbody>` +
  (P.sessions.map(s => `<tr><td>${s.full_name}</td><td>${s.device_name} (${s.platform_name})</td><td><span class="badge ${s.status_code}">${s.status_code}</span></td><td style="font-size:12px">${s.expires_at}</td></tr>`).join("") || `<tr><td colspan="4">No active sessions</td></tr>`) + `</tbody>`;
document.getElementById("blk-table").innerHTML = `<thead><tr><th>Blocker</th><th>Blocked</th><th>Scope</th><th>Reason</th></tr></thead><tbody>` +
  P.blocks.map(b => `<tr><td>${b.blocker_name}</td><td>${b.blocked_target}</td><td>${b.scope_code}</td><td>${b.reason_text}</td></tr>`).join("") + `</tbody>`;

// Audit
document.getElementById("audit-table").innerHTML = `<thead><tr><th>Time</th><th>Actor</th><th>Action</th><th>Target</th><th>Outcome</th><th>Detail</th></tr></thead><tbody>` +
  P.audit_logs.map(a => `<tr><td style="white-space:nowrap;font-size:12px">${a.occurred_at}</td><td>${a.actor_role_code} (#${a.actor_user_id})</td><td><code>${a.action_code}</code></td><td><code>${a.target}</code></td><td><span class="badge ${a.outcome_code}">${a.outcome_code}</span></td><td style="font-size:11px;color:#475569"><code>${a.detail}</code></td></tr>`).join("") + `</tbody>`;
</script>
</body>
</html>
"""

out = ROOT / "portal" / "index.html"
out.write_text(HTML.replace("__EMBEDDED__", embedded), encoding="utf-8")
print(f"Built Enterprise Portal UI: {out} ({out.stat().st_size} bytes)")
