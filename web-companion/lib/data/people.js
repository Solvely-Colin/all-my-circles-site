import { getLiveCompanionSnapshot, searchLivePeople } from './live-people.js'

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

function searchSnapshot(snapshot, query, liveRuntime) {
  const normalized = query.trim().toLowerCase()
  if (!normalized) return []
  if (liveRuntime) {
    return searchLivePeople(snapshot, query)
  }
  return snapshot.searchResults.filter((person) => {
    const detail = snapshot.peopleById[person.id]
    const haystack = [
      person.name,
      person.organizationName,
      ...person.matchReasons,
      ...(detail?.circleNames ?? []),
      ...((detail?.timeline ?? []).map((entry) => entry.eventName)),
      detail?.notes ?? ''
    ]
    return haystack.some((value) => value.toLowerCase().includes(normalized))
  })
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

  return {
    snapshot,
    recentPeople: snapshot.recentPeople,
    circles: snapshot.circles,
    searchResults: searchSnapshot(snapshot, input.query ?? '', shouldUseLiveRuntime(input.seed)),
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
  const snapshot = await getCompanionSnapshot(input)
  return searchSnapshot(snapshot, input.query, shouldUseLiveRuntime(input.seed))
}
