export class LivePeopleDataError extends Error {
  constructor(input) {
    super(input.message)
    this.name = 'LivePeopleDataError'
    this.code = input.code
    this.status = input.status
    this.cause = input.cause
  }
}

let runtime = {}

export function setLivePeopleRuntime(nextRuntime) {
  runtime = nextRuntime
}

export function resetLivePeopleRuntime() {
  runtime = {}
}

function getConfiguredEndpoint() {
  return process.env.AMC_WEB_CONTINUITY_URL?.trim() ?? ''
}

function validateSnapshotShape(snapshot) {
  if (!snapshot?.session?.userId || !Array.isArray(snapshot.recentPeople) || !snapshot.peopleById || !snapshot.syncPanel) {
    throw new LivePeopleDataError({
      code: 'sync.live.invalid_payload',
      status: 502,
      message: 'Live continuity payload was missing required people snapshot fields.'
    })
  }

  if (snapshot.workspace == null) {
    throw new LivePeopleDataError({
      code: 'sync.live.invalid_payload',
      status: 502,
      message: 'Live continuity payload was missing the all-contacts workspace projection.'
    })
  }

  return {
    ...snapshot,
    entitlement: normalizeEntitlementSnapshot(snapshot.entitlement),
    workspace: normalizeWorkspaceSnapshot(snapshot.workspace, snapshot.peopleById)
  }
}

function normalizeWorkspaceSnapshot(value, peopleById) {
  const record = requireRecord(value, 'all-contacts workspace')
  const rows = requireArray(record.rows, 'workspace.rows').map((entry, index) => normalizeWorkspaceRow(entry, index))
  const querySummary = record.querySummary == null
    ? deriveDefaultWorkspaceQuerySummary(rows, requireNullableText(record.selectedPersonId, 'workspace.selectedPersonId'))
    : normalizeWorkspaceQuerySummary(record.querySummary)
  const pagination = record.pagination == null
    ? derivePagination(querySummary)
    : normalizeWorkspacePagination(record.pagination)
  const emptyState = record.emptyState == null ? null : normalizeWorkspaceEmptyState(record.emptyState)
  const selectedPersonId = requireNullableText(record.selectedPersonId ?? querySummary.selectedPersonId, 'workspace.selectedPersonId')
  const selectedPersonDetail = selectedPersonId ? peopleById[selectedPersonId] : undefined
  const selection = normalizeWorkspaceSelection(record.selection, rows)
  const actionResult = record.actionResult == null ? null : normalizeWorkspaceActionResult(record.actionResult)
  const exportState = record.export == null ? null : normalizeWorkspaceExportState(record.export)

  return {
    rows,
    querySummary,
    pagination,
    emptyState,
    selectedPersonId,
    selectedPersonTimeline: record.selectedPersonTimeline == null
      ? (selectedPersonDetail?.timeline ?? [])
      : normalizeTimeline(record.selectedPersonTimeline, 'workspace.selectedPersonTimeline'),
    selectedPersonContinuity: record.selectedPersonContinuity == null
      ? { sourceCaptures: (selectedPersonDetail?.sourceCaptures ?? []).map((entry, index) => normalizeSourceCaptureSummary(entry, index)) }
      : normalizeSelectedPersonContinuity(record.selectedPersonContinuity),
    selection,
    actionResult,
    export: exportState
  }
}

function normalizeWorkspaceRow(value, index) {
  const record = requireRecord(value, `workspace.rows[${index}]`)
  const displayName = requireText(record.displayName ?? record.name, `workspace.rows[${index}].displayName`)
  return {
    id: requireText(record.id, `workspace.rows[${index}].id`),
    name: displayName,
    displayName,
    organizationName: requireText(record.organizationName ?? '', `workspace.rows[${index}].organizationName`),
    circleNames: requireStringArray(record.circleNames ?? [], `workspace.rows[${index}].circleNames`),
    lastEncounterSummary: requireText(record.lastEncounterSummary ?? '', `workspace.rows[${index}].lastEncounterSummary`),
    matchReasons: requireStringArray(record.matchReasons ?? [], `workspace.rows[${index}].matchReasons`),
    matchedTerms: requireStringArray(record.matchedTerms ?? [], `workspace.rows[${index}].matchedTerms`),
    sortValue: requireNullableText(record.sortValue, `workspace.rows[${index}].sortValue`)
  }
}

