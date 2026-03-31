import { resolveContinuityAuth } from './live-people.js'

const WORKSPACE_SELECTION_MODE = 'explicit'

export const CURATED_WORKSPACE_CSV_HEADERS = [
  'Full Name',
  'Organization',
  'Role Title',
  'Circles',
  'Last Encounter Date',
  'Last Encounter Event',
  'Last Encounter Location',
  'Notes'
]

export class WorkspaceActionError extends Error {
  constructor(input) {
    super(input.message)
    this.name = 'WorkspaceActionError'
    this.code = input.code
    this.status = input.status
    this.cause = input.cause
  }
}

function uniqueIds(values) {
  const seen = new Set()
  const unique = []
  for (const value of values) {
    if (!value || seen.has(value)) {
      continue
    }
    seen.add(value)
    unique.push(value)
  }
  return unique
}

function normalizeSelectionInput(value) {
  if (Array.isArray(value)) {
    return uniqueIds(value.map((entry) => String(entry).trim()).filter(Boolean))
  }
  if (typeof value === 'string') {
    return uniqueIds(value.split(',').map((entry) => entry.trim()).filter(Boolean))
  }
  return []
}

export function buildWorkspaceSelectionState(input) {
  const availableSet = new Set(input.availableIds)
  const preferredSelection = input.selection !== undefined
    ? normalizeSelectionInput(input.selection)
    : uniqueIds(input.fallbackSelection?.selectedIds ?? [])

  const selectedIds = preferredSelection.filter((id) => availableSet.has(id))

  return {
    mode: WORKSPACE_SELECTION_MODE,
    selectedIds,
    selectedCount: selectedIds.length
  }
}

function makeDescriptor(input) {
  return {
    enabled: input.enabled,
    reasonCode: input.reasonCode,
    message: input.message,
    upgradeLabel: input.upgradeLabel,
    selectionMode: WORKSPACE_SELECTION_MODE
  }
}

export function buildWorkspaceActionDescriptors(entitlement) {
  const actions = {
    bulkEdit: entitlement.featureGates.bulkOperations
      ? makeDescriptor({
          enabled: true,
          reasonCode: null,
          message: 'Add or remove a circle for the explicit selected contacts only.',
          upgradeLabel: null
        })
      : makeDescriptor({
          enabled: false,
          reasonCode: 'entitlement.feature.bulk_operations.upgrade_required',
          message: 'Bulk circle edits require the paid workspace plan.',
          upgradeLabel: 'Upgrade to bulk edit'
        }),
    exportCsv: entitlement.featureGates.workspaceExport
      ? makeDescriptor({
          enabled: true,
          reasonCode: null,
          message: 'Download a curated CSV for the explicit selected contacts only.',
          upgradeLabel: null
        })
      : makeDescriptor({
          enabled: false,
          reasonCode: 'entitlement.feature.workspace_export.upgrade_required',
          message: 'Curated CSV export requires the paid workspace plan.',
          upgradeLabel: 'Upgrade to export'
        })
  }

  if (entitlement.attention.state === 'needsAttention' || entitlement.refresh.isStale) {
    actions.attention = makeDescriptor({
      enabled: false,
      reasonCode: 'entitlement.snapshot.attention_required',
      message: 'Resolve entitlement attention before premium workspace actions can continue.',
      upgradeLabel: null
    })
  }

  return actions
}

function getContinuityEndpoint(path) {
  const baseUrl = process.env.AMC_WEB_CONTINUITY_URL?.trim() ?? ''
  if (!baseUrl) {
    throw new WorkspaceActionError({
      code: 'sync.live.config_missing',
      status: 503,
      message: 'Live continuity runtime is selected but AMC_WEB_CONTINUITY_URL is not configured.'
    })
  }

  return `${baseUrl.replace(/\/$/, '')}/${path.replace(/^\//, '')}`
}

function buildContinuityHeaders(session) {
  const { continuityUserId, continuityBearerToken } = resolveContinuityAuth(session)
  return {
    accept: 'application/json',
    authorization: `Bearer ${continuityBearerToken}`,
    'x-amc-user-id': continuityUserId,
    'x-amc-session-email': session.email
  }
}

function requireText(value, field) {
  if (typeof value === 'string') {
    return value
  }
  throw new WorkspaceActionError({
    code: 'workspace.action.invalid_payload',
    status: 502,
    message: `Live workspace action payload must include ${field} as a string.`
  })
}

function requireNumber(value, field) {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return value
  }
  throw new WorkspaceActionError({
    code: 'workspace.action.invalid_payload',
    status: 502,
    message: `Live workspace action payload must include ${field} as a finite number.`
  })
}

