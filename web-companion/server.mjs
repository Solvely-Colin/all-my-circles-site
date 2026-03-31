import http from 'node:http'
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { renderPeoplePage } from './app/(app)/people/page.js'
import { renderPersonDetailPage } from './app/(app)/people/[id]/page.js'
import { renderCirclesPage } from './app/(app)/circles/page.js'

const DEFAULT_PORT = Number(process.env.PORT || 3000)
const DEFAULT_SEED = process.env.WEB_COMPANION_SEED || 'synchronized-success-and-failure'
const DEFAULT_SESSION = { userId: 'user-123', email: 'morgan@example.com' }
const currentDir = dirname(fileURLToPath(import.meta.url))
const globalStyles = readFileSync(join(currentDir, 'app', 'globals.css'), 'utf8')

function layout(title, body) {
  return `<!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>${escapeHtml(title)}</title>
      <style>${globalStyles}</style>
    </head>
    <body>${body}</body>
  </html>`
}

function escapeHtml(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;')
}

function truncateCopy(value, maxLength = 180) {
  const normalized = String(value ?? '').trim()
  if (!normalized) {
    return ''
  }
  if (normalized.length <= maxLength) {
    return normalized
  }
  return `${normalized.slice(0, maxLength - 1)}…`
}

function normalizeQueryParam(searchParams, key) {
  const values = searchParams.getAll(key).map((value) => value.trim()).filter(Boolean)
  if (values.length > 1) {
    return values
  }
  return values[0] || undefined
}

function resolveRouteInput(searchParams) {
  return {
    query: searchParams.get('q')?.trim() ?? '',
    circle: normalizeQueryParam(searchParams, 'circle'),
    event: normalizeQueryParam(searchParams, 'event'),
    sort: searchParams.get('sort')?.trim() || undefined,
    page: searchParams.get('page')?.trim() || undefined,
    selected: searchParams.get('selected')?.trim() || undefined
  }
}

function joinRouteList(value) {
  if (Array.isArray(value)) {
    return value.join(',')
  }
  return value ?? ''
}

function buildRouteHref(routePath, page, overrides = {}) {
  const params = new URLSearchParams()
  const query = overrides.query ?? page.querySummary.query
  if (query) {
    params.set('q', query)
  }

  const circleValue = overrides.circle ?? joinRouteList(page.querySummary.appliedFilters.circleIds)
  if (circleValue) {
    params.set('circle', circleValue)
  }

  const eventValue = overrides.event ?? joinRouteList(page.querySummary.appliedFilters.eventIds)
  if (eventValue) {
    params.set('event', eventValue)
  }

  const sortValue = overrides.sort ?? page.querySummary.sort
  if (sortValue) {
    params.set('sort', String(sortValue))
  }

  const pageValue = overrides.page ?? page.pagination.page
  if (pageValue) {
    params.set('page', String(pageValue))
  }

  const selectedValue = overrides.selected ?? page.selectedPersonId
  if (selectedValue) {
    params.set('selected', selectedValue)
  }

  const queryString = params.toString()
  return queryString ? `${routePath}?${queryString}` : routePath
}

function pills(values) {
  return `<div class="amc-pill-row">${values.join('')}</div>`
}

function button({ label, tone = 'primary', disabled = false }) {
  return `<button class="amc-button amc-button--${tone}" type="button"${disabled ? ' disabled' : ''}>${escapeHtml(label)}</button>`
}

function linkButton({ href, label, tone = 'secondary', disabled = false }) {
  return `<a class="amc-button amc-button--${tone}${disabled ? ' amc-button--disabled' : ''}" href="${disabled ? '#' : escapeHtml(href)}">${escapeHtml(label)}</a>`
}

function actionRow(values) {
  return `<div class="amc-action-row">${values.join('')}</div>`
}

function humanizeWorkspaceToken(value) {
  return String(value)
    .replace(/^circle[-_]/i, '')
    .replace(/^event[-_]/i, '')
    .replace(/[-_]+/g, ' ')
    .replace(/\b\w/g, (character) => character.toUpperCase())
}

