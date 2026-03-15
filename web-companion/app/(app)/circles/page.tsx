import {
  getCompanionWorkspaceData,
  type CompanionWorkspaceData,
  type WebSession
} from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'

type RouteValue = string | string[] | undefined

type SearchParamsLike = Record<string, RouteValue>

function pickWorkspaceValue(explicitValue: RouteValue, searchParams: SearchParamsLike | undefined, key: string) {
  if (explicitValue !== undefined) {
    return explicitValue
  }
  return searchParams?.[key]
}

function normalizeRouteText(value: RouteValue) {
  if (Array.isArray(value)) {
    return typeof value[0] === 'string' ? value[0].trim() : ''
  }
  if (typeof value === 'string') {
    return value.trim()
  }
  return ''
}

function normalizeRouteSelection(value: RouteValue) {
  const normalized = normalizeRouteText(value)
  return normalized || undefined
}

function normalizeRouteList(value: RouteValue) {
  if (Array.isArray(value)) {
    return value.map((entry) => String(entry).trim()).filter(Boolean)
  }
  if (typeof value === 'string') {
    return value.trim() || undefined
  }
  return undefined
}

export function resolveWorkspaceRouteState(input: {
  searchParams?: SearchParamsLike
  query?: RouteValue
  circle?: RouteValue
  event?: RouteValue
  sort?: RouteValue
  page?: RouteValue
  selected?: RouteValue
} = {}) {
  const searchParams = input.searchParams ?? {}

  return {
    q: normalizeRouteText(pickWorkspaceValue(input.query, searchParams, 'q')),
    circle: normalizeRouteList(pickWorkspaceValue(input.circle, searchParams, 'circle')),
    event: normalizeRouteList(pickWorkspaceValue(input.event, searchParams, 'event')),
    sort: normalizeRouteSelection(pickWorkspaceValue(input.sort, searchParams, 'sort')),
    page: normalizeRouteSelection(pickWorkspaceValue(input.page, searchParams, 'page')),
    selected: normalizeRouteSelection(pickWorkspaceValue(input.selected, searchParams, 'selected'))
  }
}

export async function renderCirclesPage(input: {
  session: SessionLike
  seed: string
  searchParams?: SearchParamsLike
  query?: RouteValue
  circle?: RouteValue
  event?: RouteValue
  sort?: RouteValue
  page?: RouteValue
  selected?: RouteValue
}) {
  const { user } = protectAppRoute(input.session)
  const route = resolveWorkspaceRouteState(input)
  const workspace = await getCompanionWorkspaceData({
    session: user,
    seed: input.seed,
    query: route.q,
    circle: route.circle,
    event: route.event,
    sort: route.sort,
    page: route.page,
    selected: route.selected
  })

  return { user, route, ...workspace }
}

function humanizeWorkspaceToken(value: string) {
  return value
    .replace(/^circle[-_]/i, '')
    .replace(/^event[-_]/i, '')
    .replace(/[-_]+/g, ' ')
    .replace(/\b\w/g, (character) => character.toUpperCase())
}

function resolveCircleLabel(page: CompanionWorkspaceData, token: string) {
  const lowered = token.toLowerCase()
  const match = page.circles.find((circle) => circle.id.toLowerCase() === lowered || circle.name.toLowerCase() === lowered)
  return match?.name ?? humanizeWorkspaceToken(token)
}

function resolveEventLabel(page: CompanionWorkspaceData, token: string) {
  const lowered = token.toLowerCase()
  for (const person of Object.values(page.snapshot.peopleById)) {
    for (const entry of person.timeline) {
      if (
        entry.id.toLowerCase() === lowered ||
        entry.eventName.toLowerCase() === lowered ||
        (entry.linkedEventName?.toLowerCase() ?? '') === lowered
      ) {
        return entry.eventName
      }
    }
  }
  return humanizeWorkspaceToken(token)
}

