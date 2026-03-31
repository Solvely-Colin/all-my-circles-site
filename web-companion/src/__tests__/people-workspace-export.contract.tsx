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

async function loadWorkspaceActionsModule() {
  try {
    return await import('../../lib/data/workspace-actions.js')
  } catch (error) {
    assert.fail(
      `S03 requires web-companion/lib/data/workspace-actions.js so curated CSV export is mapped from a named shared contract instead of dumping raw workspace snapshots. Current load error: ${error?.message ?? error}`
    )
  }
}

function buildWorkspaceExportSnapshot() {
  return {
    session: { userId: liveSession.continuityUserId, email: liveSession.email },
    syncPanel: {
      badgeText: 'Up to date',
      accountLabel: 'live@example.com',
      pendingCount: 0,
      pendingCountLabel: '0 pending',
      lastSyncedLabel: 'Last synced Mar 15, 2026 at 10:20 AM'
    },
    entitlement: {
      tier: 'paid',
      source: 'backendAuthenticated',
      contactUsage: { used: 24, limit: null, remaining: null },
      featureGates: {
        followUpReminders: true,
        workspaceExport: true,
        bulkOperations: true
      },
      refresh: {
        fetchedAt: '2026-03-15T14:20:00Z',
        lastSuccessfulAt: '2026-03-15T14:19:00Z',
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
    recentPeople: [],
    searchResults: [],
    peopleById: {
      'person-morgan': {
        id: 'person-morgan',
        name: 'Morgan Diaz',
        organizationName: 'River Labs',
        roleTitle: 'Community systems builder',
        notes: 'Explicit curated export row one.',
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
        notes: 'Explicit curated export row two.',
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
          matchReasons: [],
          matchedTerms: [],
          sortValue: '2026-03-14T21:00:00Z'
        },
        {
          id: 'person-jordan',
          name: 'Jordan Lee',
          displayName: 'Jordan Lee',
          organizationName: 'Studio North',
          circleNames: ['Builders', 'Climate'],
          lastEncounterSummary: 'Climate Breakfast • Mission Cafe',
          matchReasons: [],
          matchedTerms: [],
          sortValue: '2026-03-13T21:00:00Z'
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
        totalCount: 2,
        selectedPersonId: 'person-jordan'
      },
      pagination: {
        page: 1,
        pageSize: 20,
        totalCount: 2,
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
      }
    }
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
})

test('people workspace curated export contract keeps stable headers and row metadata for the explicit selection only', async () => {
  const workspaceActions = await loadWorkspaceActionsModule()

  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceExportSnapshot()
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

  const exportArtifact = workspaceActions.buildCuratedWorkspaceCsvExport({
    workspace,
    selectedIds: ['person-morgan', 'person-jordan']
  })

  assert.deepEqual(exportArtifact.headers, [
    'Full Name',
    'Organization',
    'Role Title',
    'Circles',
    'Last Encounter Date',
    'Last Encounter Event',
    'Last Encounter Location',
    'Notes'
  ])
  assert.equal(exportArtifact.rowCount, 2)
  assert.equal(exportArtifact.columnCount, 8)
  assert.match(exportArtifact.csv, /Morgan Diaz/)
  assert.match(exportArtifact.csv, /Jordan Lee/)
})

test('people workspace curated export contract names the artifact coherently and excludes internal sync or source fields', async () => {
  const workspaceActions = await loadWorkspaceActionsModule()

  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildWorkspaceExportSnapshot()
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

  const exportArtifact = workspaceActions.buildCuratedWorkspaceCsvExport({
    workspace,
    selectedIds: ['person-morgan', 'person-jordan']
  })

  assert.match(exportArtifact.filename, /^all-my-circles-workspace-export-\d{4}-\d{2}-\d{2}\.csv$/)
  assert.doesNotMatch(exportArtifact.csv, /remoteAssetID|asset-jordan-1|asset-morgan-1|sourceCaptures|syncRecencyLabel|continuity/i)
  assert.doesNotMatch(exportArtifact.csv, /originalFilename|manualQuickAdd/i)
})
