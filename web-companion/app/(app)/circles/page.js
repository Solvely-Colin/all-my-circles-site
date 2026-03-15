import { getCompanionWorkspaceData } from '../../../lib/data/people.js'
import { protectAppRoute } from '../../../lib/auth/session.js'

export async function renderCirclesPage(input) {
  const { user } = protectAppRoute(input.session)
  const workspace = await getCompanionWorkspaceData({
    session: user,
    seed: input.seed,
    query: 'climate'
  })

  return { user, ...workspace }
}
