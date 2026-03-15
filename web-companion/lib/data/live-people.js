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

  return {
    ...snapshot,
    entitlement: normalizeEntitlementSnapshot(snapshot.entitlement)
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
  throw invalidPayload('entitlement.source must be a supported provider-neutral source.')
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
    fetchedAt: requireString(record.fetchedAt, 'entitlement.refresh.fetchedAt'),
    lastSuccessfulAt: requireNullableString(record.lastSuccessfulAt, 'entitlement.refresh.lastSuccessfulAt'),
    staleAfterSeconds: requireNumber(record.staleAfterSeconds, 'entitlement.refresh.staleAfterSeconds'),
    isStale: requireBoolean(record.isStale, 'entitlement.refresh.isStale')
  }
}

function normalizeAttention(value, refresh) {
  const record = requireRecord(value, 'entitlement.attention')
  const state = requireEnum(record.state, ['ok', 'needsAttention'], 'entitlement.attention.state')
  const code = normalizeAttentionCode(record.code)
  const summary = requireNullableString(record.summary, 'entitlement.attention.summary')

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

function requireString(value, field) {
  if (typeof value === 'string' && value.trim().length > 0) {
    return value
  }
  throw invalidPayload(`${field} must be a non-empty string.`)
}

function requireNullableString(value, field) {
  if (value == null) {
    return null
  }
  return requireString(value, field)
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

function invalidPayload(message) {
  return new LivePeopleDataError({
    code: 'sync.live.invalid_payload',
    status: 502,
    message: `Live continuity entitlement payload is invalid: ${message}`
  })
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

  let response
  try {
    response = await fetch(endpoint, {
      headers: {
        accept: 'application/json',
        authorization: `Bearer ${input.session.userId}`,
        'x-amc-user-id': input.session.userId,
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

function deriveMatchReasons(detail, normalized) {
  if (!detail) {
    return []
  }

  const reasons = new Set()
  const record = [detail.name, detail.organizationName, detail.notes, ...detail.circleNames]
  if (record.some((value) => value.toLowerCase().includes(normalized))) {
    reasons.add('Profile')
  }
  if (detail.timeline.some((entry) => entry.eventName.toLowerCase().includes(normalized) || entry.notes.toLowerCase().includes(normalized))) {
    reasons.add('Event')
  }
  if (detail.circleNames.some((circle) => circle.toLowerCase().includes(normalized))) {
    reasons.add('Circle')
  }
  return [...reasons]
}

export function searchLivePeople(snapshot, query) {
  const normalized = query.trim().toLowerCase()
  if (!normalized) {
    return []
  }

  return snapshot.recentPeople
    .map((person) => ({
      id: person.id,
      name: person.name,
      organizationName: person.organizationName,
      matchReasons: deriveMatchReasons(snapshot.peopleById[person.id], normalized)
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
