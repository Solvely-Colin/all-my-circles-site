import test from 'node:test'
import assert from 'node:assert/strict'
import { getCompanionWorkspaceData } from '../../lib/data/people.js'
import { resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'

const liveSession = {
  userId: 'user-live-123',
  email: 'live@example.com',
  continuityUserId: 'continuity-user-456',
  continuityBearerToken: 'continuity-token-abc'
}

function buildWorkspaceSnapshot(overrides = {}) {
  return {
    session: { userId: liveSession.continuityUserId, email: liveSession.email },
    syncPanel: {
      badgeText: 'Needs attention',
      accountLabel: 'live@example.com',
      pendingCount: 1,
      pendingCountLabel: '1 pending',
      lastSyncedLabel: 'Last synced Mar 11, 2026 at 5:00 PM'
    },
    entitlement: {
      tier: 'free',
      source: 'backendAuthenticated',
      contactUsage: { used: 20, limit: 20, remaining: 0 },
      featureGates: {
        followUpReminders: false,
        workspaceExport: false,
        bulkOperations: false
      },
      refresh: {
        fetchedAt: '2026-03-11T22:00:00Z',
        lastSuccessfulAt: '2026-03-11T21:58:00Z',
        staleAfterSeconds: 900,
        isStale: false
      },
      attention: {
        state: 'ok',
        code: null,
        summary: null
      }
    },
    circles: [
      {
        id: 'circle-builders',
        name: 'Builders',
        emoji: '⚒️',
        notes: 'All-contacts workspace coverage.',
        memberCount: 2,
        smartRuleSeedSummary: 'climate • founder'
      }
    ],
    recentPeople: [
      {
        id: 'person-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        lastEncounterSummary: 'Founder Coffee • Atlas Hall',
        circleNames: ['Builders']
      }
    ],
    searchResults: [],
    peopleById: {
      'person-ava': {
        id: 'person-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        roleTitle: 'Founder',
        notes: 'Ava detail context.',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Mar 11, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-ava-1',
            eventName: 'Founder Coffee',
            locationName: 'Atlas Hall',
            notes: 'No summit query reason.',
            occurredAt: 'Mar 11, 2026'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-ava-1',
            kind: 'manualQuickAdd',
            originalFilename: 'ava.vcf',
            remoteAssetID: 'asset-ava-1'
          }
        ]
      },
      'person-zara': {
        id: 'person-zara',
        name: 'Zara Hidden',
        organizationName: 'Quiet Orbit',
        roleTitle: 'Operator',
        notes: 'Climate summit workspace follow-up.',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Mar 10, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-zara-1',
            eventName: 'Summit Debrief',
            locationName: 'Atlas Hall',
            notes: 'Selected-person timeline context.',
            occurredAt: 'Mar 10, 2026'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-zara-1',
            kind: 'manualQuickAdd',
            originalFilename: 'zara-summit.vcf',
            remoteAssetID: 'asset-zara-1'
          }
        ]
      }
    },
    workspace: {
      rows: [
        {
          id: 'person-ava',
          displayName: 'Ava Stone',
          organizationName: 'Continuity Labs',
          sortValue: '2026-03-11T21:00:00Z'
        },
        {
          id: 'person-zara',
          displayName: 'Zara Hidden',
          organizationName: 'Quiet Orbit',
          sortValue: '2026-03-10T21:00:00Z'
        }
      ],
      querySummary: {
        query: 'summit',
        appliedFilters: {
          circleIds: ['circle-builders'],
          eventIds: ['event-summit']
        },
        sort: 'lastEncounterDesc',
        page: 2,
        pageSize: 20,
        totalCount: 22,
        selectedPersonId: 'person-zara'
      },
      pagination: {
        page: 2,
        pageSize: 20,
        totalCount: 22,
        totalPages: 2,
        hasPreviousPage: true,
        hasNextPage: false
      },
      emptyState: null
    },
    ...overrides
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
})

test('people workspace query contract exposes all-contacts rows, query summary, pagination, and selected row identity from one loader result', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceSnapshot()
    }
  })

  const workspace = await getCompanionWorkspaceData({
    session: liveSession,
    seed: 'live-continuity',
    query: 'summit',
    circle: 'circle-builders',
    event: 'event-summit',
    sort: 'lastEncounterDesc',
    page: '2',
    selected: 'person-zara'
  })

  assert.ok(Array.isArray(workspace.workspaceRows), 'S02 loader output must expose workspaceRows for the all-contacts workspace instead of only recentPeople + searchResults.')
  assert.deepEqual(workspace.workspaceRows.map((row) => row.id), ['person-ava', 'person-zara'])
  assert.deepEqual(workspace.querySummary, {
    query: 'summit',
    appliedFilters: {
      circleIds: ['circle-builders'],
      eventIds: ['event-summit']
    },
    sort: 'lastEncounterDesc',
    page: 2,
    pageSize: 20,
    totalCount: 22,
    selectedPersonId: 'person-zara'
  })
  assert.deepEqual(workspace.pagination, {
    page: 2,
    pageSize: 20,
    totalCount: 22,
    totalPages: 2,
    hasPreviousPage: true,
    hasNextPage: false
  })
  assert.equal(workspace.selectedPersonId, 'person-zara')
})

test('people workspace query contract preserves filter-scoped empty diagnostics instead of flattening to recentPeople fallback', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceSnapshot({
        workspace: {
          rows: [],
          querySummary: {
            query: 'absent',
            appliedFilters: {
              circleIds: ['circle-builders'],
              eventIds: ['event-summit']
            },
            sort: 'lastEncounterDesc',
            page: 1,
            pageSize: 20,
            totalCount: 0,
            selectedPersonId: null
          },
          pagination: {
            page: 1,
            pageSize: 20,
            totalCount: 0,
            totalPages: 0,
            hasPreviousPage: false,
            hasNextPage: false
          },
          emptyState: {
            reasonCode: 'workspace.query.no_matches',
            summary: 'No contacts matched the current all-contacts workspace filters.',
            appliedFilters: {
              circleIds: ['circle-builders'],
              eventIds: ['event-summit']
            }
          }
        }
      })
    }
  })

  const workspace = await getCompanionWorkspaceData({
    session: liveSession,
    seed: 'live-continuity',
    query: 'absent',
    circle: 'circle-builders',
    event: 'event-summit'
  })

  assert.deepEqual(workspace.emptyState, {
    reasonCode: 'workspace.query.no_matches',
    summary: 'No contacts matched the current all-contacts workspace filters.',
    appliedFilters: {
      circleIds: ['circle-builders'],
      eventIds: ['event-summit']
    }
  })
})
