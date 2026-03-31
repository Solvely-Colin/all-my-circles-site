import { getLiveCompanionSnapshot, searchLivePeople } from './live-people.js'
import {
  buildWorkspaceActionDescriptors,
  buildWorkspaceExportState,
  buildWorkspaceSelectionState
} from './workspace-actions.js'

function makeFixtureEntitlement(overrides = {}) {
  const contactUsage = {
    used: 2,
    limit: 20,
    remaining: 18,
    ...(overrides.contactUsage ?? {})
  }
  const featureGates = {
    followUpReminders: false,
    workspaceExport: false,
    bulkOperations: false,
    ...(overrides.featureGates ?? {})
  }
  const refresh = {
    fetchedAt: '2026-03-11T22:00:00Z',
    lastSuccessfulAt: '2026-03-11T21:58:00Z',
    staleAfterSeconds: 900,
    isStale: false,
    ...(overrides.refresh ?? {})
  }
  const attention = {
    state: 'ok',
    code: null,
    summary: null,
    ...(overrides.attention ?? {})
  }

  return {
    tier: 'free',
    source: 'backendAuthenticated',
    contactUsage,
    featureGates,
    refresh,
    attention,
    ...overrides,
    contactUsage,
    featureGates,
    refresh,
    attention
  }
}

export const seeds = {
  'synchronized-success-and-failure': {
    session: { userId: 'user-123', email: 'morgan@example.com' },
    syncPanel: {
      badgeText: 'Needs attention',
      accountLabel: 'morgan@example.com',
      pendingCount: 1,
      pendingCountLabel: '1 pending',
      lastSyncedLabel: 'Last synced Jan 15, 2024 at 3:06 PM',
      lastFailurePhase: 'Record upload',
      lastFailureCode: 'sync.record.conflict',
      lastFailureSummary: 'Jordan Lee still appears locally and on the web companion while the conflicting record waits for retry.'
    },
    entitlement: makeFixtureEntitlement(),
    circles: [
      { id: 'circle-builders', name: 'Builders', emoji: '⚒️', notes: 'People building founder communities', memberCount: 2, smartRuleSeedSummary: 'community, founders' },
      { id: 'circle-climate', name: 'Climate', emoji: '🌱', notes: 'Climate operators and investors', memberCount: 1, smartRuleSeedSummary: 'climate' }
    ],
    recentPeople: [
      { id: 'person-morgan', name: 'Morgan Diaz', organizationName: 'River Labs', lastEncounterSummary: 'Founder Dinner • Pier 48', circleNames: ['Builders'] },
      { id: 'person-jordan', name: 'Jordan Lee', organizationName: 'Studio North', lastEncounterSummary: 'Climate Breakfast • Mission Cafe', circleNames: ['Builders', 'Climate'] }
    ],
    searchResults: [
      { id: 'person-jordan', name: 'Jordan Lee', organizationName: 'Studio North', matchReasons: ['Circle', 'Event', 'Notes'] }
    ],
    peopleById: {
      'person-morgan': {
        id: 'person-morgan',
        name: 'Morgan Diaz',
        organizationName: 'River Labs',
        roleTitle: 'Community systems builder',
        notes: 'Community systems builder',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Jan 15, 2024 at 3:06 PM',
        timeline: [
          { id: 'encounter-morgan-founder-dinner', eventName: 'Founder Dinner', locationName: 'Pier 48', notes: 'Founder dinner introduction', occurredAt: 'Jan 10, 2024', linkedEventName: 'Founder Dinner', sourceLabel: 'recall-morgan' },
          { id: 'encounter-morgan-coffee', eventName: 'Coffee Follow-up', locationName: 'Mission Cafe', notes: 'Partnership conversation', occurredAt: 'Jan 3, 2024', sourceLabel: 'recall-morgan' }
        ],
        sourceCaptures: [{ id: 'capture-morgan', kind: 'manualQuickAdd', originalFilename: 'recall-morgan' }]
      },
      'person-jordan': {
        id: 'person-jordan',
        name: 'Jordan Lee',
        organizationName: 'Studio North',
        roleTitle: 'Climate and community operator',
        notes: 'Climate and community operator',
        circleNames: ['Builders', 'Climate'],
        syncRecencyLabel: 'Last synced Jan 15, 2024 at 3:06 PM',
        timeline: [
          { id: 'encounter-jordan-founder-dinner', eventName: 'Founder Dinner', locationName: 'Pier 48', notes: 'Climate salon follow-up', occurredAt: 'Jan 5, 2024', linkedEventName: 'Founder Dinner', sourceLabel: 'recall-jordan' },
          { id: 'encounter-jordan-breakfast', eventName: 'Climate Breakfast', locationName: 'Mission Cafe', notes: 'Community climate planning', occurredAt: 'Jan 11, 2024', sourceLabel: 'recall-jordan' }
        ],
        sourceCaptures: [{ id: 'capture-jordan', kind: 'manualQuickAdd', originalFilename: 'recall-jordan', remoteAssetID: 'asset-jordan-001' }]
      }
    }
  }
}

