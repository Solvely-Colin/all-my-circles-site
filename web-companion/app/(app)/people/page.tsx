import { getRecentPeople, getSyncPanel, searchPeople, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'
import { BentoShell } from '../../../components/bento-shell'
import {
  BentoListCard,
  BentoMetricCard,
  BentoPanel,
  BentoPill,
  BentoSectionHeader,
  BentoStatusCard
} from '../../../components/bento-primitives'

export async function renderPeoplePage(input: { session: SessionLike; seed: string; query?: string }) {
  const { user } = protectAppRoute(input.session)
  const [recentPeople, syncPanel, searchResults] = await Promise.all([
    getRecentPeople({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed }),
    searchPeople({ session: user, seed: input.seed, query: input.query ?? '' })
  ])

  return { user, recentPeople, syncPanel, searchResults }
}

function syncTone(badgeText: string) {
  switch (badgeText) {
    case 'Up to date':
      return 'success' as const
    case 'Syncing':
      return 'support' as const
    case 'Needs attention':
      return 'warning' as const
    default:
      return 'neutral' as const
  }
}

export default async function PeoplePage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPeoplePage({ session, seed: 'synchronized-success-and-failure', query: 'climate' })
  const tone = syncTone(page.syncPanel.badgeText)

  return (
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
    <BentoShell
      eyebrow="Companion people"
      title="Keep the live circle memory legible at a glance."
      description="The companion stays on the existing sync and read-model seam while turning recency, open retries, and recent people into the same warm Bento hierarchy as the mobile refresh."
      aside={
        <div className="amc-stack">
          <BentoPanel tone={tone}>
            <div className="amc-card__header">
              <div className="amc-stack amc-stack--tight">
                <span className="amc-eyebrow">Sync state</span>
                <strong data-testid="syncStatusBadge">{page.syncPanel.badgeText}</strong>
              </div>
              <BentoPill tone={tone}>{page.syncPanel.pendingCountLabel}</BentoPill>
            </div>
            <p className="amc-copy-reset amc-muted" data-testid="syncLastSyncedLabel">
              {page.syncPanel.lastSyncedLabel}
            </p>
            {page.syncPanel.lastFailureCode ? (
              <p className="amc-copy-reset amc-muted" data-testid="syncFailureCodeLabel">
                {page.syncPanel.lastFailureCode}
              </p>
            ) : null}
          </BentoPanel>
          <div className="amc-hero-stats">
            <div className="amc-hero-stat">
              <span className="amc-eyebrow">Recent people</span>
              <strong>{page.recentPeople.length}</strong>
            </div>
            <div className="amc-hero-stat">
              <span className="amc-eyebrow">Search hits</span>
              <strong>{page.searchResults.length}</strong>
            </div>
          </div>
        </div>
      }
    >
      <section className="amc-grid amc-grid--metrics">
        <BentoMetricCard label="Workspace" value={page.syncPanel.accountLabel} hint="Authenticated" tone="support" />
        <BentoMetricCard label="Pending retry" value={String(page.syncPanel.pendingCount)} hint={page.syncPanel.badgeText} tone={tone} />
        <BentoMetricCard label="Search focus" value="climate" hint={`${page.searchResults.length} matched`} tone="success" />
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
    <main className="amc-shell">
      <section className="amc-hero">
        <div className="amc-eyebrow">People</div>
        <h1 className="amc-title">Relationship memory that stays calm under load</h1>
        <p className="amc-subtitle">
          Recent people, contextual recall, and sync attention stay visible in one premium workspace instead of flattening into a bare contact list.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.syncPanel.badgeText}</span>
          <span className="amc-pill amc-pill--support">{page.syncPanel.pendingCountLabel}</span>
          <span className="amc-pill amc-pill--warm">{page.syncPanel.lastSyncedLabel}</span>
        </div>
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
      </section>

      <section className="amc-two-up">
        <article className="amc-card">
          <div className="amc-eyebrow">Recent relationships</div>
          <h2 className="amc-section-title">The people you are most likely to need next</h2>
          <ul className="amc-list">
            {page.recentPeople.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.lastEncounterSummary}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Continuity</div>
          <h2 className="amc-section-title">Sync state stays explicit</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.syncPanel.lastSyncedLabel}</p>
            {page.syncPanel.lastFailureCode ? <p className="amc-copy">Failure code: {page.syncPanel.lastFailureCode}</p> : null}
            {page.syncPanel.lastFailurePhase ? <p className="amc-copy">Failure phase: {page.syncPanel.lastFailurePhase}</p> : null}
          </div>
        </article>
      </section>

      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Recall</div>
          <h2 className="amc-section-title">Search by context, not just name</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Workspace</div>
          <h2 className="amc-section-title">Cross-surface continuity</h2>
          <p className="amc-copy">
            The web companion stays aligned with the mobile relationship model and keeps sync attention, recent people, and search results in the same visual language.
          </p>
        </article>
>>>>>>> gsd/M002/S04
      </section>

      <section className="amc-two-up">
        <article className="amc-card">
          <div className="amc-eyebrow">Recent relationships</div>
          <h2 className="amc-section-title">The people you are most likely to need next</h2>
          <ul className="amc-list">
            {page.recentPeople.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.lastEncounterSummary}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Continuity</div>
          <h2 className="amc-section-title">Sync state stays explicit</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.syncPanel.lastSyncedLabel}</p>
            {page.syncPanel.lastFailureCode ? <p className="amc-copy">Failure code: {page.syncPanel.lastFailureCode}</p> : null}
            {page.syncPanel.lastFailurePhase ? <p className="amc-copy">Failure phase: {page.syncPanel.lastFailurePhase}</p> : null}
          </div>
        </article>
      </section>

      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Recall</div>
          <h2 className="amc-section-title">Search by context, not just name</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Workspace</div>
          <h2 className="amc-section-title">Cross-surface continuity</h2>
          <p className="amc-copy">
            The web companion stays aligned with the mobile relationship model and keeps sync attention, recent people, and search results in the same visual language.
          </p>
        </article>
