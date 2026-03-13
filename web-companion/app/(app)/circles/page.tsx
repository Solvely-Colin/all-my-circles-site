import { getCircles, getSyncPanel, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'
import { BentoShell } from '../../../components/bento-shell'
import { BentoListCard, BentoMetricCard, BentoPanel, BentoPill, BentoSectionHeader, BentoStatusCard } from '../../../components/bento-primitives'

export async function renderCirclesPage(input: { session: SessionLike; seed: string }) {
  const { user } = protectAppRoute(input.session)
  const [circles, syncPanel] = await Promise.all([
    getCircles({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed })
  ])
  return { user, circles, syncPanel }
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

export default async function CirclesPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderCirclesPage({ session, seed: 'synchronized-success-and-failure' })
  const tone = syncTone(page.syncPanel.badgeText)
  const totalMembers = page.circles.reduce((sum, circle) => sum + circle.memberCount, 0)

  return (
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
    <BentoShell
      eyebrow="Companion circles"
      title="See the circle map the same way across surfaces."
      description="Circles now inherit the same warm Bento shell, keeping hierarchy, member counts, and retry context legible without leaving the existing people data seam."
      aside={
        <BentoPanel tone={tone}>
          <div className="amc-card__header">
            <div className="amc-stack amc-stack--tight">
              <span className="amc-eyebrow">Sync panel</span>
              <strong>{page.syncPanel.badgeText}</strong>
            </div>
            <BentoPill tone={tone}>{page.syncPanel.pendingCountLabel}</BentoPill>
          </div>
          <p className="amc-copy-reset amc-muted">{page.syncPanel.lastSyncedLabel}</p>
          {page.syncPanel.lastFailureSummary ? <p className="amc-copy-reset amc-muted">{page.syncPanel.lastFailureSummary}</p> : null}
        </BentoPanel>
      }
    >
      <section className="amc-grid amc-grid--metrics">
        <BentoMetricCard label="Circles" value={String(page.circles.length)} hint="Active groups" tone="support" />
        <BentoMetricCard label="Members" value={String(totalMembers)} hint="Visible in read model" tone="success" />
        <BentoMetricCard label="Retry state" value={page.syncPanel.pendingCountLabel} hint={page.syncPanel.badgeText} tone={tone} />
      </section>

      <section className="amc-grid amc-grid--main-aside">
        <section className="amc-card">
          <div className="amc-card__body amc-stack">
            <BentoSectionHeader eyebrow="Circle hierarchy" title="Priority groups" meta={<a href="/people" className="amc-link-inline">Back to people</a>} />
            <ul className="amc-list">
              {page.circles.map((circle) => (
                <li key={circle.id} className="amc-list-item amc-list-item--interactive">
                  <div className="amc-list-row">
                    <div className="amc-list-row__meta">
                      <span className="amc-list-row__title">{circle.emoji} {circle.name}</span>
                      <span className="amc-list-row__subtitle">{circle.notes}</span>
                      <span className="amc-list-row__subtitle">Seeded smart rule: {circle.smartRuleSeedSummary}</span>
                    </div>
                    <BentoPill tone="support">{circle.memberCount} members</BentoPill>
                  </div>
                </li>
              ))}
            </ul>
          </div>
        </section>

        <div className="amc-stack">
          <BentoStatusCard
            eyebrow="Companion status"
            title="Retry visibility stays explicit"
            body={page.syncPanel.lastFailureSummary ?? 'No retry blockers are currently persisted for the active session.'}
            tone={page.syncPanel.lastFailureSummary ? 'warning' : 'success'}
            meta={<BentoPill tone={tone}>{page.syncPanel.badgeText}</BentoPill>}
          />

          <BentoListCard
            title="What this route preserves"
            items={[
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">Existing session seam</span>
                  <span className="amc-list-row__subtitle">The route still reads via `protectAppRoute`, `getCircles`, and `getSyncPanel`.</span>
                </div>
                <BentoPill tone="support">No bypass</BentoPill>
              </div>,
              <div className="amc-list-row">
                <div className="amc-list-row__meta">
                  <span className="amc-list-row__title">Consistent shell</span>
                  <span className="amc-list-row__subtitle">The warm Bento frame now matches people overview and person detail.</span>
                </div>
                <BentoPill tone="success">Shared tokens</BentoPill>
              </div>
            ]}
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
        <div className="amc-eyebrow">Circles</div>
        <h1 className="amc-title">Circles stay visible as the main organizing layer</h1>
        <p className="amc-subtitle">
          The web companion keeps grouping and sync attention in the same calm premium shell rather than burying circles as metadata.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.syncPanel.badgeText}</span>
          {page.syncPanel.lastFailurePhase ? <span className="amc-pill amc-pill--danger">{page.syncPanel.lastFailurePhase}</span> : null}
        </div>
      </section>

      <section className="amc-card">
        <div className="amc-eyebrow">Organization</div>
        <h2 className="amc-section-title">Circle membership at a glance</h2>
        <ul className="amc-list">
          {page.circles.map((circle) => (
            <li key={circle.id} className="amc-list-item">
              <span className="amc-row-title">{circle.name}</span>
              <span className="amc-meta">{circle.memberCount} members</span>
              <span className="amc-kicker">{circle.smartRuleSeedSummary}</span>
            </li>
          ))}
        </ul>
      </section>
    </main>
>>>>>>> gsd/M002/S04
  )
}
