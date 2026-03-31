import test from 'node:test'
import assert from 'node:assert/strict'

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
      `S03 requires web-companion/lib/data/workspace-actions.js so live bulk/export actions can reuse continuity auth, carry explicit selection/query state, and fail with structured diagnostics. Current load error: ${error?.message ?? error}`
    )
  }
}

test.afterEach(() => {
  delete process.env.AMC_WEB_CONTINUITY_URL
  delete globalThis.fetch
})

test('people live workspace bulk edit reuses continuity auth and forwards explicit target plus query state', async () => {
  const workspaceActions = await loadWorkspaceActionsModule()
  let seenRequest = null

  process.env.AMC_WEB_CONTINUITY_URL = 'https://example.com/live'
  globalThis.fetch = async (url, init) => {
    seenRequest = { url, init }
    return new Response(JSON.stringify({
      updatedCount: 1,
      skippedCount: 1,
      circleId: 'circle-climate',
      operation: 'add'
    }), {
      status: 200,
      headers: { 'content-type': 'application/json' }
    })
  }

  const result = await workspaceActions.performLiveWorkspaceBulkEdit({
    session: liveSession,
    selectedIds: ['person-morgan', 'person-jordan'],
    queryState: {
      query: 'builders',
      circleIds: ['circle-builders'],
      eventIds: [],
      sort: 'lastEncounterDesc',
      page: 1,
      selectedPersonId: 'person-jordan'
    },
    action: {
      operation: 'add',
      circleId: 'circle-climate'
    }
  })

  assert.equal(seenRequest.url, 'https://example.com/live/workspace/actions/bulk-circle-membership')
  assert.equal(seenRequest.init.method, 'POST')
  assert.equal(seenRequest.init.headers.authorization, 'Bearer continuity-token-abc')
  assert.equal(seenRequest.init.headers['x-amc-user-id'], 'continuity-user-456')
  assert.deepEqual(JSON.parse(seenRequest.init.body), {
    selectedIds: ['person-morgan', 'person-jordan'],
    queryState: {
      query: 'builders',
      circleIds: ['circle-builders'],
      eventIds: [],
      sort: 'lastEncounterDesc',
      page: 1,
      selectedPersonId: 'person-jordan'
    },
    action: {
      operation: 'add',
      circleId: 'circle-climate'
    }
  })
  assert.deepEqual(result, {
    updatedCount: 1,
    skippedCount: 1,
    circleId: 'circle-climate',
    operation: 'add'
  })
})

test('people live workspace bulk edit fails with a structured unavailable diagnostic when the seam is missing', async () => {
  const workspaceActions = await loadWorkspaceActionsModule()

  process.env.AMC_WEB_CONTINUITY_URL = 'https://example.com/live'
  globalThis.fetch = async () => new Response(JSON.stringify({
    code: 'workspace.action.unavailable',
    message: 'Live workspace action contract is unavailable for this account.'
  }), {
    status: 501,
    headers: { 'content-type': 'application/json' }
  })

  await assert.rejects(
    () => workspaceActions.performLiveWorkspaceBulkEdit({
      session: liveSession,
      selectedIds: ['person-morgan'],
      queryState: {
        query: '',
        circleIds: [],
        eventIds: [],
        sort: 'lastEncounterDesc',
        page: 1,
        selectedPersonId: null
      },
      action: {
        operation: 'remove',
        circleId: 'circle-climate'
      }
    }),
    (error) => {
      assert.equal(error.code, 'workspace.action.unavailable')
      assert.match(error.message, /action contract/i)
      return true
    },
    'S03 live bulk edit failures must stay structured when the backend seam is unavailable instead of collapsing into a generic fetch error.'
  )
})

test('people live workspace export carries explicit target and query state and rejects invalid payloads with structured diagnostics', async () => {
  const workspaceActions = await loadWorkspaceActionsModule()
  let seenRequest = null

  process.env.AMC_WEB_CONTINUITY_URL = 'https://example.com/live'
  globalThis.fetch = async (url, init) => {
    seenRequest = { url, init }
    return new Response(JSON.stringify({ filename: 'missing-columns-only.csv' }), {
      status: 200,
      headers: { 'content-type': 'application/json' }
    })
  }

  await assert.rejects(
    () => workspaceActions.fetchLiveWorkspaceCsvExport({
      session: liveSession,
      selectedIds: ['person-morgan', 'person-jordan'],
      queryState: {
        query: 'builders',
        circleIds: ['circle-builders'],
        eventIds: [],
        sort: 'lastEncounterDesc',
        page: 1,
        selectedPersonId: 'person-jordan'
      }
    }),
    (error) => {
      assert.equal(seenRequest.url, 'https://example.com/live/workspace/export.csv?selected=person-morgan%2Cperson-jordan&q=builders&circle=circle-builders&sort=lastEncounterDesc&page=1&selectedPersonId=person-jordan')
      assert.equal(seenRequest.init.method, 'GET')
      assert.equal(seenRequest.init.headers.authorization, 'Bearer continuity-token-abc')
      assert.equal(seenRequest.init.headers['x-amc-user-id'], 'continuity-user-456')
      assert.equal(error.code, 'workspace.export.invalid_payload')
      assert.match(error.message, /columnCount|rowCount|csv/i)
      return true
    },
    'S03 live export must preserve explicit selection/query state and fail with a structured diagnostic when the live export payload is incomplete.'
  )
})
