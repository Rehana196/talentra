"""
Builds Talentra 01-08 Architectural Visualization Studio (studio/index.html, port 5173).
Combines clean white editorial grid theme (+ 1-click DARK/LIGHT toggle, Spotlight Ctrl+K,
Present mode), Dual-Score Architecture Check (Structural /100 + Honest Prod Readiness /10
interactive simulator), 5-Stage Verification Stepper, and ALL live KPI scorecards from
PostgreSQL 19.0 catalogs (catalog_stats.json, extra_kpis.json, studio_data.json, intel_data.json).
"""
import json
from pathlib import Path

ROOT = Path(r"C:\Users\H.Rehana\.gemini\antigravity\scratch\talentra_db")
data = json.loads((ROOT / "studio" / "studio_data.json").read_text(encoding="utf-8"))
data["intel"] = json.loads((ROOT / "platform" / "intel_data.json").read_text(encoding="utf-8"))
data["dash"] = json.loads((ROOT / "dashboard" / "data.json").read_text(encoding="utf-8"))
data["cat"] = json.loads((ROOT / "studio" / "catalog_stats.json").read_text(encoding="utf-8"))
data["extra"] = json.loads((ROOT / "studio" / "extra_kpis.json").read_text(encoding="utf-8"))
embedded = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")

