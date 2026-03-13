import { getPersonDetail, type WebSession } from '../../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../../lib/auth/session'
import { BentoShell } from '../../../../components/bento-shell'
import { BentoListCard, BentoPanel, BentoPill, BentoSectionHeader, BentoTimeline } from '../../../../components/bento-primitives'

export async function renderPersonDetailPage(input: { session: SessionLike; seed: string; id: string }) {
  const { user } = protectAppRoute(input.session)
  const detail = await getPersonDetail({ session: user, seed: input.seed, id: input.id })
  return { user, detail }
}

function groupTimeline(entries: Awaited<ReturnType<typeof renderPersonDetailPage>>['detail']['timeline']) {
  return entries.reduce<Record<string, typeof entries>>((groups, entry) => {
    const key = entry.occurredAt
    groups[key] = [...(groups[key] ?? []), entry]
    return groups
  }, {})
}

export default async function PersonDetailPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPersonDetailPage({ session, seed: 'synchronized-success-and-failure', id: 'person-jordan' })
  const groupedTimeline = groupTimeline(page.detail.timeline)

  return (
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
    <BentoShell
      eyebrow="Person detail"
      title={page.detail.name}
      description={`${page.detail.roleTitle} · ${page.detail.organizationName}`}
      aside={
        <div className="amc-stack">
          <BentoPanel tone="support">
            <div className="amc-card__header">
              <div className="amc-stack amc-stack--tight">
                <span className="amc-eyebrow">Read-model sync</span>
                <strong>{page.detail.syncRecencyLabel}</strong>
              </div>
              <BentoPill tone="support">Stable detail seam</BentoPill>
            </div>
            <p className="amc-copy-reset amc-muted">This page continues reading merged identity, encounter history, and source continuity directly from `getPersonDetail`.</p>
          </BentoPanel>
          <div className="amc-inline-list">
            {page.detail.circleNames.map((circle) => (
              <BentoPill key={circle} tone="success">
                {circle}
              </BentoPill>
            ))}
          </div>
        </div>
      }
    >
      <section className="amc-grid amc-grid--main-aside">
        <div className="amc-stack">
          <section className="amc-card">
            <div className="amc-card__body amc-stack">
              <BentoSectionHeader eyebrow="Identity" title="Merged profile" meta={<a href="/people" className="amc-link-inline">Back to people</a>} />
              <p className="amc-copy-reset amc-muted">{page.detail.notes}</p>
              <div className="amc-inline-list">
                {page.detail.circleNames.map((circle) => (
                  <BentoPill key={circle} tone="support">
                    {circle}
                  </BentoPill>
                ))}
              </div>
            </div>
          </section>

          <section className="amc-card">
            <div className="amc-card__body amc-stack">
              <BentoSectionHeader eyebrow="Timeline" title="Encounter continuity" meta={<BentoPill tone="support">{page.detail.timeline.length} entries</BentoPill>} />
              {Object.entries(groupedTimeline).map(([date, entries]) => (
                <section key={date} className="amc-panel amc-panel--support">
                  <span className="amc-eyebrow">{date}</span>
                  <BentoTimeline
                    items={entries.map((entry) => (
                      <div className="amc-stack amc-stack--tight">
                        <strong>{entry.eventName}</strong>
                        <span className="amc-muted">{entry.locationName}</span>
                        <span className="amc-muted">{entry.notes}</span>
                        <div className="amc-inline-list">
                          {entry.linkedEventName ? <BentoPill tone="success">{entry.linkedEventName}</BentoPill> : null}
                          {entry.sourceLabel ? <BentoPill tone="support">{entry.sourceLabel}</BentoPill> : null}
                        </div>
                      </div>
                    ))}
                  />
                </section>
              ))}
            </div>
          </section>
        </div>

        <div className="amc-stack">
          <BentoListCard
            title="Source continuity"
            items={page.detail.sourceCaptures.map((capture) => (
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">{capture.originalFilename}</span>
                  <span className="amc-list-row__subtitle">{capture.kind}</span>
                </div>
                {capture.remoteAssetID ? <BentoPill tone="warning">{capture.remoteAssetID}</BentoPill> : <BentoPill tone="neutral">Local only</BentoPill>}
              </div>
            ))}
            footer={<span className="amc-muted">Imported source evidence remains visible instead of getting flattened into styling-only copy.</span>}
          />

          <BentoListCard
            title="Circle presence"
            items={page.detail.circleNames.map((circle) => (
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">{circle}</span>
                  <span className="amc-list-row__subtitle">Derived from the persisted people read model.</span>
                </div>
                <BentoPill tone="success">Active</BentoPill>
              </div>
            ))}
          />
        </div>
      </section>
    </BentoShell>
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
>>>>>>> gsd/M002/S04
  )
}
