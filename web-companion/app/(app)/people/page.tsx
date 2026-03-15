import { getCompanionWorkspaceData, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'

export async function renderPeoplePage(input: { session: SessionLike; seed: string; query?: string }) {
  const { user } = protectAppRoute(input.session)
  const workspace = await getCompanionWorkspaceData({
    session: user,
    seed: input.seed,
    query: input.query ?? ''
  })

  return { user, ...workspace }
}

export default async function PeoplePage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPeoplePage({ session, seed: 'synchronized-success-and-failure', query: 'climate' })

  return (
    <main className="amc-shell">
      <section className="amc-hero">
        <div className="amc-eyebrow">People</div>
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
        <h1 className="amc-title">Relationship memory stays readable even when create is blocked</h1>
        <p className="amc-subtitle">
          Recent people, contextual recall, circles, and entitlement diagnostics share one calm workspace so free-tier limits never flatten the network you already saved.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.planPanel.badgeText}</span>
          <span className="amc-pill amc-pill--support">{page.syncPanel.badgeText}</span>
          <span className={`amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}`}>{page.planPanel.refreshLabel}</span>
<<<<<<< HEAD
=======
        <h1 className="amc-title">Relationship memory that stays calm under load</h1>
        <p className="amc-subtitle">
          Recent people, contextual recall, and sync attention stay visible in one premium workspace instead of flattening into a bare contact list.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.syncPanel.badgeText}</span>
          <span className="amc-pill amc-pill--support">{page.syncPanel.pendingCountLabel}</span>
          <span className="amc-pill amc-pill--warm">{page.syncPanel.lastSyncedLabel}</span>
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
        </div>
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
          <div className="amc-eyebrow">Plan status</div>
          <h2 className="amc-section-title">Backend-authenticated entitlement truth</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.planPanel.summary}</p>
            <p className="amc-copy">Source: {page.planPanel.sourceLabel}</p>
            <p className="amc-copy">Usage: {page.planPanel.usageLabel}</p>
            <p className="amc-copy">{page.planPanel.refreshLabel}</p>
            {page.planPanel.lastSuccessfulRefreshLabel ? <p className="amc-copy">{page.planPanel.lastSuccessfulRefreshLabel}</p> : null}
            {page.planPanel.attentionCode ? <p className="amc-copy">Attention code: {page.planPanel.attentionCode}</p> : null}
            {page.planPanel.attentionSummary ? <p className="amc-copy">{page.planPanel.attentionSummary}</p> : null}
            <p className="amc-copy">{page.planPanel.featureGateSummary}</p>
<<<<<<< HEAD
=======
          <div className="amc-eyebrow">Continuity</div>
          <h2 className="amc-section-title">Sync state stays explicit</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.syncPanel.lastSyncedLabel}</p>
            {page.syncPanel.lastFailureCode ? <p className="amc-copy">Failure code: {page.syncPanel.lastFailureCode}</p> : null}
            {page.syncPanel.lastFailurePhase ? <p className="amc-copy">Failure phase: {page.syncPanel.lastFailurePhase}</p> : null}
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
      <section className="amc-card">
        <div className="amc-eyebrow">Create</div>
        <h2 className="amc-section-title">{page.blockedCreate.disabled ? 'Add contact is blocked' : 'Add contact stays available'}</h2>
        <p className="amc-copy">{page.blockedCreate.message}</p>
        {page.blockedCreate.reasonCode ? <p className="amc-copy">Reason code: {page.blockedCreate.reasonCode}</p> : null}
        <div className="amc-action-row">
          <button className="amc-button amc-button--primary" disabled={page.blockedCreate.disabled} type="button">
            {page.blockedCreate.buttonLabel}
          </button>
          {page.blockedCreate.upgradeLabel ? (
            <button className="amc-button amc-button--secondary" type="button">
              {page.blockedCreate.upgradeLabel}
            </button>
          ) : null}
        </div>
      </section>

<<<<<<< HEAD
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Recall</div>
          <h2 className="amc-section-title">Search by context, not just name</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
<<<<<<< HEAD
<<<<<<< HEAD
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.matchReasons.join(' • ')}</span>
=======
>>>>>>> gsd/M002/S04
=======
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.matchReasons.join(' • ')}</span>
>>>>>>> gsd/M003/S01
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
          <div className="amc-eyebrow">Circles</div>
          <h2 className="amc-section-title">Browse existing groups while blocked</h2>
          <ul className="amc-list">
            {page.circles.map((circle) => (
              <li key={circle.id} className="amc-list-item">
                <span className="amc-row-title">{circle.emoji} {circle.name}</span>
                <span className="amc-meta">{circle.memberCount} members</span>
                <span className="amc-kicker">{circle.smartRuleSeedSummary}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Premium workflow gates</div>
          <h2 className="amc-section-title">Locked actions stay explicit</h2>
          <ul className="amc-list">
            {page.featureGates.map((feature) => (
              <li key={feature.key} className="amc-list-item">
                <span className="amc-row-title">{feature.label}</span>
                <span className="amc-meta">{feature.statusLabel}</span>
              </li>
            ))}
          </ul>
<<<<<<< HEAD
=======
          <div className="amc-eyebrow">Workspace</div>
          <h2 className="amc-section-title">Cross-surface continuity</h2>
          <p className="amc-copy">
            The web companion stays aligned with the mobile relationship model and keeps sync attention, recent people, and search results in the same visual language.
          </p>
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
        </article>
      </section>
    </main>
  )
}
