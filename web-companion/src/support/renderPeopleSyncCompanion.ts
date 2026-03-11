import {
  getCircles,
  getPersonDetail,
  getRecentPeople,
  getSyncPanel,
  searchPeople,
  type WebSession
} from '../../lib/data/people'
import { protectAppRoute } from '../../lib/auth/session'

export async function renderPeopleSyncCompanion(input: {
  session: WebSession
  seed: string
}) {
  const { user } = protectAppRoute(input.session)
  const recentPeople = await getRecentPeople({ session: user, seed: input.seed })
  const circles = await getCircles({ session: user, seed: input.seed })
  const syncPanel = await getSyncPanel({ session: user, seed: input.seed })
  const searchResults = await searchPeople({ session: user, seed: input.seed, query: 'climate' })

  return {
    syncBadge: {
      text: syncPanel.badgeText
    },
    syncPanel,
    recentPeople,
    circles,
    searchResults,
    openPerson(name: string) {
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