function deriveDefaultWorkspaceQuerySummary(rows, selectedPersonId) {
  return {
    query: '',
    appliedFilters: {
      circleIds: [],
      eventIds: []
    },
    sort: 'lastEncounterDesc',
    page: 1,
    pageSize: rows.length,
    totalCount: rows.length,
    selectedPersonId
  }
}

function normalizeWorkspaceQuerySummary(value) {
  const record = requireRecord(value, 'workspace.querySummary')
  return {
    query: requireText(record.query ?? '', 'workspace.querySummary.query'),
    appliedFilters: normalizeAppliedFilters(record.appliedFilters),
    sort: requireText(record.sort, 'workspace.querySummary.sort'),
    page: requireNumber(record.page, 'workspace.querySummary.page'),
    pageSize: requireNumber(record.pageSize, 'workspace.querySummary.pageSize'),
    totalCount: requireNumber(record.totalCount, 'workspace.querySummary.totalCount'),
    selectedPersonId: requireNullableText(record.selectedPersonId, 'workspace.querySummary.selectedPersonId')
  }
}

function normalizeWorkspacePagination(value) {
  const record = requireRecord(value, 'workspace.pagination')
  return {
    page: requireNumber(record.page, 'workspace.pagination.page'),
    pageSize: requireNumber(record.pageSize, 'workspace.pagination.pageSize'),
    totalCount: requireNumber(record.totalCount, 'workspace.pagination.totalCount'),
    totalPages: requireNumber(record.totalPages, 'workspace.pagination.totalPages'),
    hasPreviousPage: requireBoolean(record.hasPreviousPage, 'workspace.pagination.hasPreviousPage'),
    hasNextPage: requireBoolean(record.hasNextPage, 'workspace.pagination.hasNextPage')
  }
}

function normalizeWorkspaceEmptyState(value) {
  const record = requireRecord(value, 'workspace.emptyState')
  return {
    reasonCode: requireText(record.reasonCode, 'workspace.emptyState.reasonCode'),
    summary: requireText(record.summary, 'workspace.emptyState.summary'),
    appliedFilters: normalizeAppliedFilters(record.appliedFilters)
  }
}

function normalizeWorkspaceSelection(value, rows) {
  const record = requireRecord(value ?? {}, 'workspace.selection')
  const mode = record.mode == null ? 'explicit' : requireText(record.mode, 'workspace.selection.mode')
  if (mode !== 'explicit') {
    throw invalidPayload('workspace.selection.mode must be explicit.')
  }

  const availableIDs = new Set(rows.map((row) => row.id))
  const selectedIds = requireStringArray(record.selectedIds ?? [], 'workspace.selection.selectedIds')
    .filter((selectedId) => availableIDs.has(selectedId))

  return {
    mode: 'explicit',
    selectedIds,
    selectedCount: selectedIds.length
  }
}

function normalizeWorkspaceActionResult(value) {
  const record = requireRecord(value, 'workspace.actionResult')
  const operation = requireText(record.operation, 'workspace.actionResult.operation')
  if (operation !== 'add' && operation !== 'remove') {
    throw invalidPayload('workspace.actionResult.operation must be add or remove.')
  }

  return {
    updatedCount: requireNumber(record.updatedCount, 'workspace.actionResult.updatedCount'),
    skippedCount: requireNumber(record.skippedCount, 'workspace.actionResult.skippedCount'),
    circleId: requireText(record.circleId, 'workspace.actionResult.circleId'),
    operation
  }
}

function normalizeWorkspaceExportState(value) {
  const record = requireRecord(value, 'workspace.export')
  const selectionMode = record.selectionMode == null ? 'explicit' : requireText(record.selectionMode, 'workspace.export.selectionMode')
  if (selectionMode !== 'explicit') {
    throw invalidPayload('workspace.export.selectionMode must be explicit.')
  }

  return {
    filename: requireText(record.filename, 'workspace.export.filename'),
    headers: requireStringArray(record.headers ?? [], 'workspace.export.headers'),
    rowCount: requireNumber(record.rowCount, 'workspace.export.rowCount'),
    columnCount: requireNumber(record.columnCount, 'workspace.export.columnCount'),
    selectedCount: requireNumber(record.selectedCount, 'workspace.export.selectedCount'),
    selectionMode
  }
}

