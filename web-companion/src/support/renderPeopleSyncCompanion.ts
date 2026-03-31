import {
  getCompanionWorkspaceData,
  getPersonDetail,
  type WebSession
} from '../../lib/data/people'
import { protectAppRoute } from '../../lib/auth/session'

export async function renderPeopleSyncCompanion(input: {
  session: WebSession
  seed: string
}) {
  const { user } = protectAppRoute(input.session)
  const workspace = await getCompanionWorkspaceData({ session: user, seed: input.seed, query: 'climate' })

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
      text: workspace.syncPanel.badgeText
    },
    syncPanel: workspace.syncPanel,
    entitlement: workspace.entitlement,
    planPanel: workspace.planPanel,
    blockedCreate: workspace.blockedCreate,
    featureGates: workspace.featureGates,
    recentPeople: workspace.recentPeople,
    circles: workspace.circles,
    searchResults: workspace.searchResults,
    workspaceRows: workspace.workspaceRows,
    querySummary: workspace.querySummary,
    pagination: workspace.pagination,
    emptyState: workspace.emptyState,
    selectedPersonId: workspace.selectedPersonId,
    selectedPersonTimeline: workspace.selectedPersonTimeline,
    selectedPersonContinuity: workspace.selectedPersonContinuity,
    workspaceSelection: workspace.workspaceSelection,
    workspaceActions: workspace.workspaceActions,
    workspaceActionResult: workspace.workspaceActionResult,
    workspaceExport: workspace.workspaceExport,
    async openPerson(name: string) {
      const person = workspace.recentPeople.find((candidate) => candidate.name === name)
        ?? workspace.searchResults.find((candidate) => candidate.name === name)
        ?? workspace.workspaceRows.find((candidate) => candidate.displayName === name || candidate.name === name)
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