function normalizeBulkActionResult(value) {
  const record = value && typeof value === 'object' && Array.isArray(value) === false ? value : null
  if (!record) {
    throw new WorkspaceActionError({
      code: 'workspace.action.invalid_payload',
      status: 502,
      message: 'Live workspace action payload must be an object with updatedCount, skippedCount, circleId, and operation.'
    })
  }

  const operation = requireText(record.operation, 'operation')
  if (operation !== 'add' && operation !== 'remove') {
    throw new WorkspaceActionError({
      code: 'workspace.action.invalid_payload',
      status: 502,
      message: 'Live workspace action payload must include operation as add or remove.'
    })
  }

  return {
    updatedCount: requireNumber(record.updatedCount, 'updatedCount'),
    skippedCount: requireNumber(record.skippedCount, 'skippedCount'),
    circleId: requireText(record.circleId, 'circleId'),
    operation
  }
}

function normalizeWorkspaceExportPayload(value) {
  const record = value && typeof value === 'object' && Array.isArray(value) === false ? value : null
  if (!record) {
    throw new WorkspaceActionError({
      code: 'workspace.export.invalid_payload',
      status: 502,
      message: 'Live workspace CSV export payload must be an object with filename, rowCount, columnCount, and csv.'
    })
  }

  if (
    typeof record.filename !== 'string' ||
    typeof record.csv !== 'string' ||
    typeof record.rowCount !== 'number' ||
    typeof record.columnCount !== 'number'
  ) {
    throw new WorkspaceActionError({
      code: 'workspace.export.invalid_payload',
      status: 502,
      message: 'Live workspace CSV export payload must include filename, rowCount, columnCount, and csv.'
    })
  }

  return {
    filename: record.filename,
    csv: record.csv,
    rowCount: record.rowCount,
    columnCount: record.columnCount,
    headers: Array.isArray(record.headers) ? record.headers.filter((entry) => typeof entry === 'string') : undefined
  }
}

async function readJsonResponse(response, invalidCode, invalidMessage) {
  try {
    return await response.json()
  } catch (error) {
    throw new WorkspaceActionError({
      code: invalidCode,
      status: 502,
      message: invalidMessage,
      cause: error
    })
  }
}

function buildWorkspaceQueryString(input) {
  const params = new URLSearchParams()
  if (input.selectedIds.length > 0) {
    params.set('selected', input.selectedIds.join(','))
  }
  if (input.queryState.query) {
    params.set('q', input.queryState.query)
  }
  if (input.queryState.circleIds.length > 0) {
    params.set('circle', input.queryState.circleIds.join(','))
  }
  if (input.queryState.eventIds.length > 0) {
    params.set('event', input.queryState.eventIds.join(','))
  }
  if (input.queryState.sort) {
    params.set('sort', input.queryState.sort)
  }
  if (input.queryState.page) {
    params.set('page', String(input.queryState.page))
  }
  if (input.queryState.selectedPersonId) {
    params.set('selectedPersonId', input.queryState.selectedPersonId)
  }
  return params.toString()
}

export async function performLiveWorkspaceBulkEdit(input) {
  const response = await fetch(getContinuityEndpoint('workspace/actions/bulk-circle-membership'), {
    method: 'POST',
    headers: {
      ...buildContinuityHeaders(input.session),
      'content-type': 'application/json'
    },
    body: JSON.stringify({
      selectedIds: input.selectedIds,
      queryState: input.queryState,
      action: input.action
    }),
    cache: 'no-store'
  })

  const payload = await readJsonResponse(
    response,
    'workspace.action.invalid_payload',
    'Live workspace action response was not valid JSON.'
  )

  if (!response.ok) {
    const code = typeof payload?.code === 'string' ? payload.code : 'workspace.action.unavailable'
    const message = typeof payload?.message === 'string'
      ? payload.message
      : `Live workspace action request failed with status ${response.status}.`

    throw new WorkspaceActionError({ code, status: response.status, message })
  }

  return normalizeBulkActionResult(payload)
}

export async function fetchLiveWorkspaceCsvExport(input) {
  const queryString = buildWorkspaceQueryString({ selectedIds: input.selectedIds, queryState: input.queryState })
  const response = await fetch(`${getContinuityEndpoint('workspace/export.csv')}?${queryString}`, {
    method: 'GET',
    headers: buildContinuityHeaders(input.session),
    cache: 'no-store'
  })

  const payload = await readJsonResponse(
    response,
    'workspace.export.invalid_payload',
    'Live workspace CSV export response was not valid JSON.'
  )

  if (!response.ok) {
    const code = typeof payload?.code === 'string' ? payload.code : 'workspace.export.unavailable'
    const message = typeof payload?.message === 'string'
      ? payload.message
      : `Live workspace CSV export request failed with status ${response.status}.`

    throw new WorkspaceActionError({ code, status: response.status, message })
  }

  return normalizeWorkspaceExportPayload(payload)
}

function sortCircleNames(circleNames) {
  return [...circleNames].sort((left, right) => left.localeCompare(right, undefined, { sensitivity: 'base' }))
}

