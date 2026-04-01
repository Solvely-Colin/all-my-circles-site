import { getCompanionWorkspaceData } from '../../../lib/data/people.js'
import { protectAppRoute } from '../../../lib/auth/session.js'

function pickWorkspaceValue(explicitValue, searchParams, key) {
  if (explicitValue !== undefined) {
    return explicitValue
  }
  if (!searchParams || typeof searchParams !== 'object') {
    return undefined
  }
  return searchParams[key]
}

function normalizeRouteText(value) {
  if (Array.isArray(value)) {
    return typeof value[0] === 'string' ? value[0].trim() : ''
  }
  if (typeof value === 'string') {
    return value.trim()
  }
  return ''
}

function normalizeRouteSelection(value) {
  const normalized = normalizeRouteText(value)
  return normalized || undefined
}

function normalizeRouteList(value) {
  if (Array.isArray(value)) {
    return value.map((entry) => String(entry).trim()).filter(Boolean)
  }
  if (typeof value === 'string') {
    return value.trim() || undefined
  }
  return undefined
}

export function resolveWorkspaceRouteState(input = {}) {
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

export async function renderCirclesPage(input) {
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