function resolveCircleLabel(page, token) {
  const lowered = String(token).toLowerCase()
  const match = page.circles.find((circle) => circle.id.toLowerCase() === lowered || circle.name.toLowerCase() === lowered)
  return match?.name ?? humanizeWorkspaceToken(token)
}

function resolveEventLabel(page, token) {
  const lowered = String(token).toLowerCase()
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

function getSelectedPerson(page) {
  if (!page.selectedPersonId) {
    return null
  }
  return page.snapshot.peopleById[page.selectedPersonId] ?? null
}

function renderHero(page, { eyebrow, title, subtitle }) {
  return `
    <section class="amc-hero">
      <div class="amc-eyebrow">${escapeHtml(eyebrow)}</div>
      <h1 class="amc-title">${escapeHtml(title)}</h1>
      <p class="amc-subtitle">${escapeHtml(subtitle)}</p>
      ${pills([
        `<span class="amc-pill amc-pill--accent" data-testid="entitlementBadge">${escapeHtml(page.planPanel.badgeText)}</span>`,
        `<span class="amc-pill amc-pill--support" data-testid="syncStatusBadge">${escapeHtml(page.syncPanel.badgeText)}</span>`,
        `<span class="amc-pill ${page.planPanel.isStale ? 'amc-pill--danger' : 'amc-pill--warm'}" data-testid="entitlementRefreshLabel">${escapeHtml(page.planPanel.refreshLabel)}</span>`
      ])}
    </section>`
}

function renderWorkspaceControlCard(page, routePath, heading) {
  const circleIds = page.querySummary.appliedFilters.circleIds
  const eventIds = page.querySummary.appliedFilters.eventIds

  return `
    <article class="amc-card" data-testid="workspaceQueryPanel">
      <div class="amc-eyebrow">Query</div>
      <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
      <form class="amc-workspace-controls" method="get" action="${escapeHtml(routePath)}">
        <label class="amc-control">
          <span>Search</span>
          <input type="search" name="q" value="${escapeHtml(page.querySummary.query)}" placeholder="Search notes, circles, orgs, or events" />
        </label>
        <label class="amc-control">
          <span>Circle</span>
          <input type="text" name="circle" value="${escapeHtml(circleIds.join(', '))}" placeholder="Builders, Climate" />
        </label>
        <label class="amc-control">
          <span>Event</span>
          <input type="text" name="event" value="${escapeHtml(eventIds.join(', '))}" placeholder="Founder Dinner" />
        </label>
        <label class="amc-control">
          <span>Sort</span>
          <select name="sort">
            <option value="lastEncounterDesc"${page.querySummary.sort === 'lastEncounterDesc' ? ' selected' : ''}>Most recent encounter</option>
            <option value="nameAsc"${page.querySummary.sort === 'nameAsc' ? ' selected' : ''}>Name A–Z</option>
          </select>
        </label>
        ${page.selectedPersonId ? `<input type="hidden" name="selected" value="${escapeHtml(page.selectedPersonId)}" />` : ''}
        <button class="amc-button amc-button--primary" type="submit">Apply workspace filters</button>
      </form>
      <div
        class="amc-query-summary"
        data-testid="workspaceQuerySummary"
        data-query="${escapeHtml(page.querySummary.query)}"
        data-circle-ids="${escapeHtml(circleIds.join(','))}"
        data-event-ids="${escapeHtml(eventIds.join(','))}"
        data-sort="${escapeHtml(page.querySummary.sort)}"
        data-page="${escapeHtml(page.pagination.page)}"
        data-total-count="${escapeHtml(page.querySummary.totalCount)}"
        data-selected-person-id="${escapeHtml(page.selectedPersonId ?? '')}"
      >
        ${pills([
          `<span class="amc-pill amc-pill--accent">${escapeHtml(page.querySummary.totalCount)} contacts matched</span>`,
          `<span class="amc-pill amc-pill--support">Page ${escapeHtml(page.pagination.page)} of ${escapeHtml(Math.max(page.pagination.totalPages, 1))}</span>`,
          `<span class="amc-pill amc-pill--warm">Sort: ${escapeHtml(page.querySummary.sort === 'nameAsc' ? 'Name A–Z' : 'Most recent encounter')}</span>`
        ])}
        <p class="amc-copy">Circle filters: ${escapeHtml(circleIds.length > 0 ? circleIds.map((token) => resolveCircleLabel(page, token)).join(', ') : 'Any')} · Event filters: ${escapeHtml(eventIds.length > 0 ? eventIds.map((token) => resolveEventLabel(page, token)).join(', ') : 'Any')}</p>
      </div>
    </article>`
}

function renderWorkspaceSummaryGrid(page) {
  const visibleOrganizations = new Set(page.workspaceRows.map((person) => person.organizationName).filter(Boolean))
  const visibleCircles = new Set(page.workspaceRows.flatMap((person) => person.circleNames ?? []))

  return `
    <div class="amc-summary-grid" data-testid="workspaceOrganizationSummary">
      <article class="amc-metric-card">
        <span class="amc-eyebrow">Visible now</span>
        <strong class="amc-metric-value">${escapeHtml(page.workspaceRows.length)}</strong>
        <p class="amc-copy">Rows on this page.</p>
      </article>
      <article class="amc-metric-card">
        <span class="amc-eyebrow">Organizations</span>
        <strong class="amc-metric-value">${escapeHtml(visibleOrganizations.size)}</strong>
        <p class="amc-copy">Distinct companies in view.</p>
      </article>
      <article class="amc-metric-card">
        <span class="amc-eyebrow">Circles represented</span>
        <strong class="amc-metric-value">${escapeHtml(visibleCircles.size)}</strong>
        <p class="amc-copy">Groups visible on the filtered page.</p>
      </article>
    </div>`
}

function renderWorkspaceListCard(page, routePath, heading) {
  const selectedPerson = getSelectedPerson(page)

  const rowsMarkup = page.emptyState
    ? `<div class="amc-empty" data-testid="workspaceEmptyState"><p class="amc-copy">${escapeHtml(page.emptyState.summary)}</p></div>`
    : `<ul class="amc-list amc-workspace-list" data-testid="workspaceRows">${page.workspaceRows.map((row) => {
        const detail = page.snapshot.peopleById[row.id]
        const displayName = row.displayName || row.name || detail?.name || row.id
        const organizationName = row.organizationName || detail?.organizationName || 'No organization yet'
        const lastEncounter = row.lastEncounterSummary || [detail?.timeline[0]?.eventName, detail?.timeline[0]?.locationName].filter(Boolean).join(' • ') || 'No encounter history yet'
        const circles = row.circleNames?.length ? row.circleNames : detail?.circleNames ?? []
        const matchReasons = row.matchReasons?.length ? row.matchReasons : []
        const isSelected = row.id === page.selectedPersonId

        return `
          <li class="amc-list-item amc-workspace-row ${isSelected ? 'amc-workspace-row--selected' : ''}" data-testid="workspaceRow-${escapeHtml(row.id)}" data-person-id="${escapeHtml(row.id)}">
            <div class="amc-row-split">
              <div>
                <a class="amc-row-title" href="${escapeHtml(buildRouteHref(routePath, page, { selected: row.id }))}">${escapeHtml(displayName)}</a>
                <div class="amc-meta">${escapeHtml(organizationName)}</div>
              </div>
              <span class="amc-tag ${isSelected ? 'amc-tag--selected' : 'amc-tag--muted'}">${escapeHtml(isSelected ? 'Selected' : 'Inspect timeline')}</span>
            </div>
            <p class="amc-copy">${escapeHtml(detail?.roleTitle || 'Relationship record')}</p>
            <div class="amc-tag-row">
              ${circles.map((circle) => `<span class="amc-tag">${escapeHtml(circle)}</span>`).join('')}
              ${matchReasons.map((reason) => `<span class="amc-tag amc-tag--muted">${escapeHtml(reason)}</span>`).join('')}
            </div>
            <span class="amc-kicker">${escapeHtml(lastEncounter)}</span>
          </li>`
      }).join('')}</ul>`

  return `
    <article class="amc-card" data-testid="workspaceListPanel">
      <div class="amc-row-split">
        <div>
          <div class="amc-eyebrow">All contacts</div>
          <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
        </div>
        <span class="amc-meta">Selected: ${escapeHtml(selectedPerson?.name ?? 'Choose a person')}</span>
      </div>
      ${rowsMarkup}
      <div class="amc-pagination" data-testid="workspacePagination" data-page="${escapeHtml(page.pagination.page)}" data-total-pages="${escapeHtml(page.pagination.totalPages)}">
        <div>
          <div class="amc-eyebrow">Pagination</div>
          <p class="amc-copy">Showing page ${escapeHtml(page.pagination.page)} of ${escapeHtml(Math.max(page.pagination.totalPages, 1))} · ${escapeHtml(page.pagination.totalCount)} total contacts</p>
        </div>
        ${actionRow([
          linkButton({
            href: buildRouteHref(routePath, page, { page: page.pagination.page - 1 }),
            label: 'Previous page',
            tone: 'secondary',
            disabled: !page.pagination.hasPreviousPage
          }),
          linkButton({
            href: buildRouteHref(routePath, page, { page: page.pagination.page + 1 }),
            label: 'Next page',
            tone: 'secondary',
            disabled: !page.pagination.hasNextPage
          })
        ])}
      </div>
    </article>`
}

function renderSelectedPersonCard(page, emptyMessage) {
  const selectedPerson = getSelectedPerson(page)
  if (!selectedPerson) {
    return `
      <article class="amc-card" data-testid="selectedPersonPanel" data-person-id="">
        <div class="amc-eyebrow">Selected person</div>
        <h2 class="amc-section-title">Timeline and continuity context</h2>
        <div class="amc-empty">
          <p class="amc-copy">${escapeHtml(emptyMessage)}</p>
        </div>
      </article>`
  }

  const sourceCaptures = page.selectedPersonContinuity.sourceCaptures ?? []

  return `
    <article class="amc-card" data-testid="selectedPersonPanel" data-person-id="${escapeHtml(selectedPerson.id)}">
      <div class="amc-eyebrow">Selected person</div>
      <h2 class="amc-section-title">Timeline and continuity context</h2>
      <div class="amc-stack amc-stack--compact">
        <div>
          <div class="amc-row-title">${escapeHtml(selectedPerson.name)}</div>
          <div class="amc-meta">${escapeHtml(selectedPerson.organizationName)}</div>
        </div>
        <p class="amc-copy" data-testid="selectedPersonContext">${escapeHtml(truncateCopy(selectedPerson.notes, 220))}</p>
        <div class="amc-tag-row">
          ${selectedPerson.circleNames.map((circle) => `<span class="amc-tag">${escapeHtml(circle)}</span>`).join('')}
          <span class="amc-tag amc-tag--muted">${escapeHtml(selectedPerson.syncRecencyLabel)}</span>
        </div>
      </div>
      <div class="amc-divider"></div>
      <ul class="amc-list amc-timeline" data-testid="selectedPersonTimeline">
        ${page.selectedPersonTimeline.map((entry) => `
          <li class="amc-list-item amc-timeline-item" data-testid="selectedPersonTimelineEntry-${escapeHtml(entry.id)}">
            <span class="amc-row-title">${escapeHtml(entry.eventName)}</span>
            <span class="amc-meta">${escapeHtml(entry.locationName)}</span>
            <span class="amc-kicker">${escapeHtml(entry.occurredAt)}</span>
          </li>`).join('')}
      </ul>
      <div class="amc-divider"></div>
      <div class="amc-stack amc-stack--compact" data-testid="selectedPersonContinuity">
        <div class="amc-eyebrow">Continuity sources</div>
        <ul class="amc-list amc-source-list">
          ${sourceCaptures.map((capture) => `
            <li class="amc-list-item" data-testid="selectedPersonSourceCapture-${escapeHtml(capture.id)}">
              <span class="amc-row-title">${escapeHtml(capture.originalFilename)}</span>
              <span class="amc-meta">${escapeHtml(capture.kind ?? 'source capture')}</span>
            </li>`).join('')}
        </ul>
      </div>
    </article>`
}

function renderPlanCard(page, heading) {
  return `
    <article class="amc-card" data-testid="planPanel">
      <div class="amc-eyebrow">Plan status</div>
      <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
      <div class="amc-stack amc-stack--compact">
        <p class="amc-copy">${escapeHtml(page.planPanel.summary)}</p>
        <p class="amc-copy">Source: ${escapeHtml(page.planPanel.sourceLabel)}</p>
        <p class="amc-copy">Usage: ${escapeHtml(page.planPanel.usageLabel)}</p>
        <p class="amc-copy">${escapeHtml(page.planPanel.refreshLabel)}</p>
        ${page.planPanel.lastSuccessfulRefreshLabel ? `<p class="amc-copy">${escapeHtml(page.planPanel.lastSuccessfulRefreshLabel)}</p>` : ''}
        ${page.planPanel.attentionCode ? `<p class="amc-copy">Attention code: ${escapeHtml(page.planPanel.attentionCode)}</p>` : ''}
        ${page.planPanel.attentionSummary ? `<p class="amc-copy">${escapeHtml(page.planPanel.attentionSummary)}</p>` : ''}
        <p class="amc-copy">${escapeHtml(page.planPanel.featureGateSummary)}</p>
      </div>
    </article>`
}

function renderBlockedCreateCard(page, heading) {
  return `
    <article class="amc-card" data-testid="blockedCreatePanel">
      <div class="amc-eyebrow">Create</div>
      <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
      <p class="amc-copy">${escapeHtml(page.blockedCreate.message)}</p>
      ${page.blockedCreate.reasonCode ? `<p class="amc-copy" data-testid="blockedCreateReasonCode">Reason code: ${escapeHtml(page.blockedCreate.reasonCode)}</p>` : ''}
      ${actionRow([
        button({ label: page.blockedCreate.buttonLabel, disabled: page.blockedCreate.disabled }),
        page.blockedCreate.upgradeLabel ? button({ label: page.blockedCreate.upgradeLabel, tone: 'secondary' }) : ''
      ].filter(Boolean))}
    </article>`
}

function renderCircleSummaryCard(page, heading) {
  return `
    <article class="amc-card" data-testid="workspaceCirclesPanel">
      <div class="amc-row-split">
        <div>
          <div class="amc-eyebrow">Organization</div>
          <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
        </div>
        <span class="amc-meta">${escapeHtml(page.circles.length)} circles available</span>
      </div>
      <ul class="amc-list">
        ${page.circles.map((circle) => `
          <li class="amc-list-item" data-testid="workspaceCircleSummary-${escapeHtml(circle.id)}">
            <span class="amc-row-title">${escapeHtml(circle.emoji)} ${escapeHtml(circle.name)}</span>
            <span class="amc-meta">${escapeHtml(circle.memberCount)} members</span>
            <span class="amc-kicker">${escapeHtml(circle.smartRuleSeedSummary)}</span>
          </li>`).join('')}
      </ul>
    </article>`
}

function renderFeatureGatesCard(page, heading) {
  return `
    <article class="amc-card" data-testid="featureGatesPanel">
      <div class="amc-eyebrow">Premium workflow gates</div>
      <h2 class="amc-section-title">${escapeHtml(heading)}</h2>
      <ul class="amc-list">
        ${page.featureGates.map((feature) => `
          <li class="amc-list-item">
            <span class="amc-row-title">${escapeHtml(feature.label)}</span>
            <span class="amc-meta">${escapeHtml(feature.statusLabel)}</span>
          </li>`).join('')}
      </ul>
    </article>`
}

function renderPeopleBody(page) {
  return `
    <main class="amc-shell" data-testid="workspacePage" data-surface="people">
      ${renderHero(page, {
        eyebrow: 'People workspace',
        title: 'All contacts stay browsable, searchable, and inspectable from one shared workspace.',
        subtitle: 'Search the full relationship memory, keep plan and blocked-create truth visible, and inspect a selected person’s timeline without falling back to recent-only cards.'
      })}
      <section class="amc-workspace-layout">
        <div class="amc-stack">
          ${renderWorkspaceControlCard(page, '/people', 'Filter the all-contacts workspace')}
          ${renderWorkspaceSummaryGrid(page)}
          ${renderWorkspaceListCard(page, '/people', 'Workspace rows, not recent-only fallback')}
        </div>
        <div class="amc-stack">
          ${renderSelectedPersonCard(page, 'Choose a workspace row to inspect encounter history and continuity context without leaving the all-contacts view.')}
          ${renderPlanCard(page, 'S01 entitlement truth stays visible')}
          ${renderBlockedCreateCard(page, 'Blocked-create messaging stays coherent')}
        </div>
      </section>
      <section class="amc-grid">
        ${renderCircleSummaryCard(page, 'Organization summaries remain visible')}
        ${renderFeatureGatesCard(page, 'Locked actions stay explicit')}
      </section>
    </main>`
}

function renderCirclesBody(page) {
  return `
    <main class="amc-shell" data-testid="workspacePage" data-surface="circles">
      ${renderHero(page, {
        eyebrow: 'Circles workspace',
        title: 'Organization, filters, and timeline continuity now ride on the same all-contacts projection.',
        subtitle: 'Browse circle summaries, preserve blocked-create and feature-gate truth, and inspect a selected person’s context without dropping back to recent-only scaffolding.'
      })}
      <section class="amc-workspace-layout">
        <div class="amc-stack">
          ${renderWorkspaceControlCard(page, '/circles', 'Shape the circles workspace from route state')}
          ${renderWorkspaceSummaryGrid(page)}
          ${renderCircleSummaryCard(page, 'Circle summaries remain first-class')}
          ${renderWorkspaceListCard(page, '/circles', 'Filtered members across the workspace')}
        </div>
        <div class="amc-stack">
          ${renderSelectedPersonCard(page, 'Choose a workspace row to inspect encounter history and continuity context directly from the circles workspace.')}
          ${renderPlanCard(page, 'Entitlement truth stays attached to organization views')}
          ${renderBlockedCreateCard(page, 'Blocked-create and premium gates stay explicit')}
        </div>
      </section>
      <section class="amc-grid">
        ${renderFeatureGatesCard(page, 'Export and bulk tools remain honest')}
        <article class="amc-card">
          <div class="amc-eyebrow">Selected route state</div>
          <h2 class="amc-section-title">Filters stay inspectable in the URL-driven workspace</h2>
          <p class="amc-copy">Circle filters: ${escapeHtml(page.querySummary.appliedFilters.circleIds.length > 0 ? page.querySummary.appliedFilters.circleIds.map((token) => resolveCircleLabel(page, token)).join(', ') : 'Any')}</p>
          <p class="amc-copy">Event filters: ${escapeHtml(page.querySummary.appliedFilters.eventIds.length > 0 ? page.querySummary.appliedFilters.eventIds.map((token) => resolveEventLabel(page, token)).join(', ') : 'Any')}</p>
          <p class="amc-copy">Query: ${escapeHtml(page.querySummary.query || 'None')}</p>
        </article>
      </section>
    </main>`
}

function renderPersonDetailBody(page) {
  return `
    <main class="amc-shell">
      <section class="amc-hero">
        <div class="amc-eyebrow">Relationship memory</div>
        <a class="amc-meta" href="/people">← Back to people</a>
        <h1 class="amc-title">${escapeHtml(page.detail.name)}</h1>
        <p class="amc-subtitle">${escapeHtml(page.detail.organizationName)}</p>
        ${pills([`<span class="amc-pill amc-pill--accent">${escapeHtml(page.detail.syncRecencyLabel)}</span>`])}
      </section>
      <section class="amc-detail-grid">
        <article class="amc-card">
          <div class="amc-eyebrow">Identity</div>
          <h2 class="amc-section-title">Circles</h2>
          <ul class="amc-list">
            ${page.detail.circleNames.map((circle) => `<li class="amc-list-item"><span class="amc-row-title">${escapeHtml(circle)}</span></li>`).join('')}
          </ul>
        </article>
        <article class="amc-card">
          <div class="amc-eyebrow">Encounter history</div>
          <h2 class="amc-section-title">Timeline</h2>
          <ul class="amc-list">
            ${page.detail.timeline.map((entry) => `
              <li class="amc-list-item">
                <span class="amc-row-title">${escapeHtml(entry.eventName)}</span>
                <span class="amc-meta">${escapeHtml(entry.locationName)}</span>
                <span class="amc-kicker">${escapeHtml(entry.occurredAt)}</span>
              </li>`).join('')}
          </ul>
        </article>
      </section>
    </main>`
}

export async function renderPeopleDocument({ session = DEFAULT_SESSION, seed = DEFAULT_SEED, routeInput = {} } = {}) {
  const page = await renderPeoplePage({ session, seed, ...routeInput })
  return layout('People — All My Circles', renderPeopleBody(page))
}

export async function renderCirclesDocument({ session = DEFAULT_SESSION, seed = DEFAULT_SEED, routeInput = {} } = {}) {
  const page = await renderCirclesPage({ session, seed, ...routeInput })
  return layout('Circles — All My Circles', renderCirclesBody(page))
}

export async function renderPersonDetailDocument({ session = DEFAULT_SESSION, seed = DEFAULT_SEED, id }) {
  const page = await renderPersonDetailPage({ session, seed, id })
  return layout(`${page.detail.name} — All My Circles`, renderPersonDetailBody(page))
}

export function createCompanionServer({ port = DEFAULT_PORT, seed = DEFAULT_SEED, session = DEFAULT_SESSION } = {}) {
  return http.createServer(async (req, res) => {
    try {
      const url = new URL(req.url || '/', `http://localhost:${port}`)

      if (url.pathname === '/favicon.ico') {
        res.writeHead(204)
        res.end()
        return
      }

      if (url.pathname === '/' || url.pathname === '/people') {
        const document = await renderPeopleDocument({ session, seed, routeInput: resolveRouteInput(url.searchParams) })
        res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
        res.end(document)
        return
      }

      if (url.pathname === '/circles') {
        const document = await renderCirclesDocument({ session, seed, routeInput: resolveRouteInput(url.searchParams) })
        res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
        res.end(document)
        return
      }

      const personMatch = url.pathname.match(/^\/people\/(.+)$/)
      if (personMatch) {
        const document = await renderPersonDetailDocument({ session, seed, id: personMatch[1] })
        res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
        res.end(document)
        return
      }

      res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' })
      res.end('Not found')
    } catch (error) {
      res.writeHead(error?.status || 500, { 'content-type': 'text/plain; charset=utf-8' })
      res.end(error?.code ? `${error.code}: ${error.message}` : String(error))
    }
  })
}

function startDefaultServer() {
  const server = createCompanionServer({ port: DEFAULT_PORT, seed: DEFAULT_SEED, session: DEFAULT_SESSION })
  server.listen(DEFAULT_PORT, () => {
    console.log(`web-companion ready on http://127.0.0.1:${DEFAULT_PORT}`)
  })
}

const isMainModule = process.argv[1] ? pathToFileURL(process.argv[1]).href === import.meta.url : false
if (isMainModule) {
  startDefaultServer()
}