>>>>>>> gsd/M002/S04
      </section>

      <section className="amc-two-up">
        <article className="amc-card">
          <div className="amc-eyebrow">Recent relationships</div>
          <h2 className="amc-section-title">The people you are most likely to need next</h2>
          <ul className="amc-list">
            {page.recentPeople.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.lastEncounterSummary}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Continuity</div>
          <h2 className="amc-section-title">Sync state stays explicit</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.syncPanel.lastSyncedLabel}</p>
            {page.syncPanel.lastFailureCode ? <p className="amc-copy">Failure code: {page.syncPanel.lastFailureCode}</p> : null}
            {page.syncPanel.lastFailurePhase ? <p className="amc-copy">Failure phase: {page.syncPanel.lastFailurePhase}</p> : null}
          </div>
        </article>
      </section>

      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Recall</div>
          <h2 className="amc-section-title">Search by context, not just name</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Workspace</div>
          <h2 className="amc-section-title">Cross-surface continuity</h2>
          <p className="amc-copy">
            The web companion stays aligned with the mobile relationship model and keeps sync attention, recent people, and search results in the same visual language.
          </p>
        </article>
>>>>>>> gsd/M002/S04
      </section>

      <section className="amc-two-up">
        <article className="amc-card">
          <div className="amc-eyebrow">Recent relationships</div>
          <h2 className="amc-section-title">The people you are most likely to need next</h2>
          <ul className="amc-list">
            {page.recentPeople.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.lastEncounterSummary}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Continuity</div>
          <h2 className="amc-section-title">Sync state stays explicit</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.syncPanel.lastSyncedLabel}</p>
            {page.syncPanel.lastFailureCode ? <p className="amc-copy">Failure code: {page.syncPanel.lastFailureCode}</p> : null}
            {page.syncPanel.lastFailurePhase ? <p className="amc-copy">Failure phase: {page.syncPanel.lastFailurePhase}</p> : null}
          </div>
        </article>
      </section>

      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Recall</div>
          <h2 className="amc-section-title">Search by context, not just name</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Workspace</div>
          <h2 className="amc-section-title">Cross-surface continuity</h2>
          <p className="amc-copy">
            The web companion stays aligned with the mobile relationship model and keeps sync attention, recent people, and search results in the same visual language.
          </p>
        </article>
>>>>>>> gsd/M002/S04
      </section>

      <section className="amc-grid amc-grid--main-aside">
        <div className="amc-stack">
          <section className="amc-card">
            <div className="amc-card__body amc-stack">
              <BentoSectionHeader
                eyebrow="Recent people"
                title="Who needs attention next"
                meta={<BentoPill tone="support">Read model</BentoPill>}
              />
              <ul className="amc-list">
                {page.recentPeople.map((person) => (
                  <li key={person.id} className="amc-list-item amc-list-item--interactive">
                    <a href={`/people/${person.id}`} className="amc-list-row">
                      <div className="amc-list-row__meta">
                        <span className="amc-list-row__title">{person.name}</span>
                        <span className="amc-list-row__subtitle">{person.organizationName}</span>
                        <span className="amc-list-row__subtitle">{person.lastEncounterSummary}</span>
                      </div>
                      <span className="amc-inline-list">
                        {person.circleNames.map((circle) => (
                          <BentoPill key={circle} tone="support">
                            {circle}
                          </BentoPill>
                        ))}
                      </span>
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          </section>

          <BentoListCard
            title="Search results"
            items={page.searchResults.map((person) => (
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">{person.name}</span>
                  <span className="amc-list-row__subtitle">{person.organizationName}</span>
                </div>
                <span className="amc-inline-list">
                  {person.matchReasons.map((reason) => (
                    <BentoPill key={reason} tone="success">
                      {reason}
                    </BentoPill>
                  ))}
                </span>
              </div>
            ))}
            footer={<span className="amc-muted">Search stays on the existing `searchPeople` seam and keeps the same climate query used by the continuity contract.</span>}
          />
        </div>

        <div className="amc-stack">
          <BentoStatusCard
            eyebrow="Continuity"
            title="Retry context is still visible"
            body={page.syncPanel.lastFailureSummary ?? 'No retry blockers are currently persisted for this session.'}
            tone={page.syncPanel.lastFailureSummary ? 'warning' : 'success'}
            meta={<BentoPill tone={tone}>{page.syncPanel.badgeText}</BentoPill>}
            footer={
              page.syncPanel.lastFailurePhase ? (
                <div className="amc-inline-list">
                  <BentoPill tone="warning">{page.syncPanel.lastFailurePhase}</BentoPill>
                  {page.syncPanel.lastFailureCode ? <BentoPill tone="danger">{page.syncPanel.lastFailureCode}</BentoPill> : null}
                </div>
              ) : undefined
            }
          />

          <BentoListCard
            title="Companion surfaces"
            items={[
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">People detail</span>
                  <span className="amc-list-row__subtitle">Merged history, sources, and circles stay on the read-model contract.</span>
                </div>
                <a href="/people/person-jordan" className="amc-link-inline">
                  Open Jordan
                </a>
              </div>,
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">Circles</span>
                  <span className="amc-list-row__subtitle">Hierarchy, member counts, and smart-rule hints share the same shell.</span>
                </div>
                <a href="/circles" className="amc-link-inline">
                  Open circles
                </a>
              </div>
            ]}
          />
        </div>
      </section>
    </BentoShell>
  )
}
