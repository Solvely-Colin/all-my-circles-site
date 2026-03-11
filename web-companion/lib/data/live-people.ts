import type { CircleSummary, CompanionSnapshot, PersonDetail, PersonSummary, SearchResult, SyncPanel, WebSession } from './people'

export type LiveContinuityRuntime = {
  fetchSnapshot?: (input: { session: WebSession }) => Promise<CompanionSnapshot>
}

export type LivePeopleDataErrorCode =
  | 'sync.live.auth_missing'
  | 'sync.live.config_missing'
  | 'sync.live.fetch_failed'
  | 'sync.live.invalid_payload'
  | 'sync.live.continuity_unavailable'

export class LivePeopleDataError extends Error {
  code: LivePeopleDataErrorCode
  status: number
  cause?: unknown

  constructor(input: { code: LivePeopleDataErrorCode; message: string; status: number; cause?: unknown }) {
    super(input.message)
    this.name = 'LivePeopleDataError'
    this.code = input.code
    this.status = input.status
    this.cause = input.cause
  }
}

let runtime: LiveContinuityRuntime = {}

export function setLivePeopleRuntime(nextRuntime: LiveContinuityRuntime) {
  runtime = nextRuntime
}

export function resetLivePeopleRuntime() {
  runtime = {}
}

function getConfiguredEndpoint() {
  return process.env.AMC_WEB_CONTINUITY_URL?.trim() ?? ''
}

function validateSnapshotShape(snapshot: CompanionSnapshot) {
  if (!snapshot?.session?.userId || !Array.isArray(snapshot.recentPeople) || !snapshot.peopleById || !snapshot.syncPanel) {
    throw new LivePeopleDataError({
      code: 'sync.live.invalid_payload',
      status: 502,
      message: 'Live continuity payload was missing required people snapshot fields.'
    })
  }

  return snapshot
}

async function fetchSnapshotFromHttp(input: { session: WebSession }) {
  const endpoint = getConfiguredEndpoint()
  if (!endpoint) {
    throw new LivePeopleDataError({
      code: 'sync.live.config_missing',
      status: 503,
      message: 'Live continuity runtime is selected but AMC_WEB_CONTINUITY_URL is not configured.'
    })
  }

  let response: Response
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

  let payload: unknown = null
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
    const code = typeof (payload as { code?: unknown })?.code === 'string'
      ? ((payload as { code: LivePeopleDataErrorCode }).code)
      : 'sync.live.continuity_unavailable'
    const message = typeof (payload as { message?: unknown })?.message === 'string'
      ? (payload as { message: string }).message
      : `Live continuity request failed with status ${response.status}.`

    throw new LivePeopleDataError({
      code,
      status: response.status,
      message
    })
  }

  return validateSnapshotShape(payload as CompanionSnapshot)
}

export async function getLiveCompanionSnapshot(input: { session: WebSession }) {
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

export function searchLivePeople(snapshot: CompanionSnapshot, query: string): SearchResult[] {
  const normalized = query.trim().toLowerCase()
  if (!normalized) {
    return []
  }

  return snapshot.recentPeople
    .map((person): SearchResult => ({
      id: person.id,
      name: person.name,
      organizationName: person.organizationName,
      matchReasons: deriveMatchReasons(snapshot.peopleById[person.id], normalized)
    }))
    .filter((person) => person.matchReasons.length > 0)
}

function deriveMatchReasons(detail: PersonDetail | undefined, normalized: string) {
  if (!detail) {
    return []
  }

  const reasons = new Set<string>()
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

export function buildPeopleSnapshot(input: {
  session: WebSession
  recentPeople: PersonSummary[]
  peopleById: Record<string, PersonDetail>
  circles: CircleSummary[]
  syncPanel: SyncPanel
}): CompanionSnapshot {
  return {
    session: input.session,
    recentPeople: input.recentPeople,
    peopleById: input.peopleById,
    circles: input.circles,
    syncPanel: input.syncPanel,
    searchResults: []
  }
}