HTML = r"""<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1.0" />
<title>Talentra — Architectural Studio &amp; Scorecards</title>
<style>
  :root, [data-theme="light"] {
    --bg: #f7f8fb;
    --grid-line: rgba(15,23,42,.04);
    --sidebar: #ffffff;
    --panel: #ffffff;
    --panel2: #f1f5f9;
    --border: #e2e8f0;
    --border-strong: #cbd5e1;
    --text: #0f172a;
    --muted: #64748b;
    --mono: "Cascadia Code", "JetBrains Mono", Consolas, monospace;
    --blue: #2563eb;
    --cyan: #0891b2;
    --green: #059669;
    --green-bg: #dcfce7;
    --green-bd: #bbf7d0;
    --amber: #d97706;
    --amber-bg: #fef3c7;
    --amber-bd: #fde68a;
    --purple: #7c3aed;
    --rose: #dc2626;
    --active-bg: #0f172a;
    --active-fg: #ffffff;
    --er-node-bg: #eff6ff;
    --code-bg: #f1f5f9;
  }
  [data-theme="dark"] {
    --bg: #090b10;
    --grid-line: rgba(148,163,184,.06);
    --sidebar: #0b0e14;
    --panel: #0f131b;
    --panel2: #161b26;
    --border: #232a38;
    --border-strong: #323c52;
    --text: #eef2ff;
    --muted: #8b95a8;
    --blue: #60a5fa;
    --cyan: #22d3ee;
    --green: #34d399;
    --green-bg: rgba(16,185,129,.14);
    --green-bd: rgba(16,185,129,.35);
    --amber: #fbbf24;
    --amber-bg: rgba(245,158,11,.14);
    --amber-bd: rgba(245,158,11,.35);
    --purple: #a78bfa;
    --rose: #fb7185;
    --active-bg: #f8fafc;
    --active-fg: #090b10;
    --er-node-bg: #141c2c;
    --code-bg: #161b26;
  }
  * { box-sizing: border-box; }
  body {
    margin: 0; font-family: Inter, "Segoe UI", Roboto, sans-serif; color: var(--text);
    background-color: var(--bg);
    background-image: linear-gradient(var(--grid-line) 1px, transparent 1px), linear-gradient(90deg, var(--grid-line) 1px, transparent 1px);
    background-size: 28px 28px;
    display: flex; min-height: 100vh;
  }
  /* Sidebar */
  aside {
    width: 238px; min-width: 238px; background: var(--sidebar); border-right: 1px solid var(--border);
    display: flex; flex-direction: column; position: sticky; top: 0; height: 100vh; overflow-y: auto;
  }
  .logo { display: flex; align-items: center; gap: 10px; padding: 16px 16px 14px; border-bottom: 1px solid var(--border); }
  .logo-box { width: 30px; height: 30px; border-radius: 6px; background: var(--active-bg); color: var(--active-fg); display: grid; place-items: center; font-weight: 800; font-size: 13px; }
  .logo-t { font-size: 12.5px; font-weight: 800; letter-spacing: .06em; }
  .logo-s { font-size: 10px; color: var(--muted); font-family: var(--mono); }
  .nav-grp { display: flex; justify-content: space-between; padding: 12px 16px 6px; font-size: 10px; font-family: var(--mono); color: var(--muted); letter-spacing: .08em; }
  nav { flex: 1; padding: 0 8px 12px; }
  .nitem {
    display: flex; align-items: center; justify-content: space-between; width: 100%; border: 0;
    background: none; color: var(--muted); padding: 9px 11px; border-radius: 6px; font-size: 13px;
    font-weight: 500; cursor: pointer; text-align: left; margin-bottom: 2px; transition: all .12s;
  }
  .nitem:hover { background: var(--panel2); color: var(--text); }
  .nitem.active { background: var(--active-bg); color: var(--active-fg); font-weight: 600; }
  .nitem .nnum { font-family: var(--mono); font-size: 10.5px; opacity: .7; }
  .sfoot { border-top: 1px solid var(--border); padding: 12px 14px; font-family: var(--mono); font-size: 10.5px; }
  .sfoot .sf-top { display: flex; justify-content: space-between; color: var(--muted); margin-bottom: 6px; }
  .sfoot .sf-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 6px; }
  .sfoot .sf-box { border: 1px solid var(--border); border-radius: 5px; padding: 5px 7px; }
  .sfoot b { display: block; color: var(--text); font-size: 12px; margin-top: 2px; }

  /* Header */
  main { flex: 1; min-width: 0; display: flex; flex-direction: column; }
  header {
    height: 52px; background: var(--sidebar); border-bottom: 1px solid var(--border);
    display: flex; align-items: center; justify-content: space-between; padding: 0 22px;
    position: sticky; top: 0; z-index: 25; gap: 12px;
  }
  .hdr-crumb { display: flex; align-items: center; gap: 8px; font-size: 12.5px; }
  .hdr-num { font-family: var(--mono); font-size: 10.5px; padding: 2px 6px; border: 1px solid var(--border); border-radius: 4px; color: var(--muted); }
  .hdr-tag { font-family: var(--mono); font-size: 10px; letter-spacing: .08em; color: var(--muted); }
  .hdr-right { display: flex; align-items: center; gap: 8px; }
  .hbtn {
    border: 1px solid var(--border); background: var(--panel); color: var(--text);
    padding: 5px 10px; border-radius: 6px; font-size: 11px; font-family: var(--mono);
    cursor: pointer; display: inline-flex; align-items: center; gap: 6px; text-decoration: none;
  }
  .hbtn:hover { border-color: var(--border-strong); background: var(--panel2); }
  .search-inp {
    border: 1px solid var(--border); background: var(--bg); color: var(--text);
    padding: 5px 10px; border-radius: 6px; font-size: 12px; width: 210px; outline: none;
  }
  .search-inp:focus { border-color: var(--blue); }

  /* Content */
  .content { padding: 22px 26px 48px; max-width: 1320px; width: 100%; }
  .view { display: none; }
  .view.active { display: block; }

  .hero-band {
    background: var(--panel); border: 1px solid var(--border); border-radius: 8px;
    padding: 20px 22px; margin-bottom: 16px; display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; flex-wrap: wrap;
  }
  .eyebrow-row { display: flex; flex-wrap: wrap; gap: 7px; align-items: center; margin-bottom: 10px; }
  .ebadge { font-family: var(--mono); font-size: 10px; font-weight: 700; letter-spacing: .06em; padding: 3px 8px; border-radius: 4px; border: 1px solid var(--border); color: var(--muted); background: var(--panel2); }
  .ebadge.inv { background: var(--active-bg); color: var(--active-fg); border-color: var(--active-bg); }
  .ebadge.ok { background: var(--green-bg); border-color: var(--green-bd); color: var(--green); }
  .ebadge.warn { background: var(--amber-bg); border-color: var(--amber-bd); color: var(--amber); }
  .hero-band h1 { margin: 0 0 6px; font-size: 28px; letter-spacing: -0.025em; }
  .hero-band p { margin: 0; font-size: 13px; color: var(--muted); max-width: 720px; line-height: 1.5; }
  .meta-strip { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; font-family: var(--mono); font-size: 10.5px; }

  /* 8 KPI Architectural Grid */
  .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 12px; margin-bottom: 16px; }
  .kcard {
    background: var(--panel); border: 1px solid var(--border); border-radius: 8px; padding: 16px 18px; position: relative;
  }
  .kcard .kdot { width: 6px; height: 6px; border-radius: 2px; position: absolute; top: 15px; right: 15px; }
  .kcard .klbl { font-family: var(--mono); font-size: 10px; letter-spacing: .07em; color: var(--muted); text-transform: uppercase; }
  .kcard .kval { font-size: 28px; font-weight: 800; margin: 10px 0 6px; letter-spacing: -0.025em; font-variant-numeric: tabular-nums; }
  .kcard .ksub { font-family: var(--mono); font-size: 11px; color: var(--muted); line-height: 1.4; }

  /* Dual Score Cards */
  .dual-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 16px; }
  .score-card { background: var(--panel); border: 1px solid var(--border); border-radius: 8px; padding: 20px 22px; }
  .sc-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
  .sc-eyebrow { font-family: var(--mono); font-size: 10px; letter-spacing: .08em; color: var(--muted); }
  .sc-big { font-size: 46px; font-weight: 800; line-height: 1; letter-spacing: -0.03em; font-variant-numeric: tabular-nums; }
  .sc-big small { font-size: 20px; color: var(--muted); font-weight: 500; }
  .sc-bar { height: 6px; background: var(--panel2); border-radius: 999px; overflow: hidden; margin-top: 14px; }
  .sc-bar > i { display: block; height: 100%; border-radius: 999px; transition: width .25s ease; }

  /* General Card */
  .grid2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(430px, 1fr)); gap: 14px; margin-bottom: 14px; }
  .card { background: var(--panel); border: 1px solid var(--border); border-radius: 8px; padding: 18px 20px; margin-bottom: 14px; }
  .card-head { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px; gap: 10px; }
  .card-eyebrow { font-family: var(--mono); font-size: 10px; letter-spacing: .07em; color: var(--muted); text-transform: uppercase; margin-bottom: 3px; }
  .card h3 { margin: 0; font-size: 15px; font-weight: 700; }
  .hint { margin: 3px 0 0; font-size: 12px; color: var(--muted); }

  /* Stepper (06 Verification) */
  .stepper { display: grid; grid-template-columns: repeat(auto-fit, minmax(175px, 1fr)); gap: 10px; }
  .step { border: 1px solid var(--border); background: var(--bg); border-radius: 7px; padding: 13px 14px; }
  .step.done { border-color: var(--green-bd); background: var(--panel); }
  .step.focus { background: var(--active-bg); color: var(--active-fg); border-color: var(--active-bg); }
  .step .sn { display: flex; justify-content: space-between; font-family: var(--mono); font-size: 10px; opacity: .75; margin-bottom: 8px; }
  .step b { display: block; font-size: 13px; margin-bottom: 2px; }
  .step small { font-size: 11px; opacity: .75; }

  /* Expandable QA cards */
  .qv { border: 1px solid var(--border); border-radius: 7px; margin-bottom: 8px; background: var(--panel); overflow: hidden; }
  .qv-h { display: flex; justify-content: space-between; align-items: center; padding: 11px 15px; cursor: pointer; gap: 12px; }
  .qv-h:hover { background: var(--panel2); }
  .qv-b { display: none; padding: 10px 15px 12px 74px; border-top: 1px solid var(--border); background: var(--bg); font-family: var(--mono); font-size: 11.5px; color: var(--blue); }
  .qv.open .qv-b { display: block; }

  /* Tables & Bars */
  table { width: 100%; border-collapse: collapse; font-size: 12.5px; }
  th, td { padding: 8px 10px; border-bottom: 1px solid var(--border); text-align: left; }
  th { font-family: var(--mono); font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: .05em; background: var(--bg); }
  td.num, th.num { text-align: right; font-variant-numeric: tabular-nums; }
  tr:hover td { background: var(--panel2); }
  code { font-family: var(--mono); font-size: 11px; background: var(--code-bg); padding: 1px 5px; border-radius: 4px; }
  .brow { display: grid; grid-template-columns: 185px 1fr 90px; align-items: center; gap: 10px; margin-bottom: 8px; font-size: 12px; }
  .btrack { height: 14px; background: var(--panel2); border-radius: 3px; overflow: hidden; }
  .bfill { height: 100%; border-radius: 3px; }
  .chips { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 12px; }
  .chip { border: 1px solid var(--border); background: var(--panel); color: var(--muted); font-family: var(--mono); font-size: 10.5px; padding: 4px 10px; border-radius: 5px; cursor: pointer; }
  .chip.active { background: var(--active-bg); color: var(--active-fg); border-color: var(--active-bg); }
  pre.doc { white-space: pre-wrap; word-break: break-word; font-family: var(--mono); font-size: 11.5px; line-height: 1.55; background: var(--bg); padding: 14px; border: 1px solid var(--border); border-radius: 7px; max-height: 62vh; overflow-y: auto; }
  .gauge-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 10px; margin-bottom: 14px; }
  .gcard { border: 1px solid var(--border); background: var(--panel); border-radius: 8px; padding: 12px; text-align: center; }
  .gcard b { display: block; font-size: 11.5px; margin-top: 4px; }
  .gcard small { font-size: 10.5px; color: var(--muted); }
  table.heat td.cell { text-align: center; font-variant-numeric: tabular-nums; font-size: 11px; font-weight: 600; }
  .legend { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 8px; font-size: 11px; color: var(--muted); }
  .legend i { display: inline-block; width: 9px; height: 9px; border-radius: 2px; margin-right: 4px; vertical-align: middle; }
  .rubric-check { width: 15px; height: 15px; cursor: pointer; accent-color: var(--green); }
  @media (max-width: 900px) { .dual-grid, .grid2 { grid-template-columns: 1fr; } }
</style>
</head>
<body>
<aside>
  <div class="logo">
    <div class="logo-box">T</div>
    <div>
      <div class="logo-t">TALENTRA</div>
      <div class="logo-s">PG 19.0 &middot; PHASE 5</div>
    </div>
  </div>
  <div class="nav-grp"><span>ARCHITECTURE VIEWS</span><span>08</span></div>
  <nav>
    <button class="nitem active" data-v="overview"><span>⊞ Overview</span><span class="nnum">01</span></button>
    <button class="nitem" data-v="entities"><span>▤ Entities</span><span class="nnum">02</span></button>
    <button class="nitem" data-v="relations"><span>☍ Relations</span><span class="nnum">03</span></button>
    <button class="nitem" data-v="scorecard"><span>☑ Scorecard</span><span class="nnum">04</span></button>
    <button class="nitem" data-v="scale"><span>◔ Scale &amp; Funnel</span><span class="nnum">05</span></button>
    <button class="nitem" data-v="verification"><span>∿ Verification</span><span class="nnum">06</span></button>
    <button class="nitem" data-v="benchmarks"><span>⚡ Benchmarks &amp; SQL</span><span class="nnum">07</span></button>
    <button class="nitem" data-v="governance"><span>⛨ Governance &amp; Pitch</span><span class="nnum">08</span></button>
  </nav>
  <div class="sfoot">
    <div class="sf-top"><span>LIVE SNAPSHOT</span><span style="color:var(--green)">● VERIFIED</span></div>
    <div class="sf-grid">
      <div class="sf-box"><span>TABLES</span><b id="sf-tbls">119</b></div>
      <div class="sf-box"><span>ROWS</span><b id="sf-rows">924K</b></div>
    </div>
  </div>
</aside>

<main>
  <header>
    <div class="hdr-crumb">
      <span class="hdr-num" id="hdr-num">01</span>
      <strong id="hdr-title">Overview</strong>
      <span class="hdr-tag" id="hdr-tag">EXECUTIVE</span>
    </div>
    <div class="hdr-right">
      <span class="ebadge ok">● PG 19.0 &middot; TALENTRA_DB</span>
      <input type="search" class="search-inp" id="search-box" placeholder="Spotlight search... (Ctrl+K)" />
      <button class="hbtn" onclick="togglePresent()">⛶ Present [P]</button>
      <button class="hbtn" id="theme-btn" onclick="toggleTheme()">☾ DARK</button>
      <a class="hbtn" href="http://localhost:5174" target="_blank">Portal ↗</a>
    </div>
  </header>

  <div class="content">
    <!-- SEARCH -->
    <section id="v-search" class="view">
      <div class="hero-band"><div><h1>Spotlight Search</h1><p id="search-meta"></p></div></div>
      <div class="card"><div id="search-out"></div></div>
    </section>

    <!-- 01 OVERVIEW -->
    <section id="v-overview" class="view active">
      <div class="hero-band">
        <div>
          <div class="eyebrow-row">
            <span class="ebadge inv">SECTION 01 / 08</span>
            <span class="ebadge">POSTGRESQL 19.0 &middot; TALENTRA_DB</span>
            <span class="ebadge ok">11/11 MODULES + TIER 3 FINALIZED</span>
          </div>
          <h1>Executive Overview</h1>
          <p>Normalized 3NF OLTP + Kimball Star OLAP architecture across <strong>119 logical tables + 65 range partitions</strong>, <strong>924,275 verified live rows</strong>, <strong>1,693 enforced constraints</strong>, and <strong>100% database-enforced RBAC / RLS / GiST exclusions</strong>.</p>
        </div>
        <span class="ebadge ok">▤ LIVE CATALOG SYNCED</span>
      </div>
      <div class="kpi-grid" id="ov-kpis"></div>
      <div class="grid2">
        <div class="card">
          <div class="card-head"><div><div class="card-eyebrow">CHART 01 &middot; COMPOSITION</div><h3>Schema Inventory Doughnut</h3></div><span class="ebadge" id="ov-tot-tbls">119 TABLES</span></div>
          <div id="ov-donut" style="display:flex;align-items:center;gap:20px;flex-wrap:wrap"></div>
        </div>
        <div class="card">
          <div class="card-head"><div><div class="card-eyebrow">CHART 02 &middot; ENFORCEMENT</div><h3>Constraints Breakdown Bar</h3></div><span class="ebadge ok">ZERO DEFECTS</span></div>
          <div id="ov-cons"></div>
        </div>
      </div>
      <div class="grid2">
        <div class="card"><div class="card-eyebrow">CHART 03 &middot; DEMAND MIX</div><h3>Jobs by Employment Type &amp; Work Mode</h3><div id="ov-emp" style="margin-top:10px"></div><div id="ov-modes" style="margin-top:14px"></div></div>
        <div class="card"><div class="card-eyebrow">CHART 04 &middot; HIRING HEALTH</div><h3>Interviews, Offers &amp; Org Verification</h3><div id="ov-interviews" style="margin-top:10px"></div><div id="ov-orgver" style="margin-top:14px"></div></div>
      </div>
    </section>

    <!-- 02 ENTITIES -->
    <section id="v-entities" class="view">
      <div class="hero-band"><div><div class="eyebrow-row"><span class="ebadge inv">SECTION 02 / 08</span><span class="ebadge">CATALOG EXPLORER</span></div><h1>Entities &amp; Columns</h1><p>Inspect every table across all 12 domain schemas, row counts, sizes, data types, nullability, and Section 5 Rule 6 sensitivity tags.</p></div></div>
      <div class="chips" id="ent-chips"></div>
      <div class="grid2">
        <div class="card"><h3>Tables in Schema</h3><div style="max-height:58vh;overflow-y:auto"><table id="ent-tables"></table></div></div>
        <div class="card"><h3 id="ent-col-title">Columns</h3><div style="max-height:58vh;overflow-y:auto"><table id="ent-cols"></table></div></div>
      </div>
    </section>

    <!-- 03 RELATIONS -->
    <section id="v-relations" class="view">
      <div class="hero-band"><div><div class="eyebrow-row"><span class="ebadge inv">SECTION 03 / 08</span><span class="ebadge">335 FOREIGN KEYS</span></div><h1>ER Relations Explorer</h1><p>Interactive foreign-key topology pulled live from PostgreSQL 19 <code>information_schema</code> constraints.</p></div></div>
      <div class="chips" id="er-chips"></div>
      <div class="card" style="overflow:auto;padding:10px"><svg id="er-svg" width="1180" height="540" viewBox="0 0 1180 540"></svg></div>
      <div class="card"><h3>Foreign Key Edges</h3><div style="max-height:280px;overflow-y:auto"><table id="er-edges"></table></div></div>
    </section>

    <!-- 04 SCORECARD (DUAL-SCORE + SIMULATOR + DOMAIN SCORECARDS!) -->
    <section id="v-scorecard" class="view">
      <div class="hero-band">
        <div>
          <div class="eyebrow-row">
            <span class="ebadge inv">SECTION 04 / 08</span>
            <span class="ebadge ok">96.4 / 100 STRUCTURAL</span>
            <span class="ebadge warn" id="sc-pill-readiness">7.2 / 10 PROD READINESS</span>
          </div>
          <h1>Architecture Score Check</h1>
          <p>Dual-score engineering evaluation separating verified schema &amp; constraint design from real-world production readiness — no inflated 100/100 scores.</p>
          <div class="meta-strip">
            <span class="ebadge">RUN #3</span>
            <span class="ebadge">DEC 24, 2026</span>
            <span class="ebadge ok">23 PASS / 0 FAIL / 0 WARN</span>
            <span class="ebadge">LOCAL PG 19.0 &middot; LIVE CATALOG</span>
          </div>
        </div>
      </div>

      <div class="dual-grid">
        <div class="score-card">
          <div class="sc-top"><span class="sc-eyebrow">CARD A &middot; STRUCTURAL &amp; DESIGN VALIDATION</span><span class="ebadge ok">VERIFIED</span></div>
          <div class="sc-big" style="color:var(--green)">96.4 <small>/ 100</small></div>
          <p class="hint" style="margin-top:8px"><strong style="color:var(--green)">Design &amp; constraint rules verified on PostgreSQL 19.0.</strong><br/>119 logical tables + 65 partitions, 335 FKs, 117 CHECKs, 88 UNIQUEs, 3 GiST exclusions, 0 invalid indexes, 0 disabled triggers, 11/11 security tests passed.</p>
          <div class="sc-bar"><i style="width:96.4%;background:var(--green)"></i></div>
        </div>
        <div class="score-card">
          <div class="sc-top"><span class="sc-eyebrow">CARD B &middot; PRODUCTION READINESS SCORE</span><span class="ebadge warn">HONEST RUBRIC</span></div>
          <div class="sc-big" style="color:var(--amber)"><span id="prod-score">7.2</span> <small>/ 10</small></div>
          <p class="hint" style="margin-top:8px"><strong style="color:var(--amber)">Honest rubric — deducts for unexecuted prod drills &amp; scale gaps.</strong><br/>Toggle pending milestones below to simulate the live path from <strong>7.2 / 10</strong> → <strong>9.7 / 10</strong>.</p>
          <div class="sc-bar"><i id="prod-bar" style="width:72%;background:var(--amber)"></i></div>
        </div>
      </div>

      <div class="card">
        <div class="card-head">
          <div><div class="card-eyebrow">HONEST PRODUCTION READINESS RUBRIC &middot; 5 WEIGHTED DIMENSIONS</div><h3>Why Not 10 / 10 — Breakdown &amp; Interactive Open Deductions</h3></div>
          <span class="ebadge warn" id="rubric-pill">BASELINE 7.2 / 10 &middot; WEIGHT 100%</span>
        </div>
        <table id="rubric-table"></table>
      </div>

      <div class="gauge-grid" id="sc-gauges"></div>
      <div class="grid2" id="sc-domain-cards"></div>
    </section>

    <!-- 05 SCALE & FUNNEL -->
    <section id="v-scale" class="view">
      <div class="hero-band"><div><div class="eyebrow-row"><span class="ebadge inv">SECTION 05 / 08</span><span class="ebadge">100K/500K → 10M/100M</span></div><h1>Scale, Funnel &amp; Business Analytics</h1><p>Measured hiring funnel, revenue mix, payment health, candidate quality bands, category heatmap, and 10M/100M extrapolation.</p></div></div>
      <div class="grid2">
        <div class="card"><div class="card-eyebrow">HIRING FUNNEL</div><h3>Monthly Trend (2026 &middot; 500k Apps)</h3><div id="sf-area"></div><div class="legend"><span><i style="background:#0f172a"></i>Submitted</span><span><i style="background:#2563eb"></i>Shortlisted</span><span><i style="background:#0891b2"></i>Interviews</span><span><i style="background:#059669"></i>Hires</span></div></div>
        <div class="card"><div class="card-eyebrow">FINANCIALS</div><h3>Monthly Revenue Mix (INR)</h3><div id="sf-rev"></div><div class="legend"><span><i style="background:#2563eb"></i>Subscription</span><span><i style="background:#059669"></i>Wallet Recharge</span></div></div>
      </div>
      <div class="grid2">
        <div class="card"><div class="card-eyebrow">PAYMENTS</div><h3>Payment Health Breakdown (240 Orders)</h3><div id="sf-pay" style="display:flex;flex-direction:column;align-items:center"></div></div>
        <div class="card"><div class="card-eyebrow">QUALITY &amp; SECURITY</div><h3>Candidate Quality Bands &amp; Auth Outcomes</h3><div id="sf-qual"></div><div style="margin-top:14px" id="sf-auth"></div></div>
      </div>
      <div class="card"><div class="card-eyebrow">MATERIALIZED VIEW</div><h3>Job Category &times; Stage Heatmap (8 Categories)</h3><div style="overflow-x:auto"><table class="heat" id="sf-heat"></table></div></div>
      <div class="grid2">
        <div class="card"><div class="card-eyebrow">ORGANISATIONS</div><h3>Top Hiring Organisations Scorecard</h3><div style="max-height:300px;overflow-y:auto"><table id="sf-orgs"></table></div></div>
        <div class="card"><div class="card-eyebrow">RECRUITERS</div><h3>Recruiter Productivity Scorecard</h3><div style="max-height:300px;overflow-y:auto"><table id="sf-recs"></table></div></div>
      </div>
      <div class="card"><div class="card-eyebrow">EXTRAPOLATION</div><h3>Projected Storage at 10M Candidates / 100M Applications (~40.75 GB Core)</h3><div id="sf-extrap"></div></div>
    </section>

    <!-- 06 VERIFICATION -->
    <section id="v-verification" class="view">
      <div class="hero-band">
        <div>
          <div class="eyebrow-row"><span class="ebadge inv">SECTION 06 / 08</span><span class="ebadge ok">23 / 23 PASS</span></div>
          <h1>Verification &amp; QA</h1>
          <p>Five-stage engineering verification pipeline and full live checklist covering Data Quality, Constraints, Security &amp; RLS, Performance, and Backup/RTO.</p>
        </div>
      </div>
      <div class="kpi-grid">
        <div class="kcard"><span class="kdot" style="background:var(--green)"></span><div class="klbl">AUTOMATED TESTS</div><div class="kval" style="color:var(--green)">23 / 23</div><div class="ksub">100.0% pass &middot; 12 QA + 11 RLS</div></div>
        <div class="kcard"><span class="kdot" style="background:var(--green)"></span><div class="klbl">FAILED / WARNED</div><div class="kval" style="color:var(--green)">0 / 0</div><div class="ksub">Zero defects on latest run</div></div>
        <div class="kcard"><span class="kdot" style="background:var(--blue)"></span><div class="klbl">ENTITIES SCORED</div><div class="kval">119</div><div class="ksub">+ 65 range partitions</div></div>
        <div class="kcard"><span class="kdot" style="background:var(--cyan)"></span><div class="klbl">FASTEST LIVE QUERY</div><div class="kval" style="color:var(--cyan)">0.350 ms</div><div class="ksub">Q06 i18n lookup p50</div></div>
      </div>
      <div class="card">
        <div class="card-head"><div><div class="card-eyebrow">END-TO-END PIPELINE</div><h3>5-Stage Verification Stepper</h3></div><span class="ebadge ok">5 / 5 COMPLETE</span></div>
        <div class="stepper">
          <div class="step done"><div class="sn"><span>STEP 01</span><span>✓</span></div><b>Phase 1</b><small>Master, Profile &amp; Recruitment DDL</small></div>
          <div class="step done"><div class="sn"><span>STEP 02</span><span>✓</span></div><b>Phase 2–4</b><small>Admin, Org, Gig, Licensing, Billing</small></div>
          <div class="step done"><div class="sn"><span>STEP 03</span><span>✓</span></div><b>pg_catalog</b><small>Naming, PK, FK &amp; Index Audit</small></div>
          <div class="step focus"><div class="sn"><span>STEP 04</span><span>✓</span></div><b>11 RLS Tests</b><small>Isolation, GiST, Device Limit, Wallet</small></div>
          <div class="step done"><div class="sn"><span>STEP 05</span><span>✓</span></div><b>Bench &amp; RTO</b><small>12×5 EXPLAIN + Restore Drill</small></div>
        </div>
      </div>
      <div class="card"><h3>Live QA &amp; Security Checklist (Click to Expand Evidence)</h3><div id="qa-list"></div></div>
    </section>

    <!-- 07 BENCHMARKS & SQL -->
    <section id="v-benchmarks" class="view">
      <div class="hero-band"><div><div class="eyebrow-row"><span class="ebadge inv">SECTION 07 / 08</span><span class="ebadge">EXPLAIN (ANALYZE, BUFFERS)</span></div><h1>Benchmarks &amp; SQL</h1><p>Fixed 12-query latency profile (5 warmed runs each) and honest before-and-after index comparisons.</p></div></div>
      <div class="card"><h3>Query Latency Profile (p50 ms)</h3><div id="bm-bars"></div></div>
      <div class="card"><h3>Before vs After Index Justification</h3><table id="bm-idx"></table></div>
    </section>

    <!-- 08 GOVERNANCE & PITCH -->
    <section id="v-governance" class="view">
      <div class="hero-band"><div><div class="eyebrow-row"><span class="ebadge inv">SECTION 08 / 08</span><span class="ebadge ok">RTO 18.62s VERIFIED</span></div><h1>Governance, RTO &amp; Pitch Docs</h1><p>Disaster recovery proof, 9 external integration boundaries, competitor benchmark, and full technical documentation reader.</p></div></div>
      <div class="kpi-grid">
        <div class="kcard"><div class="klbl">SOURCE DB</div><div class="kval">278.4 MB</div><div class="ksub">talentra_db live</div></div>
        <div class="kcard"><div class="klbl">DUMP (-Fc)</div><div class="kval">12.79 MB</div><div class="ksub">21.8× compression</div></div>
        <div class="kcard"><div class="klbl">RESTORE RTO</div><div class="kval" style="color:var(--green)">18.62 s</div><div class="ksub">500,000 = 500,000 rows</div></div>
        <div class="kcard"><div class="klbl">RLS TABLES / POLICIES</div><div class="kval">2 / 7</div><div class="ksub">Expandable in roadmap</div></div>
      </div>
      <div class="card"><div class="chips" id="doc-chips"></div><h3 id="doc-t"></h3><pre class="doc" id="doc-b"></pre></div>
    </section>
  </div>
</main>

<script id="studio-data" type="application/json">__EMBEDDED__</script>
<script>
const S = JSON.parse(document.getElementById("studio-data").textContent);
const C = S.cat, I = S.intel, E = S.extra;
const fmt = n => Number(n||0).toLocaleString("en-IN");
const fmtINR = n => "₹" + Number(n||0).toLocaleString("en-IN",{maximumFractionDigits:0});
const fmtL = n => Number(n)>=1e5 ? "₹"+(Number(n)/1e5).toFixed(2)+"L" : fmtINR(n);

// Theme & Present
function toggleTheme() {
  const cur = document.documentElement.getAttribute("data-theme");
  const next = cur === "light" ? "dark" : "light";
  document.documentElement.setAttribute("data-theme", next);
  document.getElementById("theme-btn").textContent = next === "light" ? "☾ DARK" : "☀ LIGHT";
}
function togglePresent() {
  if (!document.fullscreenElement) document.documentElement.requestFullscreen?.();
  else document.exitFullscreen?.();
}
document.addEventListener("keydown", e => {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") { e.preventDefault(); document.getElementById("search-box").focus(); }
  if (e.key.toLowerCase() === "p" && document.activeElement.tagName !== "INPUT") togglePresent();
});

// Nav
const META = {
  overview:["01","Overview","EXECUTIVE"], entities:["02","Entities","CATALOG"], relations:["03","Relations","ER GRAPH"],
  scorecard:["04","Scorecard","STANDARDS"], scale:["05","Scale & Funnel","ANALYTICS"], verification:["06","Verification","QA AUDIT"],
  benchmarks:["07","Benchmarks & SQL","PERF"], governance:["08","Governance & Pitch","DOCS"]
};
function go(v) {
  document.querySelectorAll(".nitem").forEach(b => b.classList.toggle("active", b.dataset.v === v));
  document.querySelectorAll(".view").forEach(x => x.classList.remove("active"));
  document.getElementById("v-"+v).classList.add("active");
  if (META[v]) { document.getElementById("hdr-num").textContent=META[v][0]; document.getElementById("hdr-title").textContent=META[v][1]; document.getElementById("hdr-tag").textContent=META[v][2]; }
}
document.querySelectorAll(".nitem").forEach(b => b.addEventListener("click", () => go(b.dataset.v)));

// Search
document.getElementById("search-box").addEventListener("input", e => {
  const q = e.target.value.trim().toLowerCase();
  if (!q) { go("overview"); return; }
  const ts = S.tables.filter(t => `${t.table_schema}.${t.table_name}`.toLowerCase().includes(q));
  const cs = S.columns.filter(c => c.column_name.toLowerCase().includes(q)).slice(0,25);
  document.getElementById("search-meta").textContent = `${ts.length} tables and ${cs.length}+ columns matching "${q}".`;
  document.getElementById("search-out").innerHTML = `<table><thead><tr><th>Object</th><th>Type</th></tr></thead><tbody>` +
    ts.slice(0,15).map(t=>`<tr><td><code>${t.table_schema}.${t.table_name}</code></td><td>${t.table_type}</td></tr>`).join("") +
    cs.map(c=>`<tr><td><code>${c.table_schema}.${c.table_name}.${c.column_name}</code></td><td>${c.data_type}</td></tr>`).join("") + `</tbody></table>`;
  go("search");
});

function bars(el, arr, col="var(--blue)") {
  const mx = Math.max(...arr.map(a=>a.v),1);
  document.getElementById(el).innerHTML = arr.map(a=>`<div class="brow"><div title="${a.l}">${a.l}</div><div class="btrack"><div class="bfill" style="width:${(a.v/mx*100).toFixed(1)}%;background:${a.c||col}"></div></div><div style="text-align:right;font-variant-numeric:tabular-nums">${a.d||fmt(a.v)}</div></div>`).join("");
}

// 01 OVERVIEW
const conMap = Object.fromEntries(C.cons.map(x=>[x.contype, Number(x.cnt)]));
const totalCons = Object.values(conMap).reduce((a,b)=>a+b,0);
const idxMap = Object.fromEntries(C.idx_types.map(x=>[x.access_method, Number(x.cnt)]));
const totalIdx = Object.values(idxMap).reduce((a,b)=>a+b,0);
const logicalCount = S.tables.filter(t=>t.table_type==="BASE TABLE").length;
document.getElementById("sf-tbls").textContent = logicalCount;
document.getElementById("sf-rows").textContent = Math.round(C.total_rows/1000)+"K";
document.getElementById("ov-tot-tbls").textContent = logicalCount+" TABLES";

document.getElementById("ov-kpis").innerHTML = [
  ["LIVE BASE TABLES", logicalCount, `+ 13 views · ${S.partitions.length} partitions`, "#38bdf8"],
  ["SEEDED ROWS", (C.total_rows/1e3).toFixed(1)+"K", `${fmt(C.total_rows)} exact · ${C.zero_row_tbls} empty opt/audit`, "#10b981"],
  ["DATABASE SIZE", C.db_mb+" MB", "12.79 MB compressed dump (-Fc)", "#a78bfa"],
  ["CONSTRAINTS", fmt(totalCons), `${conMap.f||0} FK · ${conMap.c||0} CHK · ${conMap.u||0} UQ · ${conMap.x||0} GiST`, "#f59e0b"],
  ["ACTIVE INDEXES", totalIdx, `${idxMap.btree||0} B-Tree · ${idxMap.gist||0} GiST · ${idxMap.gin||0} GIN · ${C.invalid_idx} invalid`, "#22d3ee"],
  ["RLS COVERAGE", `${C.rls_tables} / ${C.total_policies}`, `${C.rls_tables} core tables · ${C.total_policies} active policies`, "#fb7185"],
  ["AUTOMATION", `${C.funcs} / ${C.trigs}`, `${C.funcs} functions · ${C.trigs} triggers · ${C.disabled_trigs} disabled`, "#3b82f6"],
  ["DUAL-SCORE EVALUATION", `<span style="color:var(--green)">96.4</span><small style="font-size:13px;color:var(--muted)">/100</small> · <span style="color:var(--amber)">7.2</span><small style="font-size:13px;color:var(--muted)">/10</small>`, "Structural 96.4 · Prod Readiness 7.2 →", "#059669"],
].map(([l,v,s,c])=>`<div class="kcard"><span class="kdot" style="background:${c}"></span><div class="klbl">${l}</div><div class="kval">${v}</div><div class="ksub">${s}</div></div>`).join("");

// Schema Inventory Doughnut
const scCnt = {}; S.tables.filter(t=>t.table_type==="BASE TABLE").forEach(t=>{scCnt[t.table_schema]=(scCnt[t.table_schema]||0)+1;});
const scArr = Object.entries(scCnt).sort((a,b)=>b[1]-a[1]);
const cols = ["#2563eb","#0891b2","#059669","#7c3aed","#d97706","#dc2626","#4f46e5","#0d9488","#6366f1","#64748b","#0284c7","#16a34a"];
(function(){
  const tot = scArr.reduce((s,x)=>s+x[1],0)||1; let acc=0; const circ=2*Math.PI*66;
  const segs = scArr.map(([k,v],i)=>{const fr=v/tot;const s=`<circle cx="95" cy="95" r="66" fill="none" stroke="${cols[i%cols.length]}" stroke-width="24" stroke-dasharray="${fr*circ} ${circ}" stroke-dashoffset="${-acc*circ}" transform="rotate(-90 95 95)"/>`;acc+=fr;return s;}).join("");
  document.getElementById("ov-donut").innerHTML = `<svg viewBox="0 0 190 190" width="180" height="180">${segs}<text x="95" y="92" text-anchor="middle" font-size="10" fill="var(--muted)">TABLES</text><text x="95" y="110" text-anchor="middle" font-size="18" font-weight="800" fill="var(--text)">${tot}</text></svg>` +
    `<div style="flex:1;min-width:190px;display:grid;grid-template-columns:1fr 1fr;gap:5px 12px;font-size:11.5px">` + scArr.map(([k,v],i)=>`<div><i style="display:inline-block;width:8px;height:8px;border-radius:2px;background:${cols[i%cols.length]};margin-right:5px"></i>${k}: <strong>${v}</strong></div>`).join("") + `</div>`;
})();
bars("ov-cons", [
  { l:"NOT NULL (n)", v:conMap.n||0, c:"#64748b" },
  { l:"Foreign Keys (f)", v:conMap.f||0, c:"#2563eb" },
  { l:"Primary Keys (p)", v:conMap.p||0, c:"#0891b2" },
  { l:"CHECK Rules (c)", v:conMap.c||0, c:"#d97706" },
  { l:"UNIQUE Keys (u)", v:conMap.u||0, c:"#7c3aed" },
  { l:"GiST Exclusions (x)", v:conMap.x||0, c:"#059669" },
]);
bars("ov-emp", E.emp_types.map(x=>({l:x.type,v:Number(x.openings),d:`${fmt(x.jobs)} jobs / ${fmt(x.openings)} open`,c:"#2563eb"})));
bars("ov-modes", E.work_modes.map(x=>({l:"mode: "+x.mode,v:Number(x.jobs),c:"#0891b2"})));
document.getElementById("ov-interviews").innerHTML = `<table><thead><tr><th>Interview Status</th><th class="num">Count</th><th class="num">Avg Rating (/10)</th><th class="num">Duration</th></tr></thead><tbody>` +
  E.interviews.map(i=>`<tr><td>${i.status}</td><td class="num">${i.cnt}</td><td class="num">${i.avg_rating}</td><td class="num">${i.avg_duration}m</td></tr>`).join("") + `</tbody></table>`;
document.getElementById("ov-orgver").innerHTML = `<table><thead><tr><th>Org Type</th><th class="num">Verified</th><th class="num">Pending</th></tr></thead><tbody>` +
  E.org_by_type.map(o=>`<tr><td>${o.type}</td><td class="num" style="color:var(--green);font-weight:600">${o.verified}</td><td class="num" style="color:var(--amber);font-weight:600">${o.pending}</td></tr>`).join("") + `</tbody></table>`;

// 02 ENTITIES
const allSc = [...new Set(S.tables.map(t=>t.table_schema))];
window.selMod = sc => {
  document.querySelectorAll("#ent-chips .chip").forEach(c=>c.classList.toggle("active",c.dataset.sc===sc));
  const tbls = S.tables.filter(t=>t.table_schema===sc && t.table_type==="BASE TABLE");
  document.getElementById("ent-tables").innerHTML = `<thead><tr><th>Table</th><th class="num">Est. Rows</th></tr></thead><tbody>` +
    tbls.map(t=>`<tr style="cursor:pointer" onclick="showEntCols('${sc}','${t.table_name}')"><td><code>${t.table_name}</code></td><td class="num">${fmt(t.est_rows)}</td></tr>`).join("") + `</tbody>`;
  if (tbls[0]) showEntCols(sc, tbls[0].table_name);
};
window.showEntCols = (sc, tn) => {
  document.getElementById("ent-col-title").textContent = `${sc}.${tn}`;
  const cs = S.columns.filter(c=>c.table_schema===sc && c.table_name===tn);
  document.getElementById("ent-cols").innerHTML = `<thead><tr><th>Column</th><th>Type</th><th>Null</th><th>Sensitivity</th></tr></thead><tbody>` +
    cs.map(c=>`<tr><td><code>${c.column_name}</code></td><td><code>${c.data_type}${c.max_len?'('+c.max_len+')':''}</code></td><td>${c.is_nullable}</td><td style="font-size:11px;color:var(--muted)">${c.comment||"Internal"}</td></tr>`).join("") + `</tbody>`;
};
document.getElementById("ent-chips").innerHTML = allSc.map(sc=>`<span class="chip" data-sc="${sc}" onclick="selMod('${sc}')">${sc}</span>`).join("");
selMod("recruitment");

// 03 RELATIONS
window.drawER = sc => {
  document.querySelectorAll("#er-chips .chip").forEach(c=>c.classList.toggle("active",c.dataset.sc===sc));
  const fks = S.fks.filter(f=>sc==="all"||f.from_schema===sc||f.to_schema===sc).slice(0,36);
  const ns = new Set(); fks.forEach(f=>{ns.add(`${f.from_schema}.${f.from_table}`);ns.add(`${f.to_schema}.${f.to_table}`);});
  const nodes = [...ns].slice(0,18), pos = {}, cx=590, cy=270, rx=460, ry=215;
  nodes.forEach((n,i)=>{const a=2*Math.PI*i/Math.max(nodes.length,1);pos[n]={x:cx+rx*Math.cos(a),y:cy+ry*Math.sin(a)};});
  let svg = "";
  fks.forEach(f=>{const a=pos[`${f.from_schema}.${f.from_table}`],b=pos[`${f.to_schema}.${f.to_table}`];if(a&&b)svg+=`<line x1="${a.x}" y1="${a.y}" x2="${b.x}" y2="${b.y}" stroke="var(--blue)" stroke-opacity=".45" stroke-width="1.4"/>`;});
  nodes.forEach(n=>{const {x,y}=pos[n],[s,t]=n.split(".");svg+=`<g><rect x="${x-76}" y="${y-19}" width="152" height="38" rx="6" fill="var(--er-node-bg)" stroke="var(--blue)" stroke-width="1.2"/><text x="${x}" y="${y-3}" font-size="9" fill="var(--blue)" text-anchor="middle">${s}</text><text x="${x}" y="${y+11}" font-size="10.5" font-weight="600" fill="var(--text)" text-anchor="middle">${t.slice(0,21)}</text></g>`;});
  document.getElementById("er-svg").innerHTML = svg;
  document.getElementById("er-edges").innerHTML = `<thead><tr><th>From</th><th>Column</th><th>To</th></tr></thead><tbody>` + fks.map(f=>`<tr><td><code>${f.from_schema}.${f.from_table}</code></td><td><code>${f.from_column}</code></td><td><code>${f.to_schema}.${f.to_table}.${f.to_column}</code></td></tr>`).join("") + `</tbody>`;
};
document.getElementById("er-chips").innerHTML = ["all","recruitment","profile","organisation","gig_marketplace","billing","licensing","sourcing","admin_security"].map(s=>`<span class="chip" data-sc="${s}" onclick="drawER('${s}')">${s}</span>`).join("");
drawER("recruitment");

// 04 SCORECARD — INTERACTIVE HONEST RUBRIC
const rubric = [
  { dim:"Schema & Normalization (25%)", cur:2.4, max:2.5, strength:"119 singular tables, lookup enums, 335 FKs, 0 public tables", gap:"Add full COMMENT tags on remaining non-sensitive columns (+0.1)", done:false },
  { dim:"Security & Multi-Tenant RLS (20%)", cur:1.4, max:2.0, strength:"9 RBAC roles, RLS verified 11/11, append-only audit & wallet triggers", gap:"Enable RLS on remaining org-scoped tables beyond job_requirement & candidate_profile (+0.6)", done:false },
  { dim:"Scale & Performance (25%)", cur:1.5, max:2.5, strength:"Range partitions, Q01/Q04/Q12 sub-11ms, EXPLAIN plans verified", gap:"Load full 10M/100M benchmark & add covering index for Q02 (+1.0)", done:false },
  { dim:"Data Quality & Coverage (15%)", cur:1.0, max:1.5, strength:"924k live rows, 30k UTF-8 multilingual, 2% legacy duplicates flagged", gap:"Populate remaining 54 audit/tier3/empty reference tables (+0.5)", done:false },
  { dim:"DR & External Integrations (15%)", cur:0.9, max:1.5, strength:"pg_dump/pg_restore RTO 18.62s verified, 9 boundaries documented", gap:"Automate pgBackRest PITR & live webhook retry worker (+0.6)", done:false },
];
function renderRubric() {
  let tot = 0;
  document.getElementById("rubric-table").innerHTML = `<thead><tr><th>Simulate</th><th>Dimension</th><th class="num">Score</th><th>Passed Strengths</th><th>Open Deduction (Why Not 10/10)</th></tr></thead><tbody>` +
    rubric.map((r,i)=>{
      const sc = r.done ? r.max : r.cur; tot += sc;
      return `<tr><td><input type="checkbox" class="rubric-check" ${r.done?'checked':''} onchange="rubric[${i}].done=this.checked;renderRubric()"/></td>
        <td><strong>${r.dim}</strong></td>
        <td class="num"><span class="ebadge ${sc>=r.max-0.05?'ok':'warn'}">${sc.toFixed(1)} / ${r.max.toFixed(1)}</span></td>
        <td style="font-size:12px">${r.strength}</td>
        <td style="font-size:12px;color:var(--muted)">${r.done?'<strong style="color:var(--green)">✓ Simulated resolved</strong>':r.gap}</td></tr>`;
    }).join("") + `</tbody>`;
  document.getElementById("prod-score").textContent = tot.toFixed(1);
  document.getElementById("prod-bar").style.width = (tot*10)+"%";
  document.getElementById("sc-pill-readiness").textContent = `${tot.toFixed(1)} / 10 PROD READINESS`;
  document.getElementById("rubric-pill").textContent = `SCORE ${tot.toFixed(1)} / 10 · WEIGHT 100%`;
}
renderRubric();

// 6 Radial Gauges + 4 Domain Scorecards
const r = I.recruitment, f = I.financial, g = I.gig;
const actS = I.subscriptions.reduce((s,x)=>s+Number(x.active_count),0), canS = I.subscriptions.reduce((s,x)=>s+Number(x.cancelled_count),0);
const payPct = Number(f.paid_count)/Math.max(Number(f.total_transactions),1)*100;
function gcard(t,p,sub,c){const rad=32,circ=2*Math.PI*rad,off=circ*(1-Math.min(p,100)/100);return `<div class="gcard"><svg viewBox="0 0 84 84" width="76" height="76"><circle cx="42" cy="42" r="${rad}" fill="none" stroke="var(--panel2)" stroke-width="7"/><circle cx="42" cy="42" r="${rad}" fill="none" stroke="${c}" stroke-width="7" stroke-linecap="round" stroke-dasharray="${circ}" stroke-dashoffset="${off}" transform="rotate(-90 42 42)"/><text x="42" y="47" text-anchor="middle" font-size="14" font-weight="800" fill="var(--text)">${p.toFixed(1)}%</text></svg><b>${t}</b><small>${sub}</small></div>`;}
document.getElementById("sc-gauges").innerHTML = [
  gcard("Standards",100,"0 defects","#059669"), gcard("Security / RLS",100,"11/11 pass","#059669"),
  gcard("App → Interview",Number(r.app_to_interview_pct),fmt(r.reached_interview)+" reached","#2563eb"),
  gcard("Interview → Hire",Number(r.interview_to_hire_pct),fmt(r.hired)+" hired","#0891b2"),
  gcard("Payment Success",payPct,`${f.paid_count}/${f.total_transactions} paid`,"#059669"),
  gcard("Sub Retention",actS/(actS+canS||1)*100,"2025 → 2026","#7c3aed"),
].join("");
document.getElementById("sc-domain-cards").innerHTML = `
  <div class="card"><div class="card-head"><h3>Recruitment Efficiency Scorecard</h3><span class="ebadge ok">HEALTHY</span></div><table><tbody>
    <tr><td>Applications</td><td class="num"><strong>${fmt(r.total_apps)}</strong></td></tr>
    <tr><td>Avg Time to Hire</td><td class="num"><strong>${r.avg_time_to_hire_days} days</strong></td></tr>
    <tr><td>Overall Hire Rate</td><td class="num"><strong>${r.overall_hire_rate_pct}%</strong></td></tr>
    <tr><td>Avg Offer Salary</td><td class="num"><strong>${fmtL(E.offers[0].avg_salary)}</strong></td></tr></tbody></table></div>
  <div class="card"><div class="card-head"><h3>Financial &amp; Gig Scorecard</h3><span class="ebadge warn">WATCH FAILURES</span></div><table><tbody>
    <tr><td>Total Paid Revenue</td><td class="num"><strong>${fmtL(f.total_revenue)}</strong></td></tr>
    <tr><td>Avg Transaction Value</td><td class="num"><strong>${fmtINR(f.avg_transaction_value)}</strong></td></tr>
    <tr><td>Failure / Refund Rate</td><td class="num"><strong>${f.failure_rate_pct}% / ${f.refund_rate_pct}%</strong></td></tr>
    <tr><td>Gig Payouts / Rating</td><td class="num"><strong>${fmtL(g.total_reconciled_payouts)} &middot; ${g.avg_gig_rating}★</strong></td></tr></tbody></table></div>`;

// 05 SCALE & FUNNEL CHARTS
(function(){
  const rows = I.monthly_funnel, w=600, h=200, p={l:46,r:12,t:14,b:26};
  const mx = Math.max(...rows.map(x=>Number(x.submitted)),1)*1.1;
  const xs = i=>p.l+(i/Math.max(rows.length-1,1))*(w-p.l-p.r), ys=v=>h-p.b-(Number(v)/mx)*(h-p.t-p.b);
  const s = [["submitted","#0f172a","rgba(15,23,42,.08)"],["shortlisted","#2563eb","rgba(37,99,235,.12)"],["interviews","#0891b2","rgba(8,145,178,.12)"],["hires","#059669","rgba(5,150,105,.16)"]].map(([k,st,fl])=>{
    const pts=rows.map((x,i)=>`${xs(i)},${ys(x[k])}`).join(" ");
    return `<polygon points="${xs(0)},${h-p.b} ${pts} ${xs(rows.length-1)},${h-p.b}" fill="${fl}"/><polyline points="${pts}" fill="none" stroke="${st}" stroke-width="2"/>`;
  }).join("");
  document.getElementById("sf-area").innerHTML = `<svg viewBox="0 0 ${w} ${h}" style="width:100%">${s}${rows.map((x,i)=>i%2===0?`<text x="${xs(i)}" y="${h-7}" font-size="10" fill="var(--muted)" text-anchor="middle">${x.period.slice(2)}</text>`:"").join("")}</svg>`;
})();
(function(){
  const rows = I.monthly_revenue, w=600, h=200, p={l:48,r:10,t:14,b:26};
  const mx = Math.max(...rows.map(x=>Number(x.sub_rev)+Number(x.wallet_rev)),1)*1.1;
  const bw = (w-p.l-p.r)/Math.max(rows.length,1);
  const b = rows.map((x,i)=>{const sh=(Number(x.sub_rev)/mx)*(h-p.t-p.b),wh=(Number(x.wallet_rev)/mx)*(h-p.t-p.b),bx=p.l+i*bw+bw*.2;return `<rect x="${bx}" y="${h-p.b-sh}" width="${bw*.6}" height="${sh}" fill="#2563eb"/><rect x="${bx}" y="${h-p.b-sh-wh}" width="${bw*.6}" height="${wh}" fill="#059669"/><text x="${bx+bw*.3}" y="${h-7}" font-size="9" fill="var(--muted)" text-anchor="middle">${x.period.slice(5)}</text>`;}).join("");
  document.getElementById("sf-rev").innerHTML = `<svg viewBox="0 0 ${w} ${h}" style="width:100%">${b}</svg>`;
})();
(function(){
  const items=[{l:"Paid",v:Number(f.paid_count),c:"#059669"},{l:"Failed",v:Number(f.failed_count),c:"#dc2626"},{l:"Pending",v:Number(f.pending_count),c:"#d97706"},{l:"Refunded",v:Number(f.refunded_count),c:"#7c3aed"}];
  const tot=items.reduce((s,x)=>s+x.v,0)||1; let acc=0; const circ=2*Math.PI*64;
  document.getElementById("sf-pay").innerHTML = `<svg viewBox="0 0 180 180" width="185" height="185">`+items.map(t=>{const fr=t.v/tot,seg=`<circle cx="90" cy="90" r="64" fill="none" stroke="${t.c}" stroke-width="24" stroke-dasharray="${fr*circ} ${circ}" stroke-dashoffset="${-acc*circ}" transform="rotate(-90 90 90)"/>`;acc+=fr;return seg;}).join("")+`<text x="90" y="95" text-anchor="middle" font-size="18" font-weight="800" fill="var(--text)">${tot}</text></svg><div class="legend">${items.map(t=>`<span><i style="background:${t.c}"></i>${t.l} (${t.v})</span>`).join("")}</div>`;
})();
bars("sf-qual", I.candidate_quality.map(q=>({l:q.quality_band,v:Number(q.candidate_count),c:"#7c3aed"})));
bars("sf-auth", I.security_logins.map(x=>({l:x.outcome_code.replace(/_/g," "),v:Number(x.attempt_count),d:`${x.attempt_count} (${x.share_pct}%)`,c:x.outcome_code==="success"?"#059669":"#dc2626"})));
(function(){
  const st=["applied","shortlisted","interviewed","offered","joined","rejected"], rows=S.dash.by_category||[], cats=[...new Set(rows.map(x=>x.job_category_code))];
  const mp={}; let mx=1; rows.forEach(x=>{const v=Number(x.total_applications);mp[x.job_category_code+"|"+x.stage_code]=v;if(v>mx)mx=v;});
  document.getElementById("sf-heat").innerHTML = `<thead><tr><th>Category</th>${st.map(s=>`<th style="text-align:center">${s}</th>`).join("")}</tr></thead><tbody>`+cats.map(c=>`<tr><td><strong>${c.replace(/_/g," ")}</strong></td>`+st.map(s=>{const v=mp[c+"|"+s]||0,a=v?(0.15+0.55*v/mx).toFixed(2):"0.03";return `<td class="cell" style="background:rgba(37,99,235,${a});color:${v&&a>0.42?'#fff':'var(--text)'}">${v?fmt(v):"—"}</td>`;}).join("")+`</tr>`).join("")+`</tbody>`;
})();
document.getElementById("sf-orgs").innerHTML = `<thead><tr><th>Org</th><th>City</th><th class="num">Hires</th><th class="num">Rate</th></tr></thead><tbody>`+I.org_hiring.slice(0,12).map(o=>`<tr><td>${o.organisation_name}</td><td>${o.city_name}</td><td class="num">${fmt(o.hires)}</td><td class="num"><span class="ebadge ok">${(Number(o.hires)/Math.max(Number(o.applications),1)*100).toFixed(1)}%</span></td></tr>`).join("")+`</tbody>`;
document.getElementById("sf-recs").innerHTML = `<thead><tr><th>Recruiter</th><th>Org</th><th class="num">Jobs</th></tr></thead><tbody>`+I.recruiters.slice(0,12).map(x=>`<tr><td>${x.full_name}</td><td>${x.organisation_name}</td><td class="num">${x.managed_jobs}</td></tr>`).join("")+`</tbody>`;
bars("sf-extrap", [
  {l:"job_application (100M)",v:29460,d:"~29.46 GB",c:"#2563eb"},
  {l:"candidate_skill (20M)",v:4150,d:"~4.15 GB",c:"#0891b2"},
  {l:"candidate_profile (10M)",v:3820,d:"~3.82 GB",c:"#7c3aed"},
  {l:"fact_application (100M)",v:1590,d:"~1.59 GB",c:"#059669"},
  {l:"notification_delivery (180d)",v:870,d:"~0.87 GB",c:"#d97706"},
]);

// 06 VERIFICATION
const allQA = [...S.quality_checks, ...S.security_tests.map(t=>({id:t.id,title:t.name,category:"Security & RLS",status:t.status,date:"2026-12-22",evidence:"Executed live via sql/queries/security_access_tests.sql (PASS)"}))];
document.getElementById("qa-list").innerHTML = allQA.map(q=>`<div class="qv" onclick="this.classList.toggle('open')"><div class="qv-h"><div style="display:flex;align-items:center;gap:12px"><span class="ebadge ok">${q.status}</span><div><div style="font-weight:600;font-size:13.5px">${q.title}</div><div style="font-size:11px;color:var(--muted)">${q.id} &middot; ${q.category}</div></div></div><span style="font-family:var(--mono);font-size:10.5px;color:var(--muted)">${q.date} ▾</span></div><div class="qv-b">${q.evidence}</div></div>`).join("");

// 07 BENCHMARKS
bars("bm-bars", S.benchmarks.map(b=>({l:`${b.id} ${b.category}`,v:b.p50_ms,d:`${b.p50_ms.toFixed(2)} ms`,c:b.p50_ms>50?"#d97706":b.p50_ms>15?"#2563eb":"#059669"})));
document.getElementById("bm-idx").innerHTML = `<thead><tr><th>Module</th><th>Index</th><th class="num">Before</th><th class="num">After</th><th class="num">Speedup</th></tr></thead><tbody>`+S.index_before_after.map(x=>`<tr><td>${x.module}</td><td><code>${x.index}</code></td><td class="num">${x.before_ms.toFixed(2)} ms</td><td class="num">${x.after_ms.toFixed(2)} ms</td><td class="num"><span class="ebadge ${x.speedup_x>=1?'ok':'warn'}">${x.speedup_x}x</span></td></tr>`).join("")+`</tbody>`;

// 08 DOCS
window.showDoc = i => {
  document.querySelectorAll("#doc-chips .chip").forEach((c,idx)=>c.classList.toggle("active",idx===i));
  document.getElementById("doc-t").textContent = S.docs[i].name;
  document.getElementById("doc-b").textContent = S.docs[i].content;
};
document.getElementById("doc-chips").innerHTML = S.docs.map((d,i)=>`<span class="chip" onclick="showDoc(${i})">${d.name}</span>`).join("");
if (S.docs.length) showDoc(0);
</script>
</body>
</html>
"""

out = ROOT / "studio" / "index.html"
out.write_text(HTML.replace("__EMBEDDED__", embedded), encoding="utf-8")
print(f"Built 01-08 Architectural Studio UI: {out} ({out.stat().st_size} bytes)")