function requireSeed(seed) {
  const snapshot = seeds[seed]
  if (!snapshot) throw new Error(`Unknown companion seed '${seed}'`)
  return snapshot
}

export function shouldUseLiveRuntime(seed) {
  return seed === 'live-continuity' || process.env.AMC_WEB_CONTINUITY_RUNTIME === 'live'
}

function formatWorkspaceDate(value) {
  return new Intl.DateTimeFormat('en-US', {
    dateStyle: 'medium',
    timeStyle: 'short'
  }).format(new Date(value))
}

function formatSourceLabel(source) {
  switch (source) {
    case 'backendAuthenticated':
      return 'Backend authenticated'
  }
}

function formatUsageLabel(contactUsage) {
  if (contactUsage.limit != null) {
    return `${contactUsage.used} of ${contactUsage.limit} contacts used`
  }
  return `${contactUsage.used} contacts used`
}

function formatBadgeText(snapshot) {
  if (snapshot.tier === 'paid') {
    return 'Paid • Unlimited contacts'
  }
  if (snapshot.contactUsage.limit != null) {
    return `Free • ${snapshot.contactUsage.used} / ${snapshot.contactUsage.limit} contacts`
  }
  return `Free • ${snapshot.contactUsage.used} contacts`
}

function getEntitlementFeatureStatuses(snapshot) {
  return [
    {
      key: 'followUpReminders',
      label: 'Follow-up reminders',
      enabled: snapshot.featureGates.followUpReminders,
      statusLabel: snapshot.featureGates.followUpReminders ? 'Unlocked' : 'Upgrade to unlock'
    },
    {
      key: 'workspaceExport',
      label: 'Workspace export',
      enabled: snapshot.featureGates.workspaceExport,
      statusLabel: snapshot.featureGates.workspaceExport ? 'Unlocked' : 'Upgrade to unlock'
    },
    {
      key: 'bulkOperations',
      label: 'Bulk operations',
      enabled: snapshot.featureGates.bulkOperations,
      statusLabel: snapshot.featureGates.bulkOperations ? 'Unlocked' : 'Upgrade to unlock'
    }
  ]
}

function buildEntitlementPlanPanel(snapshot, featureGates) {
  const lockedFeatures = featureGates.filter((gate) => gate.enabled === false).map((gate) => gate.label)
  const summary = snapshot.contactUsage.limit != null && snapshot.contactUsage.used >= snapshot.contactUsage.limit
    ? 'People, circles, and recall stay visible even while finalized contact creation is blocked at the free-tier limit.'
    : snapshot.attention.state === 'needsAttention'
      ? 'Backend-authenticated entitlement diagnostics need attention, but the current workspace stays readable.'
      : snapshot.tier === 'paid'
        ? 'Paid expansion is active across the workspace with backend-authenticated plan truth.'
        : 'The free tier stays explicit so usage and premium workspace locks remain visible before create is blocked.'

  const featureGateSummary = lockedFeatures.length > 0
    ? `Upgrade to unlock ${lockedFeatures.join(', ')}.`
    : 'Premium workflow actions are unlocked across this workspace.'

  return {
    badgeText: formatBadgeText(snapshot),
    summary,
    sourceLabel: formatSourceLabel(snapshot.source),
    usageLabel: formatUsageLabel(snapshot.contactUsage),
    refreshLabel: `Last refreshed ${formatWorkspaceDate(snapshot.refresh.fetchedAt)}`,
    lastSuccessfulRefreshLabel: snapshot.refresh.lastSuccessfulAt
      ? `Last successful refresh ${formatWorkspaceDate(snapshot.refresh.lastSuccessfulAt)}`
      : null,
    attentionCode: snapshot.attention.code,
    attentionSummary: snapshot.attention.summary,
    isStale: snapshot.refresh.isStale,
    featureGateSummary
  }
}

