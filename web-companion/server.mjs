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

function layout(title, body) {
  return `<!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>${title}</title>
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
}

<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
function button({ label, tone = 'primary', disabled = false }) {
  return `<button class="amc-button amc-button--${tone}" type="button"${disabled ? ' disabled' : ''}>${label}</button>`
}

function actionRow(values) {
  return `<div class="amc-action-row">${values.join('')}</div>`
}

<<<<<<< HEAD
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url || '/', `http://localhost:${port}`)

    if (url.pathname === '/' || url.pathname === '/people') {
      const page = await renderPeoplePage({ session, seed, query: url.searchParams.get('q') ?? 'climate' })
      const body = `
        <main class="amc-shell">
          <section class="amc-hero">
            <div class="amc-eyebrow">People</div>
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
            <h1 class="amc-title">Relationship memory stays readable even when create is blocked</h1>
            <p class="amc-subtitle">Recent people, contextual recall, circles, and entitlement diagnostics share one calm workspace so free-tier limits never flatten the network you already saved.</p>
            ${pills([
              `<span class="amc-pill amc-pill--accent" data-testid="entitlementBadge">${page.planPanel.badgeText}</span>`,
              `<span class="amc-pill amc-pill--support" data-testid="syncStatusBadge">${page.syncPanel.badgeText}</span>`,
              `<span class="amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}" data-testid="entitlementRefreshLabel">${page.planPanel.refreshLabel}</span>`
            ])}
<<<<<<< HEAD
=======
            <h1 class="amc-title">Relationship memory that stays calm under load</h1>
            <p class="amc-subtitle">Recent people, contextual recall, and sync attention stay visible in one premium workspace instead of flattening into a bare contact list.</p>
            ${pills([
              `<span class="amc-pill amc-pill--accent" data-testid="syncStatusBadge">${page.syncPanel.badgeText}</span>`,
              `<span class="amc-pill amc-pill--support">${page.syncPanel.pendingCountLabel}</span>`,
              `<span class="amc-pill amc-pill--warm" data-testid="syncLastSyncedLabel">${page.syncPanel.lastSyncedLabel}</span>`
            ])}
            ${page.syncPanel.lastFailureCode ? `<p class="amc-meta" data-testid="syncFailureCodeLabel">${page.syncPanel.lastFailureCode}</p>` : ''}
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
              <div class="amc-eyebrow">Plan status</div>
              <h2 class="amc-section-title">Backend-authenticated entitlement truth</h2>
              <div class="amc-stack">
                <p class="amc-copy">${page.planPanel.summary}</p>
                <p class="amc-copy">Source: ${page.planPanel.sourceLabel}</p>
                <p class="amc-copy">Usage: ${page.planPanel.usageLabel}</p>
                <p class="amc-copy">${page.planPanel.refreshLabel}</p>
                ${page.planPanel.lastSuccessfulRefreshLabel ? `<p class="amc-copy">${page.planPanel.lastSuccessfulRefreshLabel}</p>` : ''}
                ${page.planPanel.attentionCode ? `<p class="amc-copy">Attention code: ${page.planPanel.attentionCode}</p>` : ''}
                ${page.planPanel.attentionSummary ? `<p class="amc-copy">${page.planPanel.attentionSummary}</p>` : ''}
                <p class="amc-copy">${page.planPanel.featureGateSummary}</p>
<<<<<<< HEAD
=======
              <div class="amc-eyebrow">Continuity</div>
              <h2 class="amc-section-title">Sync state stays explicit</h2>
              <div class="amc-stack">
                <p class="amc-copy">${page.syncPanel.lastSyncedLabel}</p>
                ${page.syncPanel.lastFailurePhase ? `<p class="amc-copy">Failure phase: ${page.syncPanel.lastFailurePhase}</p>` : ''}
                ${page.syncPanel.lastFailureCode ? `<p class="amc-copy">Failure code: ${page.syncPanel.lastFailureCode}</p>` : ''}
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
              </div>
            </article>
          </section>

<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
          <section class="amc-card">
            <div class="amc-eyebrow">Create</div>
            <h2 class="amc-section-title">${page.blockedCreate.disabled ? 'Add contact is blocked' : 'Add contact stays available'}</h2>
            <p class="amc-copy">${page.blockedCreate.message}</p>
            ${page.blockedCreate.reasonCode ? `<p class="amc-copy" data-testid="blockedCreateReasonCode">Reason code: ${page.blockedCreate.reasonCode}</p>` : ''}
            ${actionRow([
              button({ label: page.blockedCreate.buttonLabel, disabled: page.blockedCreate.disabled }),
              page.blockedCreate.upgradeLabel ? button({ label: page.blockedCreate.upgradeLabel, tone: 'secondary' }) : ''
            ].filter(Boolean))}
          </section>

<<<<<<< HEAD
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
          <section class="amc-grid">
            <article class="amc-card">
              <div class="amc-eyebrow">Recall</div>
              <h2 class="amc-section-title">Search by context, not just name</h2>
              <ul class="amc-list">
<<<<<<< HEAD
<<<<<<< HEAD
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span><span class="amc-meta">${person.organizationName}</span><span class="amc-kicker">${person.matchReasons.join(' • ')}</span></li>`).join('')}
=======
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span></li>`).join('')}
>>>>>>> gsd/M002/S04
=======
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span><span class="amc-meta">${person.organizationName}</span><span class="amc-kicker">${person.matchReasons.join(' • ')}</span></li>`).join('')}
>>>>>>> gsd/M003/S01
              </ul>
            </article>

            <article class="amc-card">
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
              <div class="amc-eyebrow">Circles</div>
              <h2 class="amc-section-title"><a href="/circles">Browse existing groups while blocked</a></h2>
              <ul class="amc-list">
                ${page.circles.map((circle) => `<li class="amc-list-item"><span class="amc-row-title">${circle.emoji} ${circle.name}</span><span class="amc-meta">${circle.memberCount} members</span><span class="amc-kicker">${circle.smartRuleSeedSummary}</span></li>`).join('')}
              </ul>
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Premium workflow gates</div>
              <h2 class="amc-section-title">Locked actions stay explicit</h2>
              <ul class="amc-list">
                ${page.featureGates.map((feature) => `<li class="amc-list-item"><span class="amc-row-title">${feature.label}</span><span class="amc-meta">${feature.statusLabel}</span></li>`).join('')}
              </ul>
