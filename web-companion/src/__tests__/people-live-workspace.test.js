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

function buildLiveWorkspaceSnapshot(overrides = {}) {
  return {
    session: { userId: liveSession.continuityUserId, email: liveSession.email },
    syncPanel: {
      badgeText: 'Up to date',
      accountLabel: 'live@example.com',
      pendingCount: 0,
      pendingCountLabel: '0 pending',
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
        notes: 'People shaping the workspace contract.',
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
        notes: 'Founder coffee follow-up.',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Mar 11, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-ava-1',
            eventName: 'Founder Coffee',
            locationName: 'Atlas Hall',
            notes: 'No summit context here.',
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
        syncRecencyLabel: 'Last synced Mar 11, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-zara-1',
            eventName: 'Summit Debrief',
            locationName: 'Atlas Hall',
            notes: 'Discussed the all-contacts workspace timeline.',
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
        { id: 'person-ava', name: 'Ava Stone', organizationName: 'Continuity Labs' },
        { id: 'person-zara', name: 'Zara Hidden', organizationName: 'Quiet Orbit' }
      ],
      querySummary: {
        query: 'summit',
        appliedFilters: {
          circleIds: ['circle-builders'],
          eventIds: ['event-summit']
        },
        sort: 'lastEncounterDesc',
        page: 1,
        pageSize: 20,
        totalCount: 2,
        selectedPersonId: 'person-zara'
      }
    },
    ...overrides
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
  delete process.env.AMC_WEB_CONTINUITY_RUNTIME
  delete process.env.AMC_WEB_CONTINUITY_URL
  delete globalThis.fetch
})

test('people live workspace uses the continuity auth seam instead of bearer-userId fallback', async () => {
  let seenRequest = null
  process.env.AMC_WEB_CONTINUITY_RUNTIME = 'live'
  process.env.AMC_WEB_CONTINUITY_URL = 'https://example.com/live-workspace'

  globalThis.fetch = async (url, init) => {
    seenRequest = { url, init }
    return new Response(JSON.stringify(buildLiveWorkspaceSnapshot()), {
      status: 200,
      headers: { 'content-type': 'application/json' }
    })
  }

  await getCompanionWorkspaceData({ session: liveSession, seed: 'seed-does-not-matter', query: 'summit' })

  assert.equal(seenRequest.url, 'https://example.com/live-workspace')
  assert.equal(seenRequest.init.cache, 'no-store')
  assert.equal(
    seenRequest.init.headers.authorization,
    'Bearer continuity-token-abc',
    'S02 live workspace reads must authenticate with the continuity bearer token rather than falling back to `Bearer userId`.'
  )
  assert.equal(
    seenRequest.init.headers['x-amc-user-id'],
    'continuity-user-456',
    'S02 live workspace reads must identify the continuity user rather than the base session user id.'
  )
})

test('people live workspace rejects incomplete all-contacts payloads with structured diagnostics', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      const snapshot = buildLiveWorkspaceSnapshot()
      delete snapshot.workspace
      return snapshot
    }
  })

  await assert.rejects(
    () => getCompanionWorkspaceData({ session: liveSession, seed: 'live-continuity', query: 'summit' }),
    (error) => {
      assert.equal(error.code, 'sync.live.invalid_payload')
      assert.match(error.message, /all-contacts workspace/i)
      return true
    },
    'S02 live workspace reads must fail loudly when the hosted payload omits the all-contacts workspace contract instead of silently accepting a recentPeople shell.'
  )
})

test('people live workspace search does not collapse to recentPeople filtering', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildLiveWorkspaceSnapshot()
    }
  })

  const workspace = await getCompanionWorkspaceData({
    session: liveSession,
    seed: 'live-continuity',
    query: 'summit'
  })

  assert.deepEqual(
    workspace.searchResults.map((person) => person.name),
    ['Zara Hidden'],
    'S02 live workspace search must query all synchronized contacts instead of only filtering the recentPeople subset.'
  )
})
