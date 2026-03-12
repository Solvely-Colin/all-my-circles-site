import test from 'node:test'
import assert from 'node:assert/strict'
import { getSyncPanel } from '../../lib/data/people.js'
import { requireSession } from '../../lib/auth/session.js'
import { LivePeopleDataError, resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'
import { renderPeopleSyncCompanion } from '../support/renderPeopleSyncCompanion.js'

const liveSession = { userId: 'user-live-123', email: 'live@example.com' }

function buildLiveSnapshot() {
  return {
    session: liveSession,
    syncPanel: {
      badgeText: 'Up to date',
      accountLabel: 'live@example.com',
      pendingCount: 0,
      pendingCountLabel: '0 pending',
      lastSyncedLabel: 'Last synced Mar 11, 2026 at 5:00 PM'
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
        notes: 'Synced from hosted continuity runtime.',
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
    }
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
  delete process.env.AMC_WEB_CONTINUITY_RUNTIME
  delete process.env.AMC_WEB_CONTINUITY_URL
})

test('people live continuity renders the hosted runtime path instead of seeded companion fixtures', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot({ session }) {
      assert.equal(session.userId, 'user-live-123')
      return buildLiveSnapshot()
    }
  })

  const screen = await renderPeopleSyncCompanion({
    session: liveSession,
    seed: 'live-continuity'
  })

  assert.equal(screen.shell.productName, 'All My Circles')
  assert.equal(screen.shell.themeTone, 'bento')
  assert.deepEqual(screen.circles.map((circle) => circle.name), ['Founders'])
  assert.equal(screen.syncBadge.text, 'Up to date')

  const person = await screen.openPerson('Ava Stone')
  assert.equal(person.detailPanels.identity.title, 'Relationship memory')
  assert.equal(person.detailPanels.timeline.title, 'Encounter history')
  assert.equal(person.detailPanels.continuity.title, 'Continuity')
  assert.equal(person.detail.organizationName, 'Continuity Labs')
  assert.equal(person.detail.timeline[0]?.eventName, 'Founder Session')
})

test('people live continuity reports structured auth and continuity errors when the hosted path is unavailable', async () => {
  assert.throws(
    () => requireSession({ userId: '', email: '' }),
    (error) => {
      assert.equal(error.code, 'auth.session.missing')
      assert.equal(error.status, 401)
      return true
    },
    'Missing session should surface the existing structured auth error before any live continuity read.'
  )

  await assert.rejects(
    () => getSyncPanel({ session: liveSession, seed: 'live-continuity' }),
    (error) => {
      assert.equal(error.code, 'sync.live.config_missing')
      assert.equal(error.status, 503)
      assert.match(error.message, /AMC_WEB_CONTINUITY_URL/)
      return true
    },
    'Live continuity runtime selection should expose a structured config error when the hosted endpoint is unavailable.'
  )

  setLivePeopleRuntime({
    async fetchSnapshot() {
      throw new LivePeopleDataError({
        code: 'sync.live.continuity_unavailable',
        status: 503,
        message: 'Hosted continuity is unavailable for the authenticated session.'
      })
    }
  })

  await assert.rejects(
    () => getSyncPanel({ session: liveSession, seed: 'live-continuity' }),
    (error) => {
      assert.equal(error.code, 'sync.live.continuity_unavailable')
      assert.equal(error.status, 503)
      assert.equal(error.message, 'Hosted continuity is unavailable for the authenticated session.')
      return true
    },
    'Hosted runtime failures should remain explicit instead of silently falling back to an empty seeded state.'
  )
})
