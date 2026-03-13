import http from 'node:http'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { dirname, join } from 'node:path'
import { renderPeoplePage } from './app/(app)/people/page.js'
import { renderPersonDetailPage } from './app/(app)/people/[id]/page.js'
import { renderCirclesPage } from './app/(app)/circles/page.js'

const port = Number(process.env.PORT || 3000)
const seed = process.env.WEB_COMPANION_SEED || 'synchronized-success-and-failure'
const session = { userId: 'user-123', email: 'morgan@example.com' }
const currentDir = dirname(fileURLToPath(import.meta.url))
const globalStyles = readFileSync(join(currentDir, 'app', 'globals.css'), 'utf8')

function shellDocument(title, body) {
  return `<!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>${title}</title>
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      <style>
        :root {
          color-scheme: dark;
          --bg-canvas: #0e1211;
          --bg-elevated: #141a18;
          --bg-subtle: #1b2320;
          --border-default: #28312d;
          --text-primary: #f4f6f4;
          --text-secondary: #a4b0aa;
          --text-tertiary: #7c8782;
          --accent-primary: #58b597;
          --accent-soft: #16352c;
          --accent-support: #91a9c9;
          --accent-support-soft: #202b38;
          --accent-warm-soft: #332717;
          --status-warning: #d8a34f;
          --status-error: #d97a77;
          --shadow-soft: 0 28px 72px rgba(0,0,0,.34);
          --radius-card: 28px;
          --radius-section: 22px;
          --page-max: 1180px;
          font-family: "SF Pro Text", "Segoe UI", sans-serif;
        }
        * { box-sizing: border-box; }
        body {
          margin: 0;
          min-height: 100vh;
          background:
            radial-gradient(circle at 12% 0%, rgba(22,53,44,.62), transparent 34%),
            radial-gradient(circle at 88% 12%, rgba(51,39,23,.72), transparent 30%),
            var(--bg-canvas);
          color: var(--text-primary);
          line-height: 1.5;
        }
        a { color: inherit; text-decoration: none; }
        a:hover { color: var(--accent-primary); }
        .frame { max-width: var(--page-max); margin: 0 auto; padding: 28px 20px 48px; display: grid; gap: 24px; }
        .topbar, .card { background: rgba(20,26,24,.94); border: 1px solid var(--border-default); box-shadow: var(--shadow-soft); backdrop-filter: blur(14px); }
        .topbar { border-radius: 22px; padding: 18px 22px; display: flex; justify-content: space-between; gap: 16px; align-items: center; position: sticky; top: 16px; }
        .brand { display: flex; align-items: center; gap: 14px; }
        .mark { display: inline-flex; width: 44px; height: 44px; align-items: center; justify-content: center; border-radius: 14px; background: linear-gradient(145deg, var(--accent-primary), #c08d4d); color: #fffdf8; font-size: .85rem; font-weight: 800; letter-spacing: .08em; }
        .eyebrow { color: var(--text-tertiary); font-size: .73rem; font-weight: 700; letter-spacing: .12em; text-transform: uppercase; }
        .brand-title { font-size: .98rem; font-weight: 700; }
        .nav { display: flex; gap: 10px; flex-wrap: wrap; }
        .nav a { padding: 10px 14px; border-radius: 999px; background: rgba(244,246,244,.04); border: 1px solid rgba(40,49,45,.76); color: var(--text-secondary); font-weight: 700; }
        .hero { border-radius: var(--radius-card); background: linear-gradient(145deg, rgba(22,53,44,.82), var(--bg-elevated)); overflow: hidden; }
        .hero-body, .card-body { padding: 24px; }
        .hero-body { display: grid; gap: 20px; }
        .title { margin: 0; font-family: "Iowan Old Style", "Palatino Linotype", serif; font-size: clamp(2.2rem, 4vw, 3.6rem); line-height: .96; letter-spacing: -.04em; }
        .lede, .muted { color: var(--text-secondary); }
        .lede { max-width: 44rem; margin: 0; font-size: 1.02rem; }
        .panel { border-radius: 20px; border: 1px solid rgba(40,49,45,.82); padding: 16px 18px; display: grid; gap: 12px; background: rgba(51,39,23,.76); }
        .panel.support { background: rgba(32,43,56,.76); }
        .panel-header, .section-header, .row { display: flex; justify-content: space-between; gap: 16px; align-items: flex-start; }
        .pill { display: inline-flex; align-items: center; gap: 8px; padding: 6px 10px; border-radius: 999px; font-size: .8rem; font-weight: 700; }
        .pill.warning { background: rgba(51,39,23,.9); color: var(--status-warning); }
        .pill.support { background: rgba(32,43,56,.9); color: var(--accent-support); }
        .pill.success { background: rgba(22,53,44,.9); color: #62c49e; }
        .pill.danger { background: rgba(217,122,119,.12); color: var(--status-error); }
        .metrics, .grid { display: grid; gap: 20px; }
        .metrics { grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); }
        .grid { grid-template-columns: minmax(0,1.45fr); }
        @media (min-width: 880px) { .hero-body { grid-template-columns: minmax(0,1.2fr) minmax(320px,.8fr); } .grid { grid-template-columns: minmax(0,1.45fr) minmax(300px,.85fr);} }
        .card { border-radius: var(--radius-section); }
        .card.soft { background: rgba(27,35,32,.94); }
        .metric-value { font-size: 1.8rem; line-height: 1; }
        .hero-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(120px,1fr)); gap: 14px; }
        .hero-stat { padding: 14px 16px; border-radius: 18px; background: rgba(20,26,24,.7); border: 1px solid rgba(40,49,45,.74); }
        .hero-stat strong { display: block; font-size: 1.25rem; line-height: 1.1; }
        .section-title, .card-title { margin: 0; }
        .section-title { font-family: "Iowan Old Style", "Palatino Linotype", serif; font-size: clamp(1.4rem, 2vw, 2rem); letter-spacing: -.03em; }
        .card-title { font-size: 1.05rem; }
        .list { margin: 0; padding: 0; list-style: none; display: grid; gap: 12px; }
        .list-item { padding: 14px 16px; border-radius: 16px; background: var(--bg-subtle); border: 1px solid rgba(40,49,45,.82); }
        .inline-list { display: flex; flex-wrap: wrap; gap: 8px; }
        .meta { display: grid; gap: 4px; }
        .row-title { font-weight: 700; }
        .row-subtitle { color: var(--text-secondary); font-size: .92rem; }
        .timeline { margin: 0; padding: 0; list-style: none; display: grid; gap: 14px; }
        .timeline-item { position: relative; padding: 0 0 0 24px; }
        .timeline-item::before { content: ''; position: absolute; left: 4px; top: .4rem; width: 10px; height: 10px; border-radius: 999px; background: var(--accent-primary); box-shadow: 0 0 0 4px rgba(22,53,44,.64); }
        .timeline-item::after { content: ''; position: absolute; left: 8px; top: 1rem; bottom: -1.1rem; width: 1px; background: rgba(40,49,45,.85); }
        .timeline-item:last-child::after { display:none; }
        @media (max-width: 700px) { .topbar, .section-header, .panel-header, .row { flex-direction: column; align-items: flex-start; } }
      </style>
    </head>
    <body>
      <div class="frame">
        <header class="topbar">
          <div class="brand">
            <span class="mark">AMC</span>
            <div>
              <div class="eyebrow">All My Circles</div>
              <div class="brand-title">Relationship memory companion</div>
            </div>
          </div>
          <nav class="nav" aria-label="Primary">
            <a href="/people">People</a>
            <a href="/circles">Circles</a>
          </nav>
        </header>
        ${body}
      </div>
    </body>
  </html>`
}

