import test from 'node:test'
import assert from 'node:assert/strict'
import { getSyncPanel } from '../../lib/data/people.js'
import { LivePeopleDataError, resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'

const liveSession = { userId: 'user-live-123', email: 'live@example.com' }

function buildLiveSnapshot(overrides = {}) {
  return {
    session: liveSession,
    syncPanel: {
      badgeText: 'Needs attention',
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
        id: 'circle-live-founders',
        name: 'Founders',
        emoji: '🚀',
        notes: 'Live backend continuity coverage for S01 people and circles.',
        memberCount: 1,
        smartRuleSeedSummary: 'S01 live people + circles only'
      }
    ],
    recentPeople: [
      {
        id: 'person-live-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        lastEncounterSummary: 'Founder Session • Atlas Hall',
        circleNames: ['Founders']
      }
    ],
    searchResults: [],
    peopleById: {
      'person-live-ava': {
        id: 'person-live-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        roleTitle: 'Founder',
        notes: 'Climate-focused continuity contract coverage.',
        circleNames: ['Founders'],
        syncRecencyLabel: 'Last synced Mar 11, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-live-1',
            eventName: 'Founder Session',
            locationName: 'Atlas Hall',
            notes: 'Discussed hosted sync continuity.',
            occurredAt: 'Mar 11, 2026'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-live-1',
            kind: 'manualQuickAdd',
            originalFilename: 'ava-stone.vcf',
            remoteAssetID: 'asset-live-ava-1'
          }
        ]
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

test('people entitlement continuity rejects live snapshots that omit entitlement payloads', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      const snapshot = buildLiveSnapshot()
      delete snapshot.entitlement
      return snapshot
    }
  })

  await assert.rejects(
    () => getSyncPanel({ session: liveSession, seed: 'live-continuity' }),
    (error) => {
      assert.equal(error.code, 'sync.live.invalid_payload')
      assert.match(error.message, /entitlement/i)
      return true
    },
    'S01 web reads must fail explicitly when entitlement data is missing instead of silently defaulting to a plan-less snapshot.'
  )
})

test('people entitlement continuity keeps request-fresh backend reads for entitlement snapshots', async () => {
  let seenRequest = null
  process.env.AMC_WEB_CONTINUITY_RUNTIME = 'live'
  process.env.AMC_WEB_CONTINUITY_URL = 'https://example.com/live-people'

  globalThis.fetch = async (url, init) => {
    seenRequest = { url, init }
    return new Response(JSON.stringify(buildLiveSnapshot()), {
      status: 200,
      headers: { 'content-type': 'application/json' }
    })
  }

  const panel = await getSyncPanel({ session: liveSession, seed: 'seed-does-not-matter' })

  assert.equal(panel.badgeText, 'Needs attention')
  assert.equal(seenRequest.url, 'https://example.com/live-people')
  assert.equal(seenRequest.init.cache, 'no-store')
  assert.equal(seenRequest.init.headers['x-amc-user-id'], 'user-live-123')
})

test('people entitlement continuity preserves structured backend-unavailable diagnostics', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      throw new LivePeopleDataError({
        code: 'sync.live.continuity_unavailable',
        status: 503,
        message: 'Hosted entitlement snapshot is unavailable for the authenticated session.'
      })
    }
  })

  await assert.rejects(
    () => getSyncPanel({ session: liveSession, seed: 'live-continuity' }),
    (error) => {
      assert.equal(error.code, 'sync.live.continuity_unavailable')
      assert.equal(error.status, 503)
      assert.match(error.message, /entitlement snapshot is unavailable/i)
      return true
    }
  )
})
