import test from 'node:test'
import assert from 'node:assert/strict'
import { renderPeopleSyncCompanion } from '../support/renderPeopleSyncCompanion.js'

test('people-sync-continuity renders authenticated synced recent people circles person detail search and failure diagnostics', async () => {
  const screen = await renderPeopleSyncCompanion({
    session: { userId: 'user-123', email: 'morgan@example.com' },
    seed: 'synchronized-success-and-failure'
  })

  assert.equal(screen.shell.productName, 'All My Circles')
  assert.equal(screen.shell.themeTone, 'bento')
  assert.equal(screen.sections.recent.title, 'Recent relationships')
  assert.equal(screen.sections.search.title, 'Recall')
  assert.equal(screen.sections.circles.title, 'Circles')
  assert.equal(screen.syncBadge.text, 'Needs attention')
  assert.equal(screen.syncPanel.lastFailurePhase, 'Record upload')
  assert.equal(screen.syncPanel.lastFailureCode, 'sync.record.conflict')
  assert.deepEqual(screen.recentPeople.map((person) => person.name), ['Morgan Diaz', 'Jordan Lee'])
  assert.deepEqual(screen.circles.map((circle) => circle.name), ['Builders', 'Climate'])
  assert.deepEqual(screen.searchResults.map((person) => person.name), ['Jordan Lee'])

  const person = await screen.openPerson('Jordan Lee')
  assert.equal(person.detailPanels.identity.title, 'Relationship memory')
  assert.equal(person.detailPanels.timeline.title, 'Encounter history')
  assert.equal(person.detailPanels.continuity.title, 'Continuity')
  assert.equal(person.detail.name, 'Jordan Lee')
  assert.equal(person.detail.organizationName, 'Studio North')
  assert.equal(person.detail.circleNames.join(', '), 'Builders, Climate')
  assert.equal(person.detail.timeline[0]?.eventName, 'Founder Dinner')
  assert.match(person.detail.syncRecencyLabel, /Last synced/)
})
