import { getRecentPeople, getSyncPanel, searchPeople } from '../../../lib/data/people.js'
import { protectAppRoute } from '../../../lib/auth/session.js'

export async function renderPeoplePage(input) {
  const { user } = protectAppRoute(input.session)
  const [recentPeople, syncPanel, searchResults] = await Promise.all([
    getRecentPeople({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed }),
    searchPeople({ session: user, seed: input.seed, query: input.query ?? '' })
  ])

  return { user, recentPeople, syncPanel, searchResults }
}
