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
    shell: {
      productName: 'All My Circles',
      themeTone: 'bento' as const,
      description: 'Premium, calm relationship memory workspace with visible sync and context continuity.'
    },
    sections: {
      recent: {
        title: 'Recent relationships',
        eyebrow: 'People',
        subtitle: 'The people you should be able to recall first without losing where the relationship came from.'
      },
      search: {
        title: 'Recall',
        eyebrow: 'Search',
        subtitle: 'Contextual recall by company, circles, event, notes, and other remembered details.'
      },
      circles: {
        title: 'Circles',
        eyebrow: 'Organization',
        subtitle: 'Intentional groupings that stay visible across the workspace.'
      }
    },
    syncBadge: {
      text: syncPanel.badgeText
    },
    syncPanel,
    recentPeople,
    circles,
    searchResults,
    async openPerson(name: string) {
      const person = recentPeople.find((candidate) => candidate.name === name) ?? searchResults.find((candidate) => candidate.name === name)
      if (!person) {
        throw new Error(`Unknown person '${name}'`)
      }

      return {
        detailPanels: {
          identity: {
            title: 'Relationship memory'
          },
          timeline: {
            title: 'Encounter history'
          },
          continuity: {
            title: 'Continuity'
          }
        },
        detail: await getPersonDetail({ session: user, seed: input.seed, id: person.id })
      }
    }
  }
}
