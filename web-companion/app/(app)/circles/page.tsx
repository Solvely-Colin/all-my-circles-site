import { getCircles, getSyncPanel, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'

export async function renderCirclesPage(input: { session: SessionLike; seed: string }) {
  const { user } = protectAppRoute(input.session)
  const [circles, syncPanel] = await Promise.all([
    getCircles({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed })
  ])
  return { user, circles, syncPanel }
}

export default async function CirclesPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderCirclesPage({ session, seed: 'synchronized-success-and-failure' })

  return (
    <main>
      <h1>Circles</h1>
      <p>{page.syncPanel.badgeText}</p>
      <ul>
        {page.circles.map((circle) => (
          <li key={circle.id}>
            {circle.name} ({circle.memberCount})
          </li>
        ))}
      </ul>
    </main>
  )
}