function normalizeAppliedFilters(value) {
  const record = requireRecord(value ?? {}, 'workspace.appliedFilters')
  return {
    circleIds: requireStringArray(record.circleIds ?? [], 'workspace.appliedFilters.circleIds'),
    eventIds: requireStringArray(record.eventIds ?? [], 'workspace.appliedFilters.eventIds')
  }
}

function derivePagination(querySummary) {
  const totalPages = querySummary.totalCount === 0 ? 0 : Math.ceil(querySummary.totalCount / Math.max(querySummary.pageSize, 1))
  return {
    page: querySummary.page,
    pageSize: querySummary.pageSize,
    totalCount: querySummary.totalCount,
    totalPages,
    hasPreviousPage: querySummary.page > 1,
    hasNextPage: totalPages > 0 && querySummary.page < totalPages
  }
}

function normalizeTimeline(value, field) {
  return requireArray(value, field).map((entry, index) => {
    const record = requireRecord(entry, `${field}[${index}]`)
    return {
      id: requireText(record.id, `${field}[${index}].id`),
      eventName: requireText(record.eventName ?? '', `${field}[${index}].eventName`),
      locationName: requireText(record.locationName ?? '', `${field}[${index}].locationName`),
      notes: requireText(record.notes ?? '', `${field}[${index}].notes`),
      occurredAt: requireText(record.occurredAt ?? '', `${field}[${index}].occurredAt`),
      linkedEventName: requireNullableText(record.linkedEventName, `${field}[${index}].linkedEventName`) ?? undefined,
      sourceLabel: requireNullableText(record.sourceLabel, `${field}[${index}].sourceLabel`) ?? undefined
    }
  })
}

function normalizeSelectedPersonContinuity(value) {
  const record = requireRecord(value, 'workspace.selectedPersonContinuity')
  return {
    sourceCaptures: requireArray(record.sourceCaptures ?? [], 'workspace.selectedPersonContinuity.sourceCaptures')
      .map((entry, index) => normalizeSourceCaptureSummary(entry, index))
  }
}

function normalizeSourceCaptureSummary(value, index = 0) {
  const record = requireRecord(value, `sourceCapture[${index}]`)
  return {
    id: requireText(record.id, `sourceCapture[${index}].id`),
    originalFilename: requireText(record.originalFilename, `sourceCapture[${index}].originalFilename`),
    kind: requireNullableText(record.kind, `sourceCapture[${index}].kind`) ?? undefined,
    remoteAssetID: requireNullableText(record.remoteAssetID, `sourceCapture[${index}].remoteAssetID`) ?? undefined
  }
}

function normalizeEntitlementSnapshot(snapshot) {
  const record = requireRecord(snapshot, 'entitlement snapshot')
  const tier = requireEnum(record.tier, ['free', 'paid'], 'entitlement.tier')
  const source = normalizeSource(record.source)
  const contactUsage = normalizeContactUsage(record.contactUsage)
  const featureGates = normalizeFeatureGates(record.featureGates)
  const refresh = normalizeRefresh(record.refresh)
  const attention = normalizeAttention(record.attention, refresh)

  return { tier, source, contactUsage, featureGates, refresh, attention }
}

function normalizeSource(value) {
  if (value === 'backendAuthenticated' || value === 'backend_authenticated') {
    return 'backendAuthenticated'
  }
  throw invalidEntitlementPayload('entitlement.source must be a supported provider-neutral source.')
}

function normalizeContactUsage(value) {
  const record = requireRecord(value, 'entitlement.contactUsage')
  return {
    used: requireNumber(record.used, 'entitlement.contactUsage.used'),
    limit: requireNullableNumber(record.limit, 'entitlement.contactUsage.limit'),
    remaining: requireNullableNumber(record.remaining, 'entitlement.contactUsage.remaining')
  }
}

