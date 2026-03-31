import test from 'node:test'
import assert from 'node:assert/strict'
import { getCompanionWorkspaceData } from '../../lib/data/people.js'
import { renderPeoplePage } from '../../app/(app)/people/page.js'
import { renderCirclesPage } from '../../app/(app)/circles/page.js'
import { renderPeopleDocument, renderCirclesDocument } from '../../server.mjs'
import { renderPeopleSyncCompanion } from '../support/renderPeopleSyncCompanion.js'
import { resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'

const liveSession = {
  userId: 'user-live-123',
  email: 'live@example.com',
  continuityUserId: 'continuity-user-456',
  continuityBearerToken: 'continuity-token-abc'
}

function buildWorkspaceActionSnapshot({ tier = 'paid', attentionCode = null, isStale = false } = {}) {
  const needsAttention = Boolean(attentionCode)
  const isPaid = tier === 'paid'

  return {
    session: { userId: liveSession.continuityUserId, email: liveSession.email },
    syncPanel: {
      badgeText: needsAttention ? 'Needs attention' : 'Up to date',
      accountLabel: 'live@example.com',
      pendingCount: needsAttention ? 1 : 0,
      pendingCountLabel: needsAttention ? '1 pending' : '0 pending',
      lastSyncedLabel: 'Last synced Mar 15, 2026 at 10:20 AM'
    },
    entitlement: {
      tier,
      source: 'backendAuthenticated',
      contactUsage: { used: isPaid ? 24 : 20, limit: isPaid ? null : 20, remaining: isPaid ? null : 0 },
      featureGates: {
        followUpReminders: isPaid,
        workspaceExport: isPaid,
        bulkOperations: isPaid
      },
      refresh: {
        fetchedAt: '2026-03-15T14:20:00Z',
        lastSuccessfulAt: '2026-03-15T14:19:00Z',
        staleAfterSeconds: 900,
        isStale
      },
      attention: {
        state: needsAttention ? 'needsAttention' : 'ok',
        code: attentionCode,
        summary: needsAttention ? 'Entitlement snapshot needs attention before premium workspace actions can proceed.' : null
      }
    },
    circles: [
      {
        id: 'circle-builders',
        name: 'Builders',
        emoji: '⚒️',
        notes: 'Founders and operators shaping the workspace contract.',
        memberCount: 3,
        smartRuleSeedSummary: 'community • founder'
      },
      {
        id: 'circle-climate',
        name: 'Climate',
        emoji: '🌱',
        notes: 'People working on climate communities.',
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
      }
    ],
    searchResults: [],
    peopleById: {
      'person-morgan': {
        id: 'person-morgan',
        name: 'Morgan Diaz',
        organizationName: 'River Labs',
        roleTitle: 'Community systems builder',
        notes: 'Bulk selected for explicit circle membership action coverage.',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Mar 15, 2026 at 10:20 AM',
        timeline: [
          {
            id: 'encounter-morgan-1',
            eventName: 'Founder Dinner',
            locationName: 'Pier 48',
            notes: 'Discussed premium workspace actions.',
            occurredAt: 'Mar 14, 2026'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-morgan-1',
            kind: 'manualQuickAdd',
            originalFilename: 'morgan.vcf',
            remoteAssetID: 'asset-morgan-1'
          }
        ]
      },
      'person-jordan': {
        id: 'person-jordan',
        name: 'Jordan Lee',
        organizationName: 'Studio North',
        roleTitle: 'Operator',
        notes: 'Already belongs to Climate so skipped counts stay meaningful.',
        circleNames: ['Builders', 'Climate'],
        syncRecencyLabel: 'Last synced Mar 15, 2026 at 10:18 AM',
        timeline: [
          {
            id: 'encounter-jordan-1',
            eventName: 'Climate Breakfast',
            locationName: 'Mission Cafe',
            notes: 'Selected detail state should stay separate from multi-select state.',
            occurredAt: 'Mar 13, 2026'
          }
        ],
        sourceCaptures: [
          {
            id: 'capture-jordan-1',
            kind: 'manualQuickAdd',
            originalFilename: 'jordan.vcf',
            remoteAssetID: 'asset-jordan-1'
          }
        ]
      },
      'person-ava': {
        id: 'person-ava',
        name: 'Ava Stone',
        organizationName: 'Continuity Labs',
        roleTitle: 'Founder',
        notes: 'Visible in the workspace but intentionally not part of the explicit bulk selection.',
        circleNames: ['Builders'],
        syncRecencyLabel: 'Last synced Mar 15, 2026 at 10:17 AM',
        timeline: [
          {
            id: 'encounter-ava-1',
            eventName: 'Summit Debrief',
            locationName: 'Atlas Hall',
            notes: 'Should remain untouched by explicit bulk edits.',
            occurredAt: 'Mar 12, 2026'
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
    },
    workspace: {
      rows: [
        {
          id: 'person-morgan',
          name: 'Morgan Diaz',
          displayName: 'Morgan Diaz',
          organizationName: 'River Labs',
          circleNames: ['Builders'],
          lastEncounterSummary: 'Founder Dinner • Pier 48',
          matchReasons: ['Profile'],
          matchedTerms: ['builders'],
          sortValue: '2026-03-14T21:00:00Z'
        },
        {
          id: 'person-jordan',
          name: 'Jordan Lee',
          displayName: 'Jordan Lee',
          organizationName: 'Studio North',
          circleNames: ['Builders', 'Climate'],
          lastEncounterSummary: 'Climate Breakfast • Mission Cafe',
          matchReasons: ['Event', 'Circle'],
          matchedTerms: ['builders'],
          sortValue: '2026-03-13T21:00:00Z'
        },
        {
          id: 'person-ava',
          name: 'Ava Stone',
          displayName: 'Ava Stone',
          organizationName: 'Continuity Labs',
          circleNames: ['Builders'],
          lastEncounterSummary: 'Summit Debrief • Atlas Hall',
          matchReasons: [],
          matchedTerms: [],
          sortValue: '2026-03-12T21:00:00Z'
        }
      ],
      querySummary: {
        query: 'builders',
        appliedFilters: {
          circleIds: ['circle-builders'],
          eventIds: []
        },
        sort: 'lastEncounterDesc',
        page: 1,
        pageSize: 20,
        totalCount: 3,
        selectedPersonId: 'person-jordan'
      },
      pagination: {
        page: 1,
        pageSize: 20,
        totalCount: 3,
        totalPages: 1,
        hasPreviousPage: false,
        hasNextPage: false
      },
      emptyState: null,
      selectedPersonId: 'person-jordan',
      selectedPersonTimeline: [
        {
          id: 'encounter-jordan-1',
          eventName: 'Climate Breakfast',
          locationName: 'Mission Cafe',
          notes: 'Selected detail state should stay separate from multi-select state.',
          occurredAt: 'Mar 13, 2026'
        }
      ],
      selectedPersonContinuity: {
        sourceCaptures: [
          {
            id: 'capture-jordan-1',
            originalFilename: 'jordan.vcf',
            kind: 'manualQuickAdd'
          }
        ]
      },
      selection: {
        mode: 'explicit',
        selectedIds: ['person-morgan', 'person-jordan'],
        selectedCount: 2
      },
      actionResult: {
        operation: 'add',
        circleId: 'circle-climate',
        updatedCount: 1,
        skippedCount: 1
      }
    }
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
})

test('people workspace loader contract exposes premium action descriptors and explicit multi-select state from the shared seam', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceActionSnapshot({ tier: 'paid' })
    }
  })

  const workspace = await getCompanionWorkspaceData({
    session: liveSession,
    seed: 'live-continuity',
    query: 'builders',
    circle: 'circle-builders',
    selected: 'person-jordan',
    selection: 'person-morgan,person-jordan'
  })

  assert.deepEqual(workspace.workspaceSelection, {
    mode: 'explicit',
    selectedIds: ['person-morgan', 'person-jordan'],
    selectedCount: 2
  })
  assert.deepEqual(workspace.workspaceActions, {
    bulkEdit: {
      enabled: true,
      reasonCode: null,
      message: 'Add or remove a circle for the explicit selected contacts only.',
      upgradeLabel: null,
      selectionMode: 'explicit'
    },
    exportCsv: {
      enabled: true,
      reasonCode: null,
      message: 'Download a curated CSV for the explicit selected contacts only.',
      upgradeLabel: null,
      selectionMode: 'explicit'
    }
  })
  assert.deepEqual(workspace.workspaceActionResult, {
    operation: 'add',
    circleId: 'circle-climate',
    updatedCount: 1,
    skippedCount: 1
  })
})