<<<<<<< HEAD
=======
              <div class="amc-eyebrow">Organization</div>
              <h2 class="amc-section-title"><a href="/circles">Circles</a></h2>
              <p class="amc-copy">Intentional groupings stay visible across the workspace instead of being buried as contact metadata.</p>
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
            </article>
          </section>
        </main>`

      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(layout('People — All My Circles', body))
      return
    }

    if (url.pathname === '/circles') {
      const page = await renderCirclesPage({ session, seed })
      const body = `
        <main class="amc-shell">
          <section class="amc-hero">
            <div class="amc-eyebrow">Circles</div>
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
            <h1 class="amc-title">Circles remain usable while premium actions stay gated</h1>
            <p class="amc-subtitle">Grouping, browse access, and search continuity remain visible on the web even when the entitlement snapshot says create or export needs an upgrade.</p>
            ${pills([
              `<span class="amc-pill amc-pill--accent">${page.planPanel.badgeText}</span>`,
              `<span class="amc-pill amc-pill--support">${page.syncPanel.badgeText}</span>`,
              `<span class="amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}">${page.planPanel.refreshLabel}</span>`
            ])}
          </section>

          <section class="amc-two-up">
            <article class="amc-card">
              <div class="amc-eyebrow">Organization</div>
              <h2 class="amc-section-title">Circle membership at a glance</h2>
              <ul class="amc-list">
                ${page.circles.map((circle) => `
                  <li class="amc-list-item">
                    <span class="amc-row-title">${circle.emoji} ${circle.name}</span>
                    <span class="amc-meta">${circle.memberCount} members</span>
                    <span class="amc-kicker">${circle.smartRuleSeedSummary}</span>
                  </li>`).join('')}
              </ul>
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Plan status</div>
              <h2 class="amc-section-title">Workspace controls follow the same entitlement snapshot</h2>
              <div class="amc-stack">
                <p class="amc-copy">${page.planPanel.summary}</p>
                <p class="amc-copy">Source: ${page.planPanel.sourceLabel}</p>
                <p class="amc-copy">Usage: ${page.planPanel.usageLabel}</p>
                <p class="amc-copy">${page.planPanel.refreshLabel}</p>
                ${page.planPanel.attentionCode ? `<p class="amc-copy">Attention code: ${page.planPanel.attentionCode}</p>` : ''}
                ${page.planPanel.attentionSummary ? `<p class="amc-copy">${page.planPanel.attentionSummary}</p>` : ''}
                <p class="amc-copy">${page.planPanel.featureGateSummary}</p>
              </div>
            </article>
