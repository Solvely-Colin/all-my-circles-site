import test from 'node:test'
import assert from 'node:assert/strict'
import { resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'
import { renderPeopleSyncCompanion } from '../support/renderPeopleSyncCompanion.js'

const liveSession = { userId: 'user-live-123', email: 'live@example.com' }

function buildEntitledSnapshot({ tier = 'free', used = 20, limit = 20, attentionCode = null, isStale = false } = {}) {
  return {
    session: liveSession,
    syncPanel: {
      badgeText: attentionCode ? 'Needs attention' : 'Up to date',
      accountLabel: 'live@example.com',
      pendingCount: 0,
      pendingCountLabel: '0 pending',
      lastSyncedLabel: 'Last synced Mar 11, 2026 at 5:00 PM'
    },
    entitlement: {
      tier,
      source: 'backendAuthenticated',
      contactUsage: {
        used,
        limit,
        remaining: tier === 'paid' ? null : Math.max(limit - used, 0)
      },
      featureGates: {
        followUpReminders: tier === 'paid',
        workspaceExport: tier === 'paid',
        bulkOperations: tier === 'paid'
      },
      refresh: {
        fetchedAt: '2026-03-11T22:00:00Z',
        lastSuccessfulAt: '2026-03-11T21:58:00Z',
        staleAfterSeconds: 900,
        isStale
      },
      attention: {
        state: attentionCode ? 'needsAttention' : 'ok',
        code: attentionCode,
        summary: attentionCode ? 'The backend entitlement snapshot is stale and should stay visible to the user.' : null
      }
    },
    circles: [
      {
        id: 'circle-founders',
        name: 'Founders',
        emoji: '🚀',
        notes: 'Existing circles should stay visible while blocked from creating a new contact.',
        memberCount: 1,
        smartRuleSeedSummary: 'climate'
      }
    ],
    recentPeople: [
      {
        id: 'person-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        lastEncounterSummary: 'Founder Session • Atlas Hall',
        circleNames: ['Founders']
      }
    ],
    searchResults: [],
    peopleById: {
      'person-ava': {
        id: 'person-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        roleTitle: 'Founder',
        notes: 'Climate founder and continuity design partner.',
        circleNames: ['Founders'],
        syncRecencyLabel: 'Last synced Mar 11, 2026 at 5:00 PM',
        timeline: [
          {
            id: 'encounter-ava-1',
            eventName: 'Founder Session',
            locationName: 'Atlas Hall',
            notes: 'Climate continuity notes.',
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
      }
    }
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
})

test('people workspace entitlement contract keeps people circles and recall visible while free-at-limit creation is blocked', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildEntitledSnapshot({ tier: 'free', used: 20, limit: 20 })
    }
  })

  const screen = await renderPeopleSyncCompanion({
    session: liveSession,
    seed: 'live-continuity'
  })

  assert.deepEqual(screen.recentPeople.map((person) => person.name), ['Ava Stone'])
  assert.deepEqual(screen.circles.map((circle) => circle.name), ['Founders'])
  assert.deepEqual(screen.searchResults.map((person) => person.name), ['Ava Stone'])
  assert.equal(screen.planPanel.badgeText, 'Free • 20 / 20 contacts')
  assert.equal(screen.planPanel.sourceLabel, 'Backend authenticated')
  assert.equal(screen.blockedCreate.buttonLabel, 'Add contact')
  assert.equal(screen.blockedCreate.reasonCode, 'entitlement.contact_limit.exceeded')
  assert.equal(screen.blockedCreate.disabled, true)
})

test('people workspace entitlement contract keeps existing data visible while stale entitlement diagnostics remain explicit', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildEntitledSnapshot({
        tier: 'free',
        used: 20,
        limit: 20,
        attentionCode: 'entitlement.snapshot.stale',
        isStale: true
      })
    }
  })

  const screen = await renderPeopleSyncCompanion({
    session: liveSession,
    seed: 'live-continuity'
  })

  assert.deepEqual(screen.recentPeople.map((person) => person.name), ['Ava Stone'])
  assert.deepEqual(screen.circles.map((circle) => circle.name), ['Founders'])
  assert.equal(screen.planPanel.attentionCode, 'entitlement.snapshot.stale')
  assert.match(screen.planPanel.refreshLabel, /Last refreshed/)
  assert.equal(screen.planPanel.isStale, true)
})