test('people workspace action contract keeps upgrade and attention blocking reasons explicit instead of label-only controls', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceActionSnapshot({
        tier: 'free',
        attentionCode: 'entitlement.snapshot.stale',
        isStale: true
      })
    }
  })

  const screen = await renderPeopleSyncCompanion({
    session: liveSession,
    seed: 'live-continuity'
  })

  assert.deepEqual(screen.workspaceActions, {
    bulkEdit: {
      enabled: false,
      reasonCode: 'entitlement.feature.bulk_operations.upgrade_required',
      message: 'Bulk circle edits require the paid workspace plan.',
      upgradeLabel: 'Upgrade to bulk edit',
      selectionMode: 'explicit'
    },
    exportCsv: {
      enabled: false,
      reasonCode: 'entitlement.feature.workspace_export.upgrade_required',
      message: 'Curated CSV export requires the paid workspace plan.',
      upgradeLabel: 'Upgrade to export',
      selectionMode: 'explicit'
    },
    attention: {
      enabled: false,
      reasonCode: 'entitlement.snapshot.attention_required',
      message: 'Resolve entitlement attention before premium workspace actions can continue.',
      upgradeLabel: null,
      selectionMode: 'explicit'
    }
  })
})

test('people and circles workspace routes render stable selection and action-result hooks on the shipped HTML surface', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceActionSnapshot({ tier: 'paid' })
    }
  })

  const peoplePage = await renderPeoplePage({
    session: liveSession,
    seed: 'live-continuity',
    query: 'builders',
    circle: 'circle-builders',
    selected: 'person-jordan',
    selection: 'person-morgan,person-jordan'
  })
  const circlesPage = await renderCirclesPage({
    session: liveSession,
    seed: 'live-continuity',
    query: 'builders',
    circle: 'circle-builders',
    selected: 'person-jordan',
    selection: 'person-morgan,person-jordan'
  })

  assert.equal(peoplePage.route.selection, 'person-morgan,person-jordan')
  assert.equal(circlesPage.route.selection, 'person-morgan,person-jordan')

  const peopleHTML = await renderPeopleDocument({
    session: liveSession,
    seed: 'live-continuity',
    routeInput: {
      query: 'builders',
      circle: 'circle-builders',
      selected: 'person-jordan',
      selection: 'person-morgan,person-jordan'
    }
  })
  const circlesHTML = await renderCirclesDocument({
    session: liveSession,
    seed: 'live-continuity',
    routeInput: {
      query: 'builders',
      circle: 'circle-builders',
      selected: 'person-jordan',
      selection: 'person-morgan,person-jordan'
    }
  })

  assert.match(peopleHTML, /data-testid="workspaceSelectionPanel"/)
  assert.match(peopleHTML, /data-selected-ids="person-morgan,person-jordan"/)
  assert.match(peopleHTML, /data-selected-count="2"/)
  assert.match(peopleHTML, /data-testid="workspaceActionsPanel"/)
  assert.match(peopleHTML, /Bulk edit circles/)
  assert.match(peopleHTML, /Export curated CSV/)
  assert.match(peopleHTML, /data-testid="workspaceActionResult"/)
  assert.match(peopleHTML, /data-updated-count="1"/)
  assert.match(peopleHTML, /data-skipped-count="1"/)

  assert.match(circlesHTML, /data-testid="workspaceSelectionPanel"/)
  assert.match(circlesHTML, /data-testid="workspaceActionsPanel"/)
  assert.match(circlesHTML, /data-testid="workspaceActionResult"/)
})
