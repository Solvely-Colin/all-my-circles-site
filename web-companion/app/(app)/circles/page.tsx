import { getCompanionWorkspaceData, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'

export async function renderCirclesPage(input: { session: SessionLike; seed: string }) {
  const { user } = protectAppRoute(input.session)
  const workspace = await getCompanionWorkspaceData({
    session: user,
    seed: input.seed,
    query: 'climate'
  })

  return { user, ...workspace }
}

export default async function CirclesPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderCirclesPage({ session, seed: 'synchronized-success-and-failure' })

  return (
    <main className="amc-shell">
      <section className="amc-hero">
        <div className="amc-eyebrow">Circles</div>
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> gsd/M003/S01
        <h1 className="amc-title">Circles remain usable while premium actions stay gated</h1>
        <p className="amc-subtitle">
          Grouping, browse access, and search continuity remain visible on the web even when the entitlement snapshot says create or export needs an upgrade.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent">{page.planPanel.badgeText}</span>
          <span className="amc-pill amc-pill--support">{page.syncPanel.badgeText}</span>
          <span className={`amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}`}>{page.planPanel.refreshLabel}</span>
        </div>
      </section>

      <section className="amc-two-up">
        <article className="amc-card">
          <div className="amc-eyebrow">Organization</div>
          <h2 className="amc-section-title">Circle membership at a glance</h2>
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
          <div className="amc-eyebrow">Plan status</div>
          <h2 className="amc-section-title">Workspace controls follow the same entitlement snapshot</h2>
          <div className="amc-stack">
            <p className="amc-copy">{page.planPanel.summary}</p>
            <p className="amc-copy">Source: {page.planPanel.sourceLabel}</p>
            <p className="amc-copy">Usage: {page.planPanel.usageLabel}</p>
            <p className="amc-copy">{page.planPanel.refreshLabel}</p>
            {page.planPanel.attentionCode ? <p className="amc-copy">Attention code: {page.planPanel.attentionCode}</p> : null}
            {page.planPanel.attentionSummary ? <p className="amc-copy">{page.planPanel.attentionSummary}</p> : null}
            <p className="amc-copy">{page.planPanel.featureGateSummary}</p>
          </div>
        </article>
      </section>

      <section className="amc-grid">
        <article className="amc-card">
          <div className="amc-eyebrow">Create</div>
          <h2 className="amc-section-title">Blocked-create messaging stays visible</h2>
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
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Premium actions</div>
          <h2 className="amc-section-title">Export and bulk tools stay honest</h2>
          <ul className="amc-list">
            {page.featureGates.map((feature) => (
              <li key={feature.key} className="amc-list-item">
                <span className="amc-row-title">{feature.label}</span>
                <span className="amc-meta">{feature.statusLabel}</span>
              </li>
            ))}
          </ul>
          <div className="amc-action-row">
            <button className="amc-button amc-button--secondary" disabled={!page.entitlement.featureGates.workspaceExport} type="button">
              Export workspace
            </button>
            <button className="amc-button amc-button--secondary" disabled={!page.entitlement.featureGates.bulkOperations} type="button">
              Bulk organize
            </button>
          </div>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Recall continuity</div>
          <h2 className="amc-section-title">Search stays readable across the workspace</h2>
          <ul className="amc-list">
            {page.searchResults.map((person) => (
              <li key={person.id} className="amc-list-item">
                <span className="amc-row-title">{person.name}</span>
                <span className="amc-meta">{person.organizationName}</span>
                <span className="amc-kicker">{person.matchReasons.join(' • ')}</span>
              </li>
            ))}
          </ul>
        </article>
<<<<<<< HEAD
=======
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
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M003/S01
      </section>
    </main>
  )
}
