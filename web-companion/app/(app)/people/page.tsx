import { getRecentPeople, getSyncPanel, searchPeople, type WebSession } from '../../../lib/data/people'
import { protectAppRoute, type SessionLike } from '../../../lib/auth/session'

export async function renderPeoplePage(input: { session: SessionLike; seed: string; query?: string }) {
  const { user } = protectAppRoute(input.session)
  const [recentPeople, syncPanel, searchResults] = await Promise.all([
    getRecentPeople({ session: user, seed: input.seed }),
    getSyncPanel({ session: user, seed: input.seed }),
    searchPeople({ session: user, seed: input.seed, query: input.query ?? '' })
  ])

  return { user, recentPeople, syncPanel, searchResults }
}

export default async function PeoplePage() {
  const session: WebSession = { userId: 'user-123', email: 'morgan@example.com' }
  const page = await renderPeoplePage({ session, seed: 'synchronized-success-and-failure', query: 'climate' })

  return (
    <main>
      <h1>People</h1>
      <p>{page.syncPanel.lastSyncedLabel}</p>
      <ul>
        {page.recentPeople.map((person) => (
          <li key={person.id}>
            {person.name} — {person.organizationName}
          </li>
        ))}
      </ul>
      <section>
        <h2>Search</h2>
        <ul>
          {page.searchResults.map((person) => (
            <li key={person.id}>{person.name}</li>
          ))}
        </ul>
      </section>
    </main>
  )
}