function buildBlockedCreateState(snapshot) {
  const isBlocked = snapshot.tier === 'free' && snapshot.contactUsage.limit != null && snapshot.contactUsage.used >= snapshot.contactUsage.limit
  const limit = snapshot.contactUsage.limit

  return {
    buttonLabel: 'Add contact',
    disabled: isBlocked,
    reasonCode: isBlocked ? 'entitlement.contact_limit.exceeded' : null,
    message: isBlocked
      ? limit != null
        ? `Free plan includes up to ${limit} finalized contacts. You already have ${snapshot.contactUsage.used}. Upgrade to keep adding people while your existing network stays available.`
        : 'Your current entitlement does not allow creating more finalized contacts. Upgrade to keep adding people while your existing network stays available.'
      : 'Create stays available while existing people, circles, and recall remain readable from the same entitlement snapshot.',
    upgradeLabel: isBlocked ? 'Upgrade to add more contacts.' : null
  }
}

function normalizeWorkspaceList(value) {
  if (Array.isArray(value)) {
    return value.map((entry) => entry.trim()).filter(Boolean)
  }
  if (typeof value === 'string') {
    return value.split(',').map((entry) => entry.trim()).filter(Boolean)
  }
  return []
}

function normalizeWorkspaceSort(value) {
  return value === 'nameAsc' ? 'nameAsc' : 'lastEncounterDesc'
}

function normalizeWorkspaceNumber(value, fallback) {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return Math.max(Math.trunc(value), 1)
  }
  if (typeof value === 'string' && value.trim()) {
    const parsed = Number.parseInt(value, 10)
    if (Number.isFinite(parsed)) {
      return Math.max(parsed, 1)
    }
  }
  return fallback
}

function buildLastEncounterSummary(detail) {
  const latestEncounter = detail.timeline[0]
  return [latestEncounter?.eventName, latestEncounter?.locationName]
    .map((value) => value?.trim() ?? '')
    .filter(Boolean)
    .join(' • ')
}

function containsPositiveWorkspaceMatch(value, normalizedQuery) {
  const normalizedValue = value.toLowerCase()
  if (!normalizedValue.includes(normalizedQuery)) {
    return false
  }

  return [
    `no ${normalizedQuery}`,
    `not ${normalizedQuery}`,
    `without ${normalizedQuery}`
  ].every((negatedPhrase) => normalizedValue.includes(negatedPhrase) === false)
}

function deriveWorkspaceMatchReasons(detail, normalizedQuery) {
  if (!detail || !normalizedQuery) {
    return []
  }

  const reasons = new Set()
  const profileFields = [detail.name, detail.organizationName, detail.roleTitle, ...detail.circleNames]
  if (profileFields.some((value) => value.toLowerCase().includes(normalizedQuery)) || containsPositiveWorkspaceMatch(detail.notes, normalizedQuery)) {
    reasons.add('Profile')
  }
  if (detail.timeline.some((entry) => {
    return [entry.eventName, entry.linkedEventName ?? '', entry.locationName].some((value) => value.toLowerCase().includes(normalizedQuery)) ||
      containsPositiveWorkspaceMatch(entry.notes, normalizedQuery)
  })) {
    reasons.add('Event')
  }
  if (detail.circleNames.some((circle) => circle.toLowerCase().includes(normalizedQuery))) {
    reasons.add('Circle')
  }

  return [...reasons]
}

function buildWorkspaceRow(detail, normalizedQuery) {
  const matchReasons = deriveWorkspaceMatchReasons(detail, normalizedQuery)
  const matchedTerms = normalizedQuery ? normalizedQuery.split(/\s+/).filter(Boolean) : []

  return {
    id: detail.id,
    name: detail.name,
    displayName: detail.name,
    organizationName: detail.organizationName,
    circleNames: detail.circleNames,
    lastEncounterSummary: buildLastEncounterSummary(detail),
    matchReasons,
    matchedTerms,
    sortValue: detail.timeline[0]?.occurredAt ?? null
  }
}

function matchesWorkspaceFilters(detail, appliedFilters) {
  const matchesCircles = appliedFilters.circleIds.every((circleId) => detail.circleNames.some((circleName) => {
    return circleName.toLowerCase() === circleId.toLowerCase() || circleName.toLowerCase().includes(circleId.toLowerCase())
  }))
  const matchesEvents = appliedFilters.eventIds.every((eventId) => detail.timeline.some((entry) => {
    return [entry.id, entry.eventName, entry.linkedEventName ?? '']
      .some((value) => value.toLowerCase() === eventId.toLowerCase() || value.toLowerCase().includes(eventId.toLowerCase()))
  }))

  return matchesCircles && matchesEvents
}

