import { getPersonDetail } from '../../../../lib/data/people.js'
import { protectAppRoute } from '../../../../lib/auth/session.js'

export async function renderPersonDetailPage(input) {
  const { user } = protectAppRoute(input.session)
  const detail = await getPersonDetail({ session: user, seed: input.seed, id: input.id })
  return { user, detail }
}