function updateSnapshotCircleMembership(input) {
  const circle = input.snapshot.circles.find((candidate) => candidate.id === input.action.circleId)
  if (!circle) {
    throw new WorkspaceActionError({
      code: 'workspace.action.circle_not_found',
      status: 404,
      message: `Circle '${input.action.circleId}' was not found in the workspace snapshot.`
    })
  }

  let updatedCount = 0
  let skippedCount = 0

  for (const selectedId of uniqueIds(input.selectedIds)) {
    const detail = input.snapshot.peopleById[selectedId]
    if (!detail) {
      continue
    }

    const hasMembership = detail.circleNames.includes(circle.name)
    const shouldBeMember = input.action.operation === 'add'

    if (hasMembership === shouldBeMember) {
      skippedCount += 1
      continue
    }

    detail.circleNames = shouldBeMember
      ? sortCircleNames([...detail.circleNames, circle.name])
      : sortCircleNames(detail.circleNames.filter((name) => name !== circle.name))

    const recentPerson = input.snapshot.recentPeople.find((person) => person.id === selectedId)
    if (recentPerson) {
      recentPerson.circleNames = [...detail.circleNames]
    }

    if (input.snapshot.workspace) {
      const row = input.snapshot.workspace.rows.find((candidate) => candidate.id === selectedId)
      if (row) {
        row.circleNames = [...detail.circleNames]
      }
    }

    updatedCount += 1
  }

  circle.memberCount = Object.values(input.snapshot.peopleById)
    .filter((person) => person.circleNames.includes(circle.name)).length

  const result = {
    updatedCount,
    skippedCount,
    circleId: input.action.circleId,
    operation: input.action.operation
  }

  if (input.snapshot.workspace) {
    input.snapshot.workspace.selection = buildWorkspaceSelectionState({
      selection: input.selectedIds,
      availableIds: input.snapshot.workspace.rows.map((row) => row.id)
    })
    input.snapshot.workspace.actionResult = result
  }

  return result
}

export function applySeedWorkspaceBulkEdit(input) {
  return updateSnapshotCircleMembership(input)
}

function escapeCsvCell(value) {
  if (/[",\n]/.test(value)) {
    return `"${value.replaceAll('"', '""')}"`
  }
  return value
}

function formatCsvDate(value) {
  if (!value) {
    return ''
  }

  const parsed = new Date(value)
  if (Number.isNaN(parsed.getTime())) {
    return value
  }

  return parsed.toISOString().slice(0, 10)
}

function latestEncounter(detail) {
  return detail?.timeline?.[0]
}

function buildCuratedWorkspaceCsvRow(input) {
  const encounter = latestEncounter(input.detail)

  return {
    fullName: input.row.displayName || input.row.name || input.detail?.name || input.row.id,
    organization: input.row.organizationName || input.detail?.organizationName || '',
    roleTitle: input.detail?.roleTitle ?? '',
    circles: sortCircleNames(input.detail?.circleNames ?? input.row.circleNames ?? []).join('; '),
    lastEncounterDate: formatCsvDate(encounter?.occurredAt),
    lastEncounterEvent: encounter?.eventName ?? '',
    lastEncounterLocation: encounter?.locationName ?? '',
    notes: input.detail?.notes ?? ''
  }
}

function buildCuratedWorkspaceRows(input) {
  const rowsById = new Map(input.workspace.workspaceRows.map((row) => [row.id, row]))

  return uniqueIds(input.selectedIds)
    .map((selectedId) => {
      const row = rowsById.get(selectedId)
      if (!row) {
        return null
      }

      const detail = input.workspace.snapshot.peopleById[selectedId]
      return buildCuratedWorkspaceCsvRow({ row, detail })
    })
    .filter(Boolean)
}

export function buildCuratedWorkspaceCsvExport(input) {
  const rows = buildCuratedWorkspaceRows(input)
  const headers = [...CURATED_WORKSPACE_CSV_HEADERS]
  const csvRows = rows.map((row) => [
    row.fullName,
    row.organization,
    row.roleTitle,
    row.circles,
    row.lastEncounterDate,
    row.lastEncounterEvent,
    row.lastEncounterLocation,
    row.notes
  ])

  const csv = [headers, ...csvRows]
    .map((cells) => cells.map((cell) => escapeCsvCell(cell)).join(','))
    .join('\n')

  const timestamp = (input.now ?? new Date()).toISOString().slice(0, 10)

  return {
    filename: `all-my-circles-workspace-export-${timestamp}.csv`,
    headers,
    rowCount: rows.length,
    columnCount: headers.length,
    csv,
    rows
  }
}

export function buildWorkspaceExportState(input) {
  const exportArtifact = buildCuratedWorkspaceCsvExport(input)
  return {
    filename: exportArtifact.filename,
    headers: exportArtifact.headers,
    rowCount: exportArtifact.rowCount,
    columnCount: exportArtifact.columnCount,
    selectedCount: exportArtifact.rowCount,
    selectionMode: WORKSPACE_SELECTION_MODE
  }
}