<<<<<<< HEAD
          </section>

          <section class="amc-grid">
            <article class="amc-card">
              <div class="amc-eyebrow">Create</div>
              <h2 class="amc-section-title">Blocked-create messaging stays visible</h2>
              <p class="amc-copy">${page.blockedCreate.message}</p>
              ${page.blockedCreate.reasonCode ? `<p class="amc-copy">Reason code: ${page.blockedCreate.reasonCode}</p>` : ''}
              ${actionRow([
                button({ label: page.blockedCreate.buttonLabel, disabled: page.blockedCreate.disabled }),
                page.blockedCreate.upgradeLabel ? button({ label: page.blockedCreate.upgradeLabel, tone: 'secondary' }) : ''
              ].filter(Boolean))}
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Premium actions</div>
              <h2 class="amc-section-title">Export and bulk tools stay honest</h2>
              <ul class="amc-list">
                ${page.featureGates.map((feature) => `<li class="amc-list-item"><span class="amc-row-title">${feature.label}</span><span class="amc-meta">${feature.statusLabel}</span></li>`).join('')}
              </ul>
              ${actionRow([
                button({ label: 'Export workspace', tone: 'secondary', disabled: !page.entitlement.featureGates.workspaceExport }),
                button({ label: 'Bulk organize', tone: 'secondary', disabled: !page.entitlement.featureGates.bulkOperations })
              ])}
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Recall continuity</div>
              <h2 class="amc-section-title">Search stays readable across the workspace</h2>
              <ul class="amc-list">
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span><span class="amc-meta">${person.organizationName}</span><span class="amc-kicker">${person.matchReasons.join(' • ')}</span></li>`).join('')}
              </ul>
            </article>
          </section>
=======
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
>>>>>>> gsd/M002/S04
=======
          </section>

          <section class="amc-grid">
            <article class="amc-card">
              <div class="amc-eyebrow">Create</div>
              <h2 class="amc-section-title">Blocked-create messaging stays visible</h2>
              <p class="amc-copy">${page.blockedCreate.message}</p>
              ${page.blockedCreate.reasonCode ? `<p class="amc-copy">Reason code: ${page.blockedCreate.reasonCode}</p>` : ''}
              ${actionRow([
                button({ label: page.blockedCreate.buttonLabel, disabled: page.blockedCreate.disabled }),
                page.blockedCreate.upgradeLabel ? button({ label: page.blockedCreate.upgradeLabel, tone: 'secondary' }) : ''
              ].filter(Boolean))}
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Premium actions</div>
              <h2 class="amc-section-title">Export and bulk tools stay honest</h2>
              <ul class="amc-list">
                ${page.featureGates.map((feature) => `<li class="amc-list-item"><span class="amc-row-title">${feature.label}</span><span class="amc-meta">${feature.statusLabel}</span></li>`).join('')}
              </ul>
              ${actionRow([
                button({ label: 'Export workspace', tone: 'secondary', disabled: !page.entitlement.featureGates.workspaceExport }),
                button({ label: 'Bulk organize', tone: 'secondary', disabled: !page.entitlement.featureGates.bulkOperations })
              ])}
            </article>

            <article class="amc-card">
              <div class="amc-eyebrow">Recall continuity</div>
              <h2 class="amc-section-title">Search stays readable across the workspace</h2>
              <ul class="amc-list">
                ${page.searchResults.map((person) => `<li class="amc-list-item"><span class="amc-row-title">${person.name}</span><span class="amc-meta">${person.organizationName}</span><span class="amc-kicker">${person.matchReasons.join(' • ')}</span></li>`).join('')}
              </ul>
            </article>
          </section>
>>>>>>> gsd/M003/S01
        </main>`

      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(layout('Circles — All My Circles', body))
      return
    }

    const personMatch = url.pathname.match(/^\/people\/(.+)$/)
    if (personMatch) {
      const page = await renderPersonDetailPage({ session, seed, id: personMatch[1] })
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

      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(layout(`${page.detail.name} — All My Circles`, body))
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