function normalizeFeatureGates(value) {
  const record = requireRecord(value, 'entitlement.featureGates')
  return {
    followUpReminders: requireBoolean(record.followUpReminders, 'entitlement.featureGates.followUpReminders'),
    workspaceExport: requireBoolean(record.workspaceExport, 'entitlement.featureGates.workspaceExport'),
    bulkOperations: requireBoolean(record.bulkOperations, 'entitlement.featureGates.bulkOperations')
  }
}

function normalizeRefresh(value) {
  const record = requireRecord(value, 'entitlement.refresh')
  return {
    fetchedAt: requireText(record.fetchedAt, 'entitlement.refresh.fetchedAt'),
    lastSuccessfulAt: requireNullableText(record.lastSuccessfulAt, 'entitlement.refresh.lastSuccessfulAt'),
    staleAfterSeconds: requireNumber(record.staleAfterSeconds, 'entitlement.refresh.staleAfterSeconds'),
    isStale: requireBoolean(record.isStale, 'entitlement.refresh.isStale')
  }
}

function normalizeAttention(value, refresh) {
  const record = requireRecord(value, 'entitlement.attention')
  const state = requireEnum(record.state, ['ok', 'needsAttention'], 'entitlement.attention.state')
  const code = normalizeAttentionCode(record.code)
  const summary = requireNullableText(record.summary, 'entitlement.attention.summary')

  if (refresh.isStale && code == null) {
    return {
      state: 'needsAttention',
      code: 'entitlement.snapshot.stale',
      summary: summary ?? 'The backend-authenticated entitlement snapshot is stale.'
    }
  }

  return { state, code, summary }
}

function normalizeAttentionCode(value) {
  if (value == null) {
    return null
  }

  return requireEnum(
    value,
    [
      'entitlement.snapshot.stale',
      'entitlement.snapshot.unavailable',
      'entitlement.reconciliation.pending'
    ],
    'entitlement.attention.code'
  )
}

function requireRecord(value, field) {
  if (value && typeof value === 'object' && Array.isArray(value) === false) {
    return value
  }
  throw invalidPayload(`${field} was missing or not an object.`)
}

function requireArray(value, field) {
  if (Array.isArray(value)) {
    return value
  }
  throw invalidPayload(`${field} must be an array.`)
}

function requireText(value, field) {
  if (typeof value === 'string') {
    return value
  }
  throw invalidPayload(`${field} must be a string.`)
}

function requireNullableText(value, field) {
  if (value == null) {
    return null
  }
  return requireText(value, field)
}

function requireStringArray(value, field) {
  return requireArray(value, field).map((entry, index) => requireText(entry, `${field}[${index}]`))
}

function requireNumber(value, field) {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return value
  }
  throw invalidPayload(`${field} must be a finite number.`)
}

function requireNullableNumber(value, field) {
  if (value == null) {
    return null
  }
  return requireNumber(value, field)
}

function requireBoolean(value, field) {
  if (typeof value === 'boolean') {
    return value
  }
  throw invalidPayload(`${field} must be a boolean.`)
}

function requireEnum(value, allowed, field) {
  if (typeof value === 'string' && allowed.includes(value)) {
    return value
  }
  throw invalidPayload(`${field} must be one of ${allowed.join(', ')}.`)
}

function invalidEntitlementPayload(message) {
  return new LivePeopleDataError({
    code: 'sync.live.invalid_payload',
    status: 502,
    message: `Live continuity entitlement payload is invalid: ${message}`
  })
}

function invalidPayload(message) {
  return new LivePeopleDataError({
    code: 'sync.live.invalid_payload',
    status: 502,
    message: `Live continuity payload is invalid: ${message}`
  })
}

export function resolveContinuityAuth(session) {
  const continuityUserId = session.continuityUserId?.trim() ?? ''
  const continuityBearerToken = session.continuityBearerToken?.trim() ?? ''

  if (!continuityUserId || !continuityBearerToken) {
    throw new LivePeopleDataError({
      code: 'sync.live.auth_missing',
      status: 401,
      message: 'Live continuity reads require continuity session credentials.'
    })
  }

  return { continuityUserId, continuityBearerToken }
}

