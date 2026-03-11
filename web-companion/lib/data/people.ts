export type WebSession = {
  userId: string
  email: string
  continuityUserId?: string
  continuityBearerToken?: string
}

export type SyncBadgeState = 'Local only' | 'Syncing' | 'Up to date' | 'Needs attention'

export type CircleSummary = {
  id: string
  name: string
  emoji: string
  notes: string
  memberCount: number
  smartRuleSeedSummary: string
}

export type PersonSummary = {
  id: string
  name: string
  organizationName: string
  lastEncounterSummary: string
  circleNames: string[]
}

export type PersonDetail = {
  id: string
  name: string
  organizationName: string
  roleTitle: string
  notes: string
  circleNames: string[]
  syncRecencyLabel: string
  timeline: Array<{
    id: string
    eventName: string
    locationName: string
    notes: string
    occurredAt: string
    linkedEventName?: string
    sourceLabel?: string
  }>
  sourceCaptures: Array<{
    id: string
    kind: string
    originalFilename: string
    remoteAssetID?: string
  }>
}

export type SearchResult = {
  id: string
  name: string
  organizationName: string
  matchReasons: string[]
}

export type SyncPanel = {
  badgeText: SyncBadgeState
  accountLabel: string
  pendingCount: number
  pendingCountLabel: string
  lastSyncedLabel: string
  lastFailurePhase?: string
  lastFailureCode?: string
  lastFailureSummary?: string
}

export type CompanionSnapshot = {
  session: WebSession
  recentPeople: PersonSummary[]
  circles: CircleSummary[]
  searchResults: SearchResult[]
  peopleById: Record<string, PersonDetail>
  syncPanel: SyncPanel
}

import { getLiveCompanionSnapshot, searchLivePeople } from './live-people'

const seeds: Record<string, CompanionSnapshot> = {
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
    circles: [
      {
        id: 'circle-builders',
        name: 'Builders',
        emoji: '⚒️',
        notes: 'People building founder communities',
        memberCount: 2,
        smartRuleSeedSummary: 'community, founders'
      },
      {
        id: 'circle-climate',
        name: 'Climate',
        emoji: '🌱',
        notes: 'Climate operators and investors',
        memberCount: 1,
        smartRuleSeedSummary: 'climate'
      }
    ],
    recentPeople: [
      {
        id: 'person-morgan',
        name: 'Morgan Diaz',
        organizationName: 'River Labs',
        lastEncounterSummary: 'Founder Dinner • Pier 48',
        circleNames: ['Builders']
      },
      {
        id: 'person-jordan',
        name: 'Jordan Lee',
        organizationName: 'Studio North',
        lastEncounterSummary: 'Climate Breakfast • Mission Cafe',
        circleNames: ['Builders', 'Climate']
      }
    ],
    searchResults: [
      {
        id: 'person-jordan',
        name: 'Jordan Lee',
        organizationName: 'Studio North',
        matchReasons: ['Circle', 'Event', 'Notes']
      }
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
          {
            id: 'encounter-morgan-founder-dinner',
            eventName: 'Founder Dinner',
            locationName: 'Pier 48',
            notes: 'Founder dinner introduction',
            occurredAt: 'Jan 10, 2024',
            linkedEventName: 'Founder Dinner',
            sourceLabel: 'recall-morgan'
          },
          {
            id: 'encounter-morgan-coffee',
            eventName: 'Coffee Follow-up',
            locationName: 'Mission Cafe',
            notes: 'Partnership conversation',
            occurredAt: 'Jan 3, 2024',
            sourceLabel: 'recall-morgan'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-morgan',
            kind: 'manualQuickAdd',
            originalFilename: 'recall-morgan'
          }
        ]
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
          {
            id: 'encounter-jordan-founder-dinner',
            eventName: 'Founder Dinner',
            locationName: 'Pier 48',
            notes: 'Climate salon follow-up',
            occurredAt: 'Jan 5, 2024',
            linkedEventName: 'Founder Dinner',
            sourceLabel: 'recall-jordan'
          },
          {
            id: 'encounter-jordan-breakfast',
            eventName: 'Climate Breakfast',
            locationName: 'Mission Cafe',
            notes: 'Community climate planning',
            occurredAt: 'Jan 11, 2024',
            sourceLabel: 'recall-jordan'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-jordan',
            kind: 'manualQuickAdd',
            originalFilename: 'recall-jordan',
            remoteAssetID: 'asset-jordan-001'
          }
        ]
      }
    }
  }
}

function requireSeed(seed: string): CompanionSnapshot {
  const snapshot = seeds[seed]
  if (!snapshot) {
    throw new Error(`Unknown companion seed '${seed}'`)
  }
  return snapshot
}

function shouldUseLiveRuntime(seed: string) {
  return seed === 'live-continuity' || process.env.AMC_WEB_CONTINUITY_RUNTIME === 'live'
}

async function getCompanionSnapshot(input: { session: WebSession; seed: string }) {
  if (shouldUseLiveRuntime(input.seed)) {
    return getLiveCompanionSnapshot({ session: input.session })
  }
  return getCompanionSnapshotForSeed(input)
}

export async function getCompanionSnapshotForSeed(input: { session: WebSession; seed: string }) {
  const snapshot = requireSeed(input.seed)
  if (snapshot.session.userId !== input.session.userId) {
    throw new Error(`Seed '${input.seed}' does not belong to session user '${input.session.userId}'`)
  }
  return snapshot
}

export async function getRecentPeople(input: { session: WebSession; seed: string }) {
  return (await getCompanionSnapshot(input)).recentPeople
}

export async function getCircles(input: { session: WebSession; seed: string }) {
  return (await getCompanionSnapshot(input)).circles
}

export async function searchPeople(input: { session: WebSession; seed: string; query: string }) {
  const normalized = input.query.trim().toLowerCase()
  const snapshot = await getCompanionSnapshot(input)
  if (!normalized) {
    return []
  }
  if (shouldUseLiveRuntime(input.seed)) {
    return searchLivePeople(snapshot, input.query)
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

export async function getPersonDetail(input: { session: WebSession; seed: string; id: string }) {
  const snapshot = await getCompanionSnapshot(input)
  const person = snapshot.peopleById[input.id]
  if (!person) {
    throw new Error(`Person '${input.id}' not found for seed '${input.seed}'`)
  }
  return person
}

export async function getSyncPanel(input: { session: WebSession; seed: string }) {
  return (await getCompanionSnapshot(input)).syncPanel
}
