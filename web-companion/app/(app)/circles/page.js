import { getCircles, getSyncPanel } from '../../../lib/data/people.js'
import { protectAppRoute } from '../../../lib/auth/session.js'

export async function renderCirclesPage(input) {
  const { user } = protectAppRoute(input.session)
  const [circles, syncPanel] = await Promise.all([
    getCircles({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed })
  ])
  return { user, circles, syncPanel }
}