function parseWorkspaceSortValue(value) {
  if (!value) {
    return Number.NEGATIVE_INFINITY
  }
  const parsed = Date.parse(value)
  return Number.isFinite(parsed) ? parsed : Number.NEGATIVE_INFINITY
}

function sortWorkspaceRows(rows, sort) {
  if (sort === 'nameAsc') {
    return [...rows].sort((left, right) => {
      const nameCompare = left.displayName.localeCompare(right.displayName, undefined, { sensitivity: 'base' })
      if (nameCompare !== 0) {
        return nameCompare
      }
      return left.id.localeCompare(right.id)
    })
  }

  return [...rows].sort((left, right) => {
    const sortDelta = parseWorkspaceSortValue(right.sortValue) - parseWorkspaceSortValue(left.sortValue)
    if (sortDelta !== 0) {
      return sortDelta
    }
    const nameCompare = left.displayName.localeCompare(right.displayName, undefined, { sensitivity: 'base' })
    if (nameCompare !== 0) {
      return nameCompare
    }
    return left.id.localeCompare(right.id)
  })
}

function buildWorkspacePagination(querySummary) {
  const totalPages = querySummary.totalCount === 0
    ? 0
    : Math.ceil(querySummary.totalCount / Math.max(querySummary.pageSize, 1))

  return {
    page: querySummary.page,
    pageSize: querySummary.pageSize,
    totalCount: querySummary.totalCount,
    totalPages,
    hasPreviousPage: querySummary.page > 1,
    hasNextPage: totalPages > 0 && querySummary.page < totalPages
  }
}

function normalizeWorkspaceSourceCaptures(sourceCaptures = []) {
  return sourceCaptures.map((capture) => ({
    id: capture.id,
    originalFilename: capture.originalFilename,
    kind: capture.kind,
    remoteAssetID: capture.remoteAssetID
  }))
}

function buildSeedWorkspaceProjection(input) {
  const query = input.query?.trim() ?? ''
  const normalizedQuery = query.toLowerCase()
  const appliedFilters = {
    circleIds: normalizeWorkspaceList(input.circle),
    eventIds: normalizeWorkspaceList(input.event)
  }
  const sort = normalizeWorkspaceSort(input.sort)
  const page = normalizeWorkspaceNumber(input.page, 1)
  const pageSize = normalizeWorkspaceNumber(input.pageSize, 20)

  const allRows = Object.values(input.snapshot.peopleById)
    .map((detail) => buildWorkspaceRow(detail, normalizedQuery))
    .filter((row) => {
      const detail = input.snapshot.peopleById[row.id]
      if (!matchesWorkspaceFilters(detail, appliedFilters)) {
        return false
      }
      if (!normalizedQuery) {
        return true
      }
      return row.matchReasons.length > 0
    })

  const sortedRows = sortWorkspaceRows(allRows, sort)
  const totalCount = sortedRows.length
  const querySummary = {
    query,
    appliedFilters,
    sort,
    page,
    pageSize,
    totalCount,
    selectedPersonId: input.selected && input.snapshot.peopleById[input.selected] && sortedRows.some((row) => row.id === input.selected)
      ? input.selected
      : null
  }
  const pagination = buildWorkspacePagination(querySummary)
  const start = Math.max((page - 1) * pageSize, 0)
  const rows = sortedRows.slice(start, start + pageSize)
  const selectedPerson = querySummary.selectedPersonId ? input.snapshot.peopleById[querySummary.selectedPersonId] : undefined
  const selection = buildWorkspaceSelectionState({
    selection: input.selection,
    availableIds: rows.map((row) => row.id)
  })

  return {
    rows,
    querySummary,
    pagination,
    emptyState: totalCount === 0
      ? {
          reasonCode: 'workspace.query.no_matches',
          summary: 'No contacts matched the current all-contacts workspace filters.',
          appliedFilters
        }
      : null,
    selectedPersonId: querySummary.selectedPersonId,
    selectedPersonTimeline: selectedPerson?.timeline ?? [],
    selectedPersonContinuity: {
      sourceCaptures: normalizeWorkspaceSourceCaptures(selectedPerson?.sourceCaptures)
    },
    selection,
    actionResult: null,
    export: null
  }
}