function renderPeopleBody(page) {
  return `
    <section class="hero card">
      <div class="hero-body">
        <div>
          <div class="eyebrow">Companion people</div>
          <h1 class="title">Keep the live circle memory legible at a glance.</h1>
          <p class="lede">The companion stays on the existing sync and read-model seam while turning recency, open retries, and recent people into the same warm Bento hierarchy as the mobile refresh.</p>
        </div>
        <div>
          <section class="panel">
            <div class="panel-header">
              <div>
                <div class="eyebrow">Sync state</div>
                <strong data-testid="syncStatusBadge">${page.syncPanel.badgeText}</strong>
              </div>
              <span class="pill warning">${page.syncPanel.pendingCountLabel}</span>
            </div>
            <p class="muted" data-testid="syncLastSyncedLabel">${page.syncPanel.lastSyncedLabel}</p>
            ${page.syncPanel.lastFailureCode ? `<p class="muted" data-testid="syncFailureCodeLabel">${page.syncPanel.lastFailureCode}</p>` : ''}
          </section>
          <div class="hero-stats" style="margin-top:14px;">
            <div class="hero-stat"><span class="eyebrow">Recent people</span><strong>${page.recentPeople.length}</strong></div>
            <div class="hero-stat"><span class="eyebrow">Search hits</span><strong>${page.searchResults.length}</strong></div>
          </div>
        </div>
      </div>
    </section>

    <section class="metrics">
      <article class="card soft"><div class="card-body"><div class="eyebrow">Workspace</div><div class="metric-value">${page.syncPanel.accountLabel}</div><span class="pill support">Authenticated</span></div></article>
      <article class="card soft"><div class="card-body"><div class="eyebrow">Pending retry</div><div class="metric-value">${page.syncPanel.pendingCount}</div><span class="pill warning">${page.syncPanel.badgeText}</span></div></article>
      <article class="card soft"><div class="card-body"><div class="eyebrow">Search focus</div><div class="metric-value">climate</div><span class="pill success">${page.searchResults.length} matched</span></div></article>
    </section>

    <section class="grid">
      <div style="display:grid;gap:20px;">
        <section class="card"><div class="card-body" style="display:grid;gap:20px;">
          <div class="section-header">
            <div><div class="eyebrow">Recent people</div><h2 class="section-title">Who needs attention next</h2></div>
            <span class="pill support">Read model</span>
          </div>
          <ul class="list">
            ${page.recentPeople.map((person) => `
              <li class="list-item">
                <a href="/people/${person.id}" class="row">
                  <div class="meta">
                    <span class="row-title">${person.name}</span>
                    <span class="row-subtitle">${person.organizationName}</span>
                    <span class="row-subtitle">${person.lastEncounterSummary}</span>
                  </div>
                  <span class="inline-list">${person.circleNames.map((circle) => `<span class="pill support">${circle}</span>`).join('')}</span>
                </a>
              </li>`).join('')}
          </ul>
        </div></section>

        <section class="card soft"><div class="card-body" style="display:grid;gap:20px;">
          <h3 class="card-title">Search results</h3>
          <ul class="list">
            ${page.searchResults.map((person) => `
              <li class="list-item">
                <div class="row">
                  <div class="meta">
                    <span class="row-title">${person.name}</span>
                    <span class="row-subtitle">${person.organizationName}</span>
                  </div>
                  <span class="inline-list">${person.matchReasons.map((reason) => `<span class="pill success">${reason}</span>`).join('')}</span>
                </div>
              </li>`).join('')}
          </ul>
          <div class="muted">Search stays on the existing searchPeople seam and keeps the same climate query used by the continuity contract.</div>
        </div></section>
      </div>

      <div style="display:grid;gap:20px;">
        <section class="card soft"><div class="card-body" style="display:grid;gap:14px;">
          <div class="panel-header"><div><div class="eyebrow">Continuity</div><h3 class="card-title">Retry context is still visible</h3></div><span class="pill warning">${page.syncPanel.badgeText}</span></div>
          <p class="muted">${page.syncPanel.lastFailureSummary ?? 'No retry blockers are currently persisted for this session.'}</p>
          ${page.syncPanel.lastFailurePhase ? `<div class="inline-list"><span class="pill warning">${page.syncPanel.lastFailurePhase}</span>${page.syncPanel.lastFailureCode ? `<span class="pill danger">${page.syncPanel.lastFailureCode}</span>` : ''}</div>` : ''}
        </div></section>

        <section class="card soft"><div class="card-body" style="display:grid;gap:20px;">
          <h3 class="card-title">Companion surfaces</h3>
          <ul class="list">
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">People detail</span><span class="row-subtitle">Merged history, sources, and circles stay on the read-model contract.</span></div><a href="/people/person-jordan" style="font-weight:700;color:var(--accent-primary);">Open Jordan</a></div></li>
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">Circles</span><span class="row-subtitle">Hierarchy, member counts, and smart-rule hints share the same shell.</span></div><a href="/circles" style="font-weight:700;color:var(--accent-primary);">Open circles</a></div></li>
          </ul>
        </div></section>
      </div>
    </section>`
}