function buildRouteHref(page: CompanionWorkspaceData, selected: string | null, overrides: Partial<Record<'q' | 'sort' | 'page', string | number | undefined>> = {}) {
  const params = new URLSearchParams()
  const query = overrides.q ?? page.querySummary.query
  if (query) {
    params.set('q', String(query))
  }
  if (page.querySummary.appliedFilters.circleIds.length > 0) {
    params.set('circle', page.querySummary.appliedFilters.circleIds.join(','))
  }
  if (page.querySummary.appliedFilters.eventIds.length > 0) {
    params.set('event', page.querySummary.appliedFilters.eventIds.join(','))
  }
  params.set('sort', String(overrides.sort ?? page.querySummary.sort))
  params.set('page', String(overrides.page ?? page.pagination.page))
  if (selected) {
    params.set('selected', selected)
  }
  const queryString = params.toString()
  return queryString ? `/circles?${queryString}` : '/circles'
}

async function resolveSearchParams(searchParams?: SearchParamsLike | Promise<SearchParamsLike>) {
  if (searchParams && typeof (searchParams as Promise<SearchParamsLike>).then === 'function') {
    return await searchParams
  }
  return searchParams ?? {}
}

export default async function CirclesPage({ searchParams }: { searchParams?: SearchParamsLike | Promise<SearchParamsLike> }) {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const resolvedSearchParams = await resolveSearchParams(searchParams)
  const page = await renderCirclesPage({ session, seed: 'synchronized-success-and-failure', searchParams: resolvedSearchParams })
  const selectedPerson = page.selectedPersonId ? page.snapshot.peopleById[page.selectedPersonId] : null
  const visibleOrganizations = new Set(page.workspaceRows.map((person) => person.organizationName).filter(Boolean))
  const visibleCircleNames = new Set(page.workspaceRows.flatMap((person) => person.circleNames ?? []))

  return (
    <main className="amc-shell" data-testid="workspacePage" data-surface="circles">
      <section className="amc-hero">
        <div className="amc-eyebrow">Circles workspace</div>
        <h1 className="amc-title">Organization, filters, and timeline continuity now ride on the same all-contacts projection.</h1>
        <p className="amc-subtitle">
          Browse circle summaries, preserve blocked-create and feature-gate truth, and inspect a selected person’s context without dropping back to recent-only scaffolding.
        </p>
        <div className="amc-pill-row">
          <span className="amc-pill amc-pill--accent" data-testid="entitlementBadge">{page.planPanel.badgeText}</span>
          <span className="amc-pill amc-pill--support" data-testid="syncStatusBadge">{page.syncPanel.badgeText}</span>
          <span className={`amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}`} data-testid="entitlementRefreshLabel">
            {page.planPanel.refreshLabel}
          </span>
        </div>
      </section>

      <section className="amc-workspace-layout">
        <div className="amc-stack">
          <article className="amc-card" data-testid="workspaceQueryPanel">
            <div className="amc-eyebrow">Filters</div>
            <h2 className="amc-section-title">Shape the circles workspace from route state</h2>
            <form action="/circles" className="amc-workspace-controls" method="get">
              <label className="amc-control">
                <span>Search</span>
                <input defaultValue={page.querySummary.query} name="q" placeholder="Search orgs, notes, or event context" type="search" />
              </label>
              <label className="amc-control">
                <span>Circle</span>
                <input defaultValue={page.querySummary.appliedFilters.circleIds.join(', ')} name="circle" placeholder="Builders, Climate" type="text" />
              </label>
              <label className="amc-control">
                <span>Event</span>
                <input defaultValue={page.querySummary.appliedFilters.eventIds.join(', ')} name="event" placeholder="Climate Breakfast" type="text" />
              </label>
              <label className="amc-control">
                <span>Sort</span>
                <select defaultValue={page.querySummary.sort} name="sort">
                  <option value="lastEncounterDesc">Most recent encounter</option>
                  <option value="nameAsc">Name A–Z</option>
                </select>
              </label>
              {page.selectedPersonId ? <input name="selected" type="hidden" value={page.selectedPersonId} /> : null}
              <button className="amc-button amc-button--primary" type="submit">Apply route state</button>
            </form>
            <div
              className="amc-query-summary"
              data-circle-ids={page.querySummary.appliedFilters.circleIds.join(',')}
              data-event-ids={page.querySummary.appliedFilters.eventIds.join(',')}
              data-page={page.pagination.page}
              data-query={page.querySummary.query}
              data-selected-person-id={page.selectedPersonId ?? ''}
              data-sort={page.querySummary.sort}
              data-testid="workspaceQuerySummary"
              data-total-count={page.querySummary.totalCount}
            >
              <div className="amc-pill-row">
                <span className="amc-pill amc-pill--accent">{page.querySummary.totalCount} contacts matched</span>
                <span className="amc-pill amc-pill--support">Page {page.pagination.page} of {Math.max(page.pagination.totalPages, 1)}</span>
                <span className="amc-pill amc-pill--warm">Sort: {page.querySummary.sort === 'nameAsc' ? 'Name A–Z' : 'Most recent encounter'}</span>
              </div>
              <p className="amc-copy">
                Circle filters: {page.querySummary.appliedFilters.circleIds.length > 0 ? page.querySummary.appliedFilters.circleIds.map((token) => resolveCircleLabel(page, token)).join(', ') : 'Any'} · Event filters: {page.querySummary.appliedFilters.eventIds.length > 0 ? page.querySummary.appliedFilters.eventIds.map((token) => resolveEventLabel(page, token)).join(', ') : 'Any'}
              </p>
            </div>
          </article>

          <div className="amc-summary-grid" data-testid="workspaceOrganizationSummary">
            <article className="amc-metric-card">
              <span className="amc-eyebrow">Visible contacts</span>
              <strong className="amc-metric-value">{page.workspaceRows.length}</strong>
              <p className="amc-copy">Rows on this filtered page.</p>
            </article>
            <article className="amc-metric-card">
              <span className="amc-eyebrow">Organizations</span>
              <strong className="amc-metric-value">{visibleOrganizations.size}</strong>
              <p className="amc-copy">Companies represented in view.</p>
            </article>
            <article className="amc-metric-card">
              <span className="amc-eyebrow">Active circles</span>
              <strong className="amc-metric-value">{visibleCircleNames.size}</strong>
              <p className="amc-copy">Groups represented by the filtered rows.</p>
            </article>
          </div>

          <article className="amc-card" data-testid="workspaceCirclesPanel">
            <div className="amc-row-split">
              <div>
                <div className="amc-eyebrow">Organization</div>
                <h2 className="amc-section-title">Circle summaries remain first-class</h2>
              </div>
              <span className="amc-meta">{page.circles.length} circles available</span>
            </div>
            <ul className="amc-list">
              {page.circles.map((circle) => (
                <li key={circle.id} className="amc-list-item" data-testid={`workspaceCircleSummary-${circle.id}`}>
                  <span className="amc-row-title">{circle.emoji} {circle.name}</span>
                  <span className="amc-meta">{circle.memberCount} members</span>
                  <span className="amc-kicker">{circle.smartRuleSeedSummary}</span>
                </li>
              ))}
            </ul>
          </article>

          <article className="amc-card" data-testid="workspaceListPanel">
            <div className="amc-row-split">
              <div>
                <div className="amc-eyebrow">All contacts</div>
                <h2 className="amc-section-title">Filtered members across the workspace</h2>
              </div>
              <span className="amc-meta">Selected: {selectedPerson?.name ?? 'Choose a person'}</span>
            </div>

            {page.emptyState ? (
              <div className="amc-empty" data-testid="workspaceEmptyState">
                <p className="amc-copy">{page.emptyState.summary}</p>
              </div>
            ) : (
              <ul className="amc-list amc-workspace-list" data-testid="workspaceRows">
                {page.workspaceRows.map((row) => {
                  const detail = page.snapshot.peopleById[row.id]
                  const displayName = row.displayName || row.name || detail?.name || row.id
                  const lastEncounter = row.lastEncounterSummary || [detail?.timeline[0]?.eventName, detail?.timeline[0]?.locationName].filter(Boolean).join(' • ') || 'No encounter history yet'
                  const circles = row.circleNames?.length ? row.circleNames : detail?.circleNames ?? []
                  const matchReasons = row.matchReasons?.length ? row.matchReasons : []
                  const isSelected = row.id === page.selectedPersonId

                  return (
                    <li
                      key={row.id}
                      className={`amc-list-item amc-workspace-row ${isSelected ? 'amc-workspace-row--selected' : ''}`}
                      data-person-id={row.id}
                      data-testid={`workspaceRow-${row.id}`}
                    >
                      <div className="amc-row-split">
                        <div>
                          <a className="amc-row-title" href={buildRouteHref(page, row.id)}>{displayName}</a>
                          <div className="amc-meta">{row.organizationName || detail?.organizationName || 'No organization yet'}</div>
                        </div>
                        <span className={`amc-tag ${isSelected ? 'amc-tag--selected' : 'amc-tag--muted'}`}>{isSelected ? 'Selected' : 'Inspect timeline'}</span>
                      </div>
                      <div className="amc-tag-row">
                        {circles.map((circle) => <span key={`${row.id}-${circle}`} className="amc-tag">{circle}</span>)}
                        {matchReasons.map((reason) => <span key={`${row.id}-${reason}`} className="amc-tag amc-tag--muted">{reason}</span>)}
                      </div>
                      <span className="amc-kicker">{lastEncounter}</span>
                    </li>
                  )
                })}
              </ul>
            )}

            <div className="amc-pagination" data-page={page.pagination.page} data-testid="workspacePagination" data-total-pages={page.pagination.totalPages}>
              <div>
                <div className="amc-eyebrow">Pagination</div>
                <p className="amc-copy">Showing page {page.pagination.page} of {Math.max(page.pagination.totalPages, 1)} · {page.pagination.totalCount} total contacts</p>
              </div>
              <div className="amc-action-row">
                <a className={`amc-button amc-button--secondary ${!page.pagination.hasPreviousPage ? 'amc-button--disabled' : ''}`} href={page.pagination.hasPreviousPage ? buildRouteHref(page, page.selectedPersonId, { page: page.pagination.page - 1 }) : '#'}>
                  Previous page
                </a>
                <a className={`amc-button amc-button--secondary ${!page.pagination.hasNextPage ? 'amc-button--disabled' : ''}`} href={page.pagination.hasNextPage ? buildRouteHref(page, page.selectedPersonId, { page: page.pagination.page + 1 }) : '#'}>
                  Next page
                </a>
              </div>
            </div>
          </article>
        </div>

        <div className="amc-stack">
          <article className="amc-card" data-person-id={page.selectedPersonId ?? ''} data-testid="selectedPersonPanel">
            <div className="amc-eyebrow">Selected person</div>
            <h2 className="amc-section-title">Timeline and continuity context</h2>
            {selectedPerson ? (
              <>
                <div className="amc-stack amc-stack--compact">
                  <div>
                    <div className="amc-row-title">{selectedPerson.name}</div>
                    <div className="amc-meta">{selectedPerson.organizationName}</div>
                  </div>
                  <p className="amc-copy" data-testid="selectedPersonContext">{selectedPerson.notes}</p>
                  <div className="amc-tag-row">
                    {selectedPerson.circleNames.map((circle) => <span key={`selected-${circle}`} className="amc-tag">{circle}</span>)}
                    <span className="amc-tag amc-tag--muted">{selectedPerson.syncRecencyLabel}</span>
                  </div>
                </div>
                <div className="amc-divider" />
                <ul className="amc-list amc-timeline" data-testid="selectedPersonTimeline">
                  {page.selectedPersonTimeline.map((entry) => (
                    <li key={entry.id} className="amc-list-item amc-timeline-item" data-testid={`selectedPersonTimelineEntry-${entry.id}`}>
                      <span className="amc-row-title">{entry.eventName}</span>
                      <span className="amc-meta">{entry.locationName}</span>
                      <span className="amc-kicker">{entry.occurredAt}</span>
                    </li>
                  ))}
                </ul>
                <div className="amc-divider" />
                <div className="amc-stack amc-stack--compact" data-testid="selectedPersonContinuity">
                  <div className="amc-eyebrow">Continuity sources</div>
                  <ul className="amc-list amc-source-list">
                    {page.selectedPersonContinuity.sourceCaptures.map((capture) => (
                      <li key={capture.id} className="amc-list-item" data-testid={`selectedPersonSourceCapture-${capture.id}`}>
                        <span className="amc-row-title">{capture.originalFilename}</span>
                        <span className="amc-meta">{capture.kind ?? 'source capture'}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              </>
            ) : (
              <div className="amc-empty">
                <p className="amc-copy">Choose a workspace row to inspect encounter history and continuity context directly from the circles workspace.</p>
              </div>
            )}
          </article>

          <article className="amc-card" data-testid="planPanel">
            <div className="amc-eyebrow">Plan status</div>
            <h2 className="amc-section-title">Entitlement truth stays attached to organization views</h2>
            <div className="amc-stack amc-stack--compact">
              <p className="amc-copy">{page.planPanel.summary}</p>
              <p className="amc-copy">Source: {page.planPanel.sourceLabel}</p>
              <p className="amc-copy">Usage: {page.planPanel.usageLabel}</p>
              <p className="amc-copy">{page.planPanel.refreshLabel}</p>
              {page.planPanel.lastSuccessfulRefreshLabel ? <p className="amc-copy">{page.planPanel.lastSuccessfulRefreshLabel}</p> : null}
              {page.planPanel.attentionCode ? <p className="amc-copy">Attention code: {page.planPanel.attentionCode}</p> : null}
              {page.planPanel.attentionSummary ? <p className="amc-copy">{page.planPanel.attentionSummary}</p> : null}
              <p className="amc-copy">{page.planPanel.featureGateSummary}</p>
            </div>
          </article>

          <article className="amc-card" data-testid="blockedCreatePanel">
            <div className="amc-eyebrow">Create</div>
            <h2 className="amc-section-title">Blocked-create and premium gates stay explicit</h2>
            <p className="amc-copy">{page.blockedCreate.message}</p>
            {page.blockedCreate.reasonCode ? <p className="amc-copy">Reason code: {page.blockedCreate.reasonCode}</p> : null}
            <div className="amc-action-row">
              <button className="amc-button amc-button--primary" disabled={page.blockedCreate.disabled} type="button">
                {page.blockedCreate.buttonLabel}
              </button>
              {page.blockedCreate.upgradeLabel ? <button className="amc-button amc-button--secondary" type="button">{page.blockedCreate.upgradeLabel}</button> : null}
            </div>
          </article>
        </div>
      </section>

      <section className="amc-grid">
        <article className="amc-card" data-testid="featureGatesPanel">
          <div className="amc-eyebrow">Premium actions</div>
          <h2 className="amc-section-title">Export and bulk tools remain honest</h2>
          <ul className="amc-list">
            {page.featureGates.map((feature) => (
              <li key={feature.key} className="amc-list-item">
                <span className="amc-row-title">{feature.label}</span>
                <span className="amc-meta">{feature.statusLabel}</span>
              </li>
            ))}
          </ul>
        </article>

        <article className="amc-card">
          <div className="amc-eyebrow">Selected route state</div>
          <h2 className="amc-section-title">Filters stay inspectable in the URL-driven workspace</h2>
          <p className="amc-copy">
            Circle filters: {page.querySummary.appliedFilters.circleIds.length > 0 ? page.querySummary.appliedFilters.circleIds.map((token) => resolveCircleLabel(page, token)).join(', ') : 'Any'}
          </p>
          <p className="amc-copy">
            Event filters: {page.querySummary.appliedFilters.eventIds.length > 0 ? page.querySummary.appliedFilters.eventIds.map((token) => resolveEventLabel(page, token)).join(', ') : 'Any'}
          </p>
          <p className="amc-copy">Query: {page.querySummary.query || 'None'}</p>
        </article>
      </section>
    </main>
  )
}
