import { getPersonDetail, type WebSession } from '../../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../../lib/auth/session'

export async function renderPersonDetailPage(input: { session: SessionLike; seed: string; id: string }) {
  const { user } = protectAppRoute(input.session)
  const detail = await getPersonDetail({ session: user, seed: input.seed, id: input.id })
  return { user, detail }
}

export default async function PersonDetailPage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPersonDetailPage({ session, seed: 'synchronized-success-and-failure', id: 'person-jordan' })

  return (
    <main>
      <h1>{page.detail.name}</h1>
      <p>{page.detail.organizationName}</p>
      <p>{page.detail.syncRecencyLabel}</p>
      <ul>
        {page.detail.circleNames.map((circle) => (
          <li key={circle}>{circle}</li>
        ))}
      </ul>
    </main>
  )
}
