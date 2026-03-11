import {
  getCircles,
  getPersonDetail,
  getRecentPeople,
  getSyncPanel,
  searchPeople
} from '../../lib/data/people.js'
import { protectAppRoute } from '../../lib/auth/session.js'

export async function renderPeopleSyncCompanion(input) {
  const { user } = protectAppRoute(input.session)
  const recentPeople = await getRecentPeople({ session: user, seed: input.seed })
  const circles = await getCircles({ session: user, seed: input.seed })
  const syncPanel = await getSyncPanel({ session: user, seed: input.seed })
  const searchResults = await searchPeople({ session: user, seed: input.seed, query: 'climate' })

  return {
    syncBadge: { text: syncPanel.badgeText },
    syncPanel,
    recentPeople,
    circles,
    searchResults,
    async openPerson(name) {
      const person = recentPeople.find((candidate) => candidate.name === name) ?? searchResults.find((candidate) => candidate.name === name)
      if (!person) {
        throw new Error(`Unknown person '${name}'`)
      }
      return {
        detail: await getPersonDetail({ session: user, seed: input.seed, id: person.id })
      }
    }
  }
}
