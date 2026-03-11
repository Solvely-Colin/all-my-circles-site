import http from 'node:http'
import { renderPeoplePage } from './app/(app)/people/page.js'
import { renderPersonDetailPage } from './app/(app)/people/[id]/page.js'
import { renderCirclesPage } from './app/(app)/circles/page.js'

const port = Number(process.env.PORT || 3000)
const seed = process.env.WEB_COMPANION_SEED || 'synchronized-success-and-failure'
const session = { userId: 'user-123', email: 'morgan@example.com' }

function layout(title, body) {
  return `<!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>${title}</title>
      <style>
        :root { color-scheme: dark; font-family: Georgia, 'Times New Roman', serif; }
        body { margin: 0; background: #111015; color: #f6f1e8; }
        main { max-width: 1100px; margin: 0 auto; padding: 40px 24px 64px; }
        .shell { display: grid; gap: 24px; }
        .card { background: linear-gradient(180deg, rgba(255,255,255,0.06), rgba(255,255,255,0.02)); border: 1px solid rgba(255,255,255,0.12); border-radius: 24px; padding: 20px; }
        .badge { display: inline-flex; padding: 8px 14px; border-radius: 999px; background: #d97706; color: #111015; font-weight: 700; }
        a { color: #f6f1e8; }
        ul { padding-left: 18px; }
        .meta { color: #d6cfc1; }
        .grid { display: grid; grid-template-columns: repeat(auto-fit,minmax(280px,1fr)); gap: 20px; }
      </style>
    </head>
    <body>
      <main>${body}</main>
    </body>
  </html>`
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url || '/', `http://localhost:${port}`)

    if (url.pathname === '/' || url.pathname === '/people') {
      const page = await renderPeoplePage({ session, seed, query: url.searchParams.get('q') ?? 'climate' })
      const body = `
        <div class="shell">
          <section class="card">
            <div class="badge" data-testid="syncStatusBadge">${page.syncPanel.badgeText}</div>
            <p class="meta" data-testid="syncLastSyncedLabel">${page.syncPanel.lastSyncedLabel}</p>
            <p class="meta" data-testid="syncFailureCodeLabel">${page.syncPanel.lastFailureCode ?? ''}</p>
          </section>
          <section class="grid">
            <article class="card">
              <h1>Recent people</h1>
              <ul>
                ${page.recentPeople.map((person) => `<li><a href="/people/${person.id}">${person.name}</a> — ${person.organizationName}</li>`).join('')}
              </ul>
            </article>
            <article class="card">
              <h2>Search: climate</h2>
              <ul>
                ${page.searchResults.map((person) => `<li>${person.name}</li>`).join('')}
              </ul>
            </article>
            <article class="card">
              <h2><a href="/circles">Circles</a></h2>
              <p class="meta">Authenticated view of synchronized relationship memory.</p>
            </article>
          </section>
        </div>`
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(layout('People — All My Circles', body))
      return
    }

    if (url.pathname === '/circles') {
      const page = await renderCirclesPage({ session, seed })
      const body = `
        <div class="shell">
          <section class="card">
            <div class="badge">${page.syncPanel.badgeText}</div>
            <p class="meta">${page.syncPanel.lastFailurePhase ?? ''}</p>
          </section>
          <section class="card">
            <h1>Circles</h1>
            <ul>
              ${page.circles.map((circle) => `<li>${circle.name} — ${circle.memberCount} members</li>`).join('')}
            </ul>
          </section>
        </div>`
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
      res.end(layout('Circles — All My Circles', body))
      return
    }

    const personMatch = url.pathname.match(/^\/people\/(.+)$/)
    if (personMatch) {
      const page = await renderPersonDetailPage({ session, seed, id: personMatch[1] })
      const body = `
        <div class="shell">
          <section class="card">
            <a href="/people">← Back to people</a>
            <h1>${page.detail.name}</h1>
            <p>${page.detail.organizationName}</p>
            <p class="meta">${page.detail.syncRecencyLabel}</p>
          </section>
          <section class="grid">
            <article class="card">
              <h2>Circles</h2>
              <ul>${page.detail.circleNames.map((circle) => `<li>${circle}</li>`).join('')}</ul>
            </article>
            <article class="card">
              <h2>Timeline</h2>
              <ul>${page.detail.timeline.map((entry) => `<li>${entry.eventName} — ${entry.locationName}</li>`).join('')}</ul>
            </article>
          </section>
        </div>`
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