function resolveWorkspaceProjection(input) {
  const baseProjection = input.snapshot.workspace ?? buildSeedWorkspaceProjection(input)
  const selection = buildWorkspaceSelectionState({
    selection: input.selection,
    fallbackSelection: baseProjection.selection ?? null,
    availableIds: baseProjection.rows.map((row) => row.id)
  })

  return {
    ...baseProjection,
    selection,
    actionResult: baseProjection.actionResult ?? null,
    export: baseProjection.export ?? null
  }
}

function searchSnapshot(snapshot, workspace, query, liveRuntime) {
  const normalized = query.trim().toLowerCase()
  if (!normalized) return []
  if (liveRuntime && snapshot.workspace) {
    return searchLivePeople(snapshot, query)
  }
  return workspace.rows
    .filter((row) => row.matchReasons.length > 0)
    .map((row) => ({
      id: row.id,
      name: row.displayName,
      organizationName: row.organizationName,
      matchReasons: row.matchReasons
    }))
}

export async function getCompanionSnapshot(input) {
  if (shouldUseLiveRuntime(input.seed)) {
    return getLiveCompanionSnapshot({ session: input.session })
  }
  return getCompanionSnapshotForSeed(input)
}

export async function getCompanionSnapshotForSeed(input) {
  const snapshot = requireSeed(input.seed)
  if (snapshot.session.userId !== input.session.userId) {
    throw new Error(`Seed '${input.seed}' does not belong to session user '${input.session.userId}'`)
  }
  return snapshot
}

export async function getCompanionWorkspaceData(input) {
  const snapshot = await getCompanionSnapshot(input)
  const featureGates = getEntitlementFeatureStatuses(snapshot.entitlement)
  const liveRuntime = shouldUseLiveRuntime(input.seed)
  const workspaceProjection = resolveWorkspaceProjection({
    snapshot,
    query: input.query,
    circle: input.circle,
    event: input.event,
    sort: input.sort,
    page: input.page,
    pageSize: input.pageSize,
    selected: input.selected,
    selection: input.selection
  })
  const workspaceSelection = workspaceProjection.selection ?? buildWorkspaceSelectionState({
    availableIds: workspaceProjection.rows.map((row) => row.id)
  })
  const workspaceActions = buildWorkspaceActionDescriptors(snapshot.entitlement)
  const workspaceExport = buildWorkspaceExportState({
    workspace: {
      snapshot,
      workspaceRows: workspaceProjection.rows
    },
    selectedIds: workspaceSelection.selectedIds
  })

  return {
    snapshot,
    recentPeople: snapshot.recentPeople,
    circles: snapshot.circles,
    searchResults: searchSnapshot(snapshot, workspaceProjection, input.query ?? '', liveRuntime),
    workspaceRows: workspaceProjection.rows,
    querySummary: workspaceProjection.querySummary,
    pagination: workspaceProjection.pagination,
    emptyState: workspaceProjection.emptyState,
    selectedPersonId: workspaceProjection.selectedPersonId,
    selectedPersonTimeline: workspaceProjection.selectedPersonTimeline,
    selectedPersonContinuity: workspaceProjection.selectedPersonContinuity,
    workspaceSelection,
    workspaceActions,
    workspaceActionResult: workspaceProjection.actionResult ?? null,
    workspaceExport,
    syncPanel: snapshot.syncPanel,
    entitlement: snapshot.entitlement,
    planPanel: buildEntitlementPlanPanel(snapshot.entitlement, featureGates),
    blockedCreate: buildBlockedCreateState(snapshot.entitlement),
    featureGates
  }
}

export async function getRecentPeople(input) { return (await getCompanionSnapshot(input)).recentPeople }
export async function getCircles(input) { return (await getCompanionSnapshot(input)).circles }
export async function getSyncPanel(input) { return (await getCompanionSnapshot(input)).syncPanel }
export async function getEntitlementSnapshot(input) { return (await getCompanionSnapshot(input)).entitlement }
export async function getEntitlementWorkspaceState(input) {
  const snapshot = await getEntitlementSnapshot(input)
  const featureGates = getEntitlementFeatureStatuses(snapshot)
  return {
    entitlement: snapshot,
    planPanel: buildEntitlementPlanPanel(snapshot, featureGates),
    blockedCreate: buildBlockedCreateState(snapshot),
    featureGates
  }
}
export async function getPersonDetail(input) {
  const snapshot = await getCompanionSnapshot(input)
  const person = snapshot.peopleById[input.id]
  if (!person) throw new Error(`Person '${input.id}' not found for seed '${input.seed}'`)
  return person
}
export async function searchPeople(input) {
  return (await getCompanionWorkspaceData(input)).searchResults
}
