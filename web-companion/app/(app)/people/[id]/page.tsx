import { getPersonDetail, type WebSession } from '../../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../../lib/auth/session'

export async function renderPersonDetailPage(input: { session: SessionLike; seed: string; id: string }) {
  const { user } = protectAppRoute(input.session)
  const detail = await getPersonDetail({ session: user, seed: input.seed, id: input.id })
  return { user, detail }
}

export default async function PersonDetailPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPersonDetailPage({ session, seed: 'synchronized-success-and-failure', id: 'person-jordan' })

  return (
    <main className="amc-shell">
      <section className="amc-hero">
        <div className="amc-eyebrow">Relationship memory</div>
        <h1 className="amc-title">{page.detail.name}</h1>
        <p className="amc-subtitle">{page.detail.organizationName}</p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.detail.syncRecencyLabel}</span>
        </div>
      </section>

      <section className="amc-detail-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Identity</div>
          <h2 className="amc-section-title">Circles</h2>
          <ul className="amc-list">
            {page.detail.circleNames.map((circle) => (
              <li key={circle} className="amc-list-item">
                <span className="amc-row-title">{circle}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Encounter history</div>
          <h2 className="amc-section-title">Timeline</h2>
          <ul className="amc-list">
            {page.detail.timeline.map((entry) => (
              <li key={entry.id} className="amc-list-item">
                <span className="amc-row-title">{entry.eventName}</span>
                <span className="amc-meta">{entry.locationName}</span>
                <span className="amc-kicker">{entry.occurredAt}</span>
              </li>
            ))}
          </ul>
        </article>
      </section>
    </main>
  )
}
