import test from 'node:test'
import assert from 'node:assert/strict'
import { renderPeoplePage } from '../../app/(app)/people/page.js'
import { renderCirclesPage } from '../../app/(app)/circles/page.js'
import { renderPersonDetailPage } from '../../app/(app)/people/[id]/page.js'
import { renderPeopleDocument, renderCirclesDocument } from '../../server.mjs'
import { resetLivePeopleRuntime, setLivePeopleRuntime } from '../../lib/data/live-people.js'

const liveSession = {
  userId: 'user-live-123',
  email: 'live@example.com',
  continuityUserId: 'continuity-user-456',
  continuityBearerToken: 'continuity-token-abc'
}

function buildTimelineWorkspaceSnapshot(overrides = {}) {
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
        notes: 'All-contacts workspace grouping.',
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
            notes: 'No selected timeline context here.',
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
            notes: 'Discussed selected-person workspace timeline context.',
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
          name: 'Ava Stone',
          displayName: 'Ava Stone',
          organizationName: 'Continuity Labs',
          circleNames: ['Builders'],
          lastEncounterSummary: 'Founder Coffee • Atlas Hall',
          matchReasons: [],
          matchedTerms: [],
          sortValue: '2026-03-11T21:00:00Z'
        },
        {
          id: 'person-zara',
          name: 'Zara Hidden',
          displayName: 'Zara Hidden',
          organizationName: 'Quiet Orbit',
          circleNames: ['Builders'],
          lastEncounterSummary: 'Summit Debrief • Atlas Hall',
          matchReasons: ['Event', 'Profile'],
          matchedTerms: ['summit'],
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
      emptyState: null,
      selectedPersonId: 'person-zara',
      selectedPersonTimeline: [
        {
          id: 'encounter-zara-1',
          eventName: 'Summit Debrief',
          locationName: 'Atlas Hall',
          occurredAt: 'Mar 10, 2026'
        }
      ],
      selectedPersonContinuity: {
        sourceCaptures: [
          {
            id: 'capture-zara-1',
            originalFilename: 'zara-summit.vcf',
            kind: 'manualQuickAdd'
          }
        ]
      }
    },
    ...overrides
  }
}

test.afterEach(() => {
  resetLivePeopleRuntime()
})

test('people workspace timeline contract fixture still exposes the selected person detail seam', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildTimelineWorkspaceSnapshot()
    }
  })

  const page = await renderPersonDetailPage({
    session: liveSession,
    seed: 'live-continuity',
    id: 'person-zara'
  })

  assert.equal(page.detail.timeline[0]?.eventName, 'Summit Debrief')
  assert.equal(page.detail.sourceCaptures[0]?.originalFilename, 'zara-summit.vcf')
})

test('people workspace route wiring preserves S01 plan diagnostics while forwarding all workspace query params to the shared loader', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildTimelineWorkspaceSnapshot()
    }
  })

  const page = await renderPeoplePage({
    session: liveSession,
    seed: 'live-continuity',
    query: 'summit',
    circle: 'circle-builders',
    event: 'event-summit',
    sort: 'lastEncounterDesc',
    page: '2',
    selected: 'person-zara'
  })

  assert.equal(page.planPanel.badgeText, 'Free • 20 / 20 contacts')
  assert.equal(page.blockedCreate.reasonCode, 'entitlement.contact_limit.exceeded')
  assert.equal(page.route.q, 'summit')
  assert.equal(page.route.circle, 'circle-builders')
  assert.equal(page.route.event, 'event-summit')
  assert.equal(page.route.sort, 'lastEncounterDesc')
  assert.equal(page.route.page, '2')
  assert.equal(page.route.selected, 'person-zara')
  assert.ok(Array.isArray(page.workspaceRows), 'S02 people workspace render must expose all-contacts workspace rows instead of only recentPeople/searchResults.')
  assert.equal(page.selectedPersonId, 'person-zara')
  assert.equal(page.selectedPersonTimeline[0]?.eventName, 'Summit Debrief')
  assert.equal(page.selectedPersonContinuity.sourceCaptures[0]?.originalFilename, 'zara-summit.vcf')
})

test('people workspace render contract exposes all-contacts query state, workspace rows, and selected-person timeline hooks in the runnable HTML', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildTimelineWorkspaceSnapshot()
    }
  })

  const html = await renderPeopleDocument({
    session: liveSession,
    seed: 'live-continuity',
    routeInput: {
      query: 'summit',
      circle: 'circle-builders',
      event: 'event-summit',
      sort: 'lastEncounterDesc',
      page: '2',
      selected: 'person-zara'
    }
  })

  assert.match(html, /data-testid="workspaceQuerySummary"/)
  assert.match(html, /data-query="summit"/)
  assert.match(html, /data-circle-ids="circle-builders"/)
  assert.match(html, /data-event-ids="event-summit"/)
  assert.match(html, /data-selected-person-id="person-zara"/)
  assert.match(html, /data-testid="workspaceRow-person-zara"/)
  assert.match(html, /Zara Hidden/)
  assert.match(html, /data-testid="workspacePagination"/)
  assert.match(html, /data-testid="selectedPersonPanel" data-person-id="person-zara"/)
  assert.match(html, /data-testid="selectedPersonTimelineEntry-encounter-zara-1"/)
  assert.match(html, /zara-summit\.vcf/)
  assert.match(html, /data-testid="planPanel"/)
  assert.match(html, /data-testid="blockedCreatePanel"/)
})

test('circles workspace timeline contract reuses the same selected-person timeline and continuity projection in the runnable HTML', async () => {
  setLivePeopleRuntime({
    async fetchSnapshot() {
      return buildTimelineWorkspaceSnapshot()
    }
  })

  const page = await renderCirclesPage({
    session: liveSession,
    seed: 'live-continuity',
    selected: 'person-zara'
  })

  assert.equal(page.planPanel.badgeText, 'Free • 20 / 20 contacts')
  assert.ok(Array.isArray(page.workspaceRows), 'S02 circles workspace render must come from the same all-contacts workspace projection.')
  assert.equal(page.selectedPersonId, 'person-zara')
  assert.equal(page.selectedPersonTimeline[0]?.eventName, 'Summit Debrief')

  const html = await renderCirclesDocument({
    session: liveSession,
    seed: 'live-continuity',
    routeInput: {
      query: 'summit',
      circle: 'circle-builders',
      event: 'event-summit',
      selected: 'person-zara'
    }
  })

  assert.match(html, /data-surface="circles"/)
  assert.match(html, /data-testid="workspaceCircleSummary-circle-builders"/)
  assert.match(html, /data-testid="workspaceRow-person-zara"/)
  assert.match(html, /data-testid="selectedPersonPanel" data-person-id="person-zara"/)
  assert.match(html, /data-testid="selectedPersonTimelineEntry-encounter-zara-1"/)
  assert.match(html, /data-testid="featureGatesPanel"/)
})