function groupTimeline(entries) {
  return entries.reduce((groups, entry) => {
    const key = entry.occurredAt
    groups[key] = [...(groups[key] ?? []), entry]
    return groups
  }, {})
}

function renderPersonBody(page) {
  const groupedTimeline = groupTimeline(page.detail.timeline)
  return `
    <section class="hero card">
      <div class="hero-body">
        <div>
          <div class="eyebrow">Person detail</div>
          <h1 class="title">${page.detail.name}</h1>
          <p class="lede">${page.detail.roleTitle} · ${page.detail.organizationName}</p>
        </div>
        <div style="display:grid;gap:14px;">
          <section class="panel support">
            <div class="panel-header"><div><div class="eyebrow">Read-model sync</div><strong>${page.detail.syncRecencyLabel}</strong></div><span class="pill support">Stable detail seam</span></div>
            <p class="muted">This page continues reading merged identity, encounter history, and source continuity directly from getPersonDetail.</p>
          </section>
          <div class="inline-list">${page.detail.circleNames.map((circle) => `<span class="pill success">${circle}</span>`).join('')}</div>
        </div>
      </div>
    </section>

    <section class="grid">
      <div style="display:grid;gap:20px;">
        <section class="card"><div class="card-body" style="display:grid;gap:20px;">
          <div class="section-header"><div><div class="eyebrow">Identity</div><h2 class="section-title">Merged profile</h2></div><a href="/people" style="font-weight:700;color:var(--accent-primary);">Back to people</a></div>
          <p class="muted">${page.detail.notes}</p>
          <div class="inline-list">${page.detail.circleNames.map((circle) => `<span class="pill support">${circle}</span>`).join('')}</div>
        </div></section>

        <section class="card"><div class="card-body" style="display:grid;gap:20px;">
          <div class="section-header"><div><div class="eyebrow">Timeline</div><h2 class="section-title">Encounter continuity</h2></div><span class="pill support">${page.detail.timeline.length} entries</span></div>
          ${Object.entries(groupedTimeline).map(([date, entries]) => `
            <section class="panel support">
              <span class="eyebrow">${date}</span>
              <ol class="timeline">
                ${entries.map((entry) => `
                  <li class="timeline-item">
                    <div style="display:grid;gap:8px;">
                      <strong>${entry.eventName}</strong>
                      <span class="muted">${entry.locationName}</span>
                      <span class="muted">${entry.notes}</span>
                      <div class="inline-list">${entry.linkedEventName ? `<span class="pill success">${entry.linkedEventName}</span>` : ''}${entry.sourceLabel ? `<span class="pill support">${entry.sourceLabel}</span>` : ''}</div>
                    </div>
                  </li>`).join('')}
              </ol>
            </section>`).join('')}
        </div></section>
      </div>

      <div style="display:grid;gap:20px;">
        <section class="card soft"><div class="card-body" style="display:grid;gap:20px;">
          <h3 class="card-title">Source continuity</h3>
          <ul class="list">${page.detail.sourceCaptures.map((capture) => `
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">${capture.originalFilename}</span><span class="row-subtitle">${capture.kind}</span></div>${capture.remoteAssetID ? `<span class="pill warning">${capture.remoteAssetID}</span>` : `<span class="pill support">Local only</span>`}</div></li>`).join('')}</ul>
          <div class="muted">Imported source evidence remains visible instead of getting flattened into styling-only copy.</div>
        </div></section>

        <section class="card soft"><div class="card-body" style="display:grid;gap:20px;">
          <h3 class="card-title">Circle presence</h3>
          <ul class="list">${page.detail.circleNames.map((circle) => `
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">${circle}</span><span class="row-subtitle">Derived from the persisted people read model.</span></div><span class="pill success">Active</span></div></li>`).join('')}</ul>
        </div></section>
      </div>
    </section>`
}

function renderCirclesBody(page) {
  const totalMembers = page.circles.reduce((sum, circle) => sum + circle.memberCount, 0)
  return `
    <section class="hero card">
      <div class="hero-body">
        <div>
          <div class="eyebrow">Companion circles</div>
          <h1 class="title">See the circle map the same way across surfaces.</h1>
          <p class="lede">Circles now inherit the same warm Bento shell, keeping hierarchy, member counts, and retry context legible without leaving the existing people data seam.</p>
        </div>
        <section class="panel">
          <div class="panel-header"><div><div class="eyebrow">Sync panel</div><strong>${page.syncPanel.badgeText}</strong></div><span class="pill warning">${page.syncPanel.pendingCountLabel}</span></div>
          <p class="muted">${page.syncPanel.lastSyncedLabel}</p>
          ${page.syncPanel.lastFailureSummary ? `<p class="muted">${page.syncPanel.lastFailureSummary}</p>` : ''}
        </section>
      </div>
    </section>

    <section class="metrics">
      <article class="card soft"><div class="card-body"><div class="eyebrow">Circles</div><div class="metric-value">${page.circles.length}</div><span class="pill support">Active groups</span></div></article>
      <article class="card soft"><div class="card-body"><div class="eyebrow">Members</div><div class="metric-value">${totalMembers}</div><span class="pill success">Visible in read model</span></div></article>
      <article class="card soft"><div class="card-body"><div class="eyebrow">Retry state</div><div class="metric-value">${page.syncPanel.pendingCountLabel}</div><span class="pill warning">${page.syncPanel.badgeText}</span></div></article>
    </section>

    <section class="grid">
      <section class="card"><div class="card-body" style="display:grid;gap:20px;">
        <div class="section-header"><div><div class="eyebrow">Circle hierarchy</div><h2 class="section-title">Priority groups</h2></div><a href="/people" style="font-weight:700;color:var(--accent-primary);">Back to people</a></div>
        <ul class="list">${page.circles.map((circle) => `
          <li class="list-item"><div class="row"><div class="meta"><span class="row-title">${circle.emoji} ${circle.name}</span><span class="row-subtitle">${circle.notes}</span><span class="row-subtitle">Seeded smart rule: ${circle.smartRuleSeedSummary}</span></div><span class="pill support">${circle.memberCount} members</span></div></li>`).join('')}</ul>
      </div></section>

      <div style="display:grid;gap:20px;">
        <section class="card soft"><div class="card-body" style="display:grid;gap:14px;">
          <div class="panel-header"><div><div class="eyebrow">Companion status</div><h3 class="card-title">Retry visibility stays explicit</h3></div><span class="pill warning">${page.syncPanel.badgeText}</span></div>
          <p class="muted">${page.syncPanel.lastFailureSummary ?? 'No retry blockers are currently persisted for the active session.'}</p>
        </div></section>

        <section class="card soft"><div class="card-body" style="display:grid;gap:20px;">
          <h3 class="card-title">What this route preserves</h3>
          <ul class="list">
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">Existing session seam</span><span class="row-subtitle">The route still reads via protectAppRoute, getCircles, and getSyncPanel.</span></div><span class="pill support">No bypass</span></div></li>
            <li class="list-item"><div class="row"><div class="meta"><span class="row-title">Consistent shell</span><span class="row-subtitle">The warm Bento frame now matches people overview and person detail.</span></div><span class="pill success">Shared tokens</span></div></li>
          </ul>
        </div></section>
      </div>
    </section>`
=======
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
>>>>>>> gsd/M002/S04
=======
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
>>>>>>> gsd/M002/S04
=======
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
>>>>>>> gsd/M002/S04
=======
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
>>>>>>> gsd/M002/S04
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url || '/', `http://localhost:${port}`)

    if (url.pathname === '/favicon.ico') {
      res.writeHead(204)
      res.end()
      return
    }

    if (url.pathname === '/' || url.pathname === '/people') {
      const page = await renderPeoplePage({ session, seed, query: url.searchParams.get('q') ?? 'climate' })
<<<<<<< HEAD
=======
      const body = `
        <main class="amc-shell">
          <section class="amc-hero">
            <div class="amc-eyebrow">People</div>
            <h1 class="amc-title">Relationship memory that stays calm under load</h1>
            <p class="amc-subtitle">Recent people, contextual recall, and sync attention stay visible in one premium workspace instead of flattening into a bare contact list.</p>
            ${pills([
              `<span class="amc-pill amc-pill--accent" data-testid="syncStatusBadge">${page.syncPanel.badgeText}</span>`,
              `<span class="amc-pill amc-pill--support">${page.syncPanel.pendingCountLabel}</span>`,
              `<span class="amc-pill amc-pill--warm" data-testid="syncLastSyncedLabel">${page.syncPanel.lastSyncedLabel}</span>`
            ])}
            ${page.syncPanel.lastFailureCode ? `<p class="amc-meta" data-testid="syncFailureCodeLabel">${page.syncPanel.lastFailureCode}</p>` : ''}
          </section>

          <section class="amc-two-up">
            <article class="amc-card">
              <div class="amc-eyebrow">Recent relationships</div>
              <h2 class="amc-section-title">The people you are most likely to need next</h2>
              <ul class="amc-list">
                ${page.recentPeople.map((person) => `
                  <li class="amc-list-item">
                    <a href="/people/${person.id}" class="amc-row-title">${person.name}</a>
                    <span class="amc-meta">${person.organizationName}</span>
                    <span class="amc-kicker">${person.lastEncounterSummary}</span>
                  </li>`).join('')}
              </ul>
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Continuity</div>
              <h2 class="amc-section-title">Sync state stays explicit</h2>
              <div class="amc-stack">
                <p class="amc-copy">${page.syncPanel.lastSyncedLabel}</p>
                ${page.syncPanel.lastFailurePhase ? `<p class="amc-copy">Failure phase: ${page.syncPanel.lastFailurePhase}</p>` : ''}
                ${page.syncPanel.lastFailureCode ? `<p class="amc-copy">Failure code: ${page.syncPanel.lastFailureCode}</p>` : ''}
              </div>
            </article>
          </section>

          <section class="amc-grid">
            <article class="amc-card">
              <div class="amc-eyebrow">Recall</div>
              <h2 class="amc-section-title">Search by context, not just name</h2>
              <ul class="amc-list">
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span></li>`).join('')}
              </ul>
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Organization</div>
              <h2 class="amc-section-title"><a href="/circles">Circles</a></h2>
              <p class="amc-copy">Intentional groupings stay visible across the workspace instead of being buried as contact metadata.</p>
            </article>
          </section>
        </main>`

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(shellDocument('People — All My Circles', renderPeopleBody(page)))
      return
    }

    if (url.pathname === '/circles') {
      const page = await renderCirclesPage({ session, seed })
<<<<<<< HEAD
=======
      const body = `
        <main class="amc-shell">
          <section class="amc-hero">
            <div class="amc-eyebrow">Circles</div>
            <h1 class="amc-title">Circles stay visible as the main organizing layer</h1>
            <p class="amc-subtitle">The web companion keeps grouping and sync attention in the same calm premium shell rather than burying circles as metadata.</p>
            ${pills([
              `<span class="amc-pill amc-pill--accent">${page.syncPanel.badgeText}</span>`,
              page.syncPanel.lastFailurePhase ? `<span class="amc-pill amc-pill--danger">${page.syncPanel.lastFailurePhase}</span>` : ''
            ].filter(Boolean))}
          </section>

          <section class="amc-card">
            <div class="amc-eyebrow">Organization</div>
            <h2 class="amc-section-title">Circle membership at a glance</h2>
            <ul class="amc-list">
              ${page.circles.map((circle) => `
                <li class="amc-list-item">
                  <span class="amc-row-title">${circle.name}</span>
                  <span class="amc-meta">${circle.memberCount} members</span>
                  <span class="amc-kicker">${circle.smartRuleSeedSummary}</span>
                </li>`).join('')}
            </ul>
          </section>
        </main>`

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(shellDocument('Circles — All My Circles', renderCirclesBody(page)))
      return
    }

    const personMatch = url.pathname.match(/^\/people\/(.+)$/)
    if (personMatch) {
      const page = await renderPersonDetailPage({ session, seed, id: personMatch[1] })
<<<<<<< HEAD
=======
      const body = `
        <main class="amc-shell">
          <section class="amc-hero">
            <div class="amc-eyebrow">Relationship memory</div>
            <a class="amc-meta" href="/people">← Back to people</a>
            <h1 class="amc-title">${page.detail.name}</h1>
            <p class="amc-subtitle">${page.detail.organizationName}</p>
            ${pills([`<span class="amc-pill amc-pill--accent">${page.detail.syncRecencyLabel}</span>`])}
          </section>

          <section class="amc-detail-grid">
            <article class="amc-card">
              <div class="amc-eyebrow">Identity</div>
              <h2 class="amc-section-title">Circles</h2>
              <ul class="amc-list">
                ${page.detail.circleNames.map((circle) => `<li class="amc-list-item"><span class="amc-row-title">${circle}</span></li>`).join('')}
              </ul>
            </article>
            <article class="amc-card">
              <div class="amc-eyebrow">Encounter history</div>
              <h2 class="amc-section-title">Timeline</h2>
              <ul class="amc-list">
                ${page.detail.timeline.map((entry) => `
                  <li class="amc-list-item">
                    <span class="amc-row-title">${entry.eventName}</span>
                    <span class="amc-meta">${entry.locationName}</span>
                    <span class="amc-kicker">${entry.occurredAt}</span>
                  </li>`).join('')}
              </ul>
            </article>
          </section>
        </main>`

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(shellDocument(`${page.detail.name} — All My Circles`, renderPersonBody(page)))
      return
    }

    res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' })
    res.end('Not found')
  } catch (error) {
    res.writeHead(error?.status || 500, { 'content-type': 'text/plain; charset=utf-8' })
    res.end(error?.code ? `${error.code}: ${error.message}` : String(error))
  }
})

server.listen(port, () => {
  console.log(`web-companion ready on http://127.0.0.1:${port}`)
})