async function fetchSnapshotFromHttp(input) {
  const endpoint = getConfiguredEndpoint()
  if (!endpoint) {
    throw new LivePeopleDataError({
      code: 'sync.live.config_missing',
      status: 503,
      message: 'Live continuity runtime is selected but AMC_WEB_CONTINUITY_URL is not configured.'
    })
  }

  const { continuityUserId, continuityBearerToken } = resolveContinuityAuth(input.session)

  let response
  try {
    response = await fetch(endpoint, {
      headers: {
        accept: 'application/json',
        authorization: `Bearer ${continuityBearerToken}`,
        'x-amc-user-id': continuityUserId,
        'x-amc-session-email': input.session.email
      },
      cache: 'no-store'
    })
  } catch (error) {
    throw new LivePeopleDataError({
      code: 'sync.live.fetch_failed',
      status: 502,
      message: 'Live continuity request failed before the backend returned a response.',
      cause: error
    })
  }

  let payload = null
  try {
    payload = await response.json()
  } catch (error) {
    throw new LivePeopleDataError({
      code: 'sync.live.invalid_payload',
      status: 502,
      message: 'Live continuity response was not valid JSON.',
      cause: error
    })
  }

  if (!response.ok) {
    const code = typeof payload?.code === 'string' ? payload.code : 'sync.live.continuity_unavailable'
    const message = typeof payload?.message === 'string'
      ? payload.message
      : `Live continuity request failed with status ${response.status}.`

    throw new LivePeopleDataError({ code, status: response.status, message })
  }

  return validateSnapshotShape(payload)
}

export async function getLiveCompanionSnapshot(input) {
  if (!input.session.userId || !input.session.email) {
    throw new LivePeopleDataError({
      code: 'sync.live.auth_missing',
      status: 401,
      message: 'Live continuity reads require an authenticated session.'
    })
  }

  resolveContinuityAuth(input.session)

  if (runtime.fetchSnapshot) {
    try {
      return validateSnapshotShape(await runtime.fetchSnapshot(input))
    } catch (error) {
      if (error instanceof LivePeopleDataError) {
        throw error
      }

      throw new LivePeopleDataError({
        code: 'sync.live.fetch_failed',
        status: 502,
        message: 'Live continuity runtime failed to produce a people snapshot.',
        cause: error
      })
    }
  }

  return fetchSnapshotFromHttp(input)
}

function containsPositiveMatch(value, normalized) {
  const haystack = value.toLowerCase()
  if (!haystack.includes(normalized)) {
    return false
  }

  return [
    `no ${normalized}`,
    `not ${normalized}`,
    `without ${normalized}`
  ].every((negatedPhrase) => haystack.includes(negatedPhrase) === false)
}

function deriveMatchReasons(detail, normalized) {
  if (!detail) {
    return []
  }

  const reasons = new Set()
  const profileFields = [detail.name, detail.organizationName, ...detail.circleNames]
  if (profileFields.some((value) => value.toLowerCase().includes(normalized)) || containsPositiveMatch(detail.notes, normalized)) {
    reasons.add('Profile')
  }
  if (detail.timeline.some((entry) => entry.eventName.toLowerCase().includes(normalized) || containsPositiveMatch(entry.notes, normalized))) {
    reasons.add('Event')
  }
  if (detail.circleNames.some((circle) => circle.toLowerCase().includes(normalized))) {
    reasons.add('Circle')
  }
  return [...reasons]
}

function workspaceRowsForSearch(snapshot) {
  return snapshot.workspace?.rows ?? []
}

export function searchLivePeople(snapshot, query) {
  const normalized = query.trim().toLowerCase()
  if (!normalized) {
    return []
  }

  return workspaceRowsForSearch(snapshot)
    .map((row) => ({
      id: row.id,
      name: row.name,
      organizationName: row.organizationName,
      matchReasons: deriveMatchReasons(snapshot.peopleById[row.id], normalized)
    }))
    .filter((person) => person.matchReasons.length > 0)
}

export function buildPeopleSnapshot(input) {
  return {
    session: input.session,
    recentPeople: input.recentPeople,
    peopleById: input.peopleById,
    circles: input.circles,
    syncPanel: input.syncPanel,
    entitlement: input.entitlement,
    searchResults: []
  }
}
