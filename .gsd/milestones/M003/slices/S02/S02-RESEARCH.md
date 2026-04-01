# M003/S02 — Research

**Date:** 2026-03-14

## Summary

This slice directly owns **R022 — Web workspace for management, export, and bulk operations**. No other Active requirement currently lists `M003/S02` as an explicit supporting slice in `REQUIREMENTS.md`, but S02 is the data/query foundation that later slices depend on for truthful premium actions (`S03`), follow-up context (`S04`), and live billing-backed workspace proof (`S05`). Research should therefore stay centered on whether the repo can actually support an **all-contacts workspace** with real search, organization, and timeline visibility rather than a nicer recent-people shell.

The biggest finding is that the codebase already has a good **shape** for S02, but not the required **depth**. The canonical relationship-memory semantics already exist in `RelationshipMemoryStore.swift`: recall dimensions, circle/event filters, encounter history, source captures, and stable contact IDs are all there. The web companion also already has the right expansion seam in `web-companion/lib/data/people.ts`, where S01 centralized entitlement-aware workspace loading. But both mobile and web are still fundamentally **recent-centric**. `PeopleOrganizationViewModel.refresh()` only loads `fetchRecentContacts(limit: 20)`, and live web search in `searchLivePeople()` still only scans `snapshot.recentPeople`.

The biggest surprise is that S02 is constrained less by UI and more by the **live data contract**. The backend schema can store contacts, circles, encounters, events, and source captures, but the live sync runtime still uploads an extremely thin payload: `SyncRecordPayload` only carries `displayName`, metadata, and asset IDs, and `LiveSyncBackendClient` currently posts blank organization/notes/contact fields while only writing `/contacts` and `/source_captures`. That means the repo does **not** currently have a truthful live path for “all synchronized relationship-memory data” yet. Primary recommendation: implement S02 in this order — **(1) clear workspace-area merge conflicts, (2) widen the synced/backend read contract, (3) add one backend all-contacts workspace query/read-model, (4) extend `getCompanionWorkspaceData()` to consume it, and only then (5) build filters/timeline UI on top.**

## Recommendation

Treat S02 as a **query-contract slice first, UI slice second**.

Recommended approach:

1. **Keep one authoritative workspace loader on web.**
   - Extend `web-companion/lib/data/people.ts#getCompanionWorkspaceData()` instead of adding route-local fetch logic.
   - Preserve the S01 pattern where entitlement, sync, search, and workspace state come from one request-scoped projection.

2. **Define one all-contacts workspace read-model over the existing relationship-memory vocabulary.**
   - Reuse recall dimensions already established in `RelationshipMemoryStore`: company, circle, event, location, notes, and interest.
   - Add explicit workspace query inputs for at least: search text, filters, sort, pagination, and selected row identity.
   - Output should include stable contact row IDs plus enough timeline/organization data for S03 bulk actions and S04 follow-up context to reuse later.

3. **Do not stretch the current recent-people model into a fake workspace.**
   - `recentPeople` is still useful for mobile recency and lightweight continuity.
   - It is not sufficient for desktop workspace proof, advanced search, or truthful timeline browsing.

4. **Widen the live continuity/sync contract before claiming “real synchronized data.”**
   - The backend schema already has places to store richer relationship-memory data.
   - The current live runtime does not yet move enough of that data to the backend for S02’s acceptance claim to be honest.

5. **Keep the model relationship-first, not CRM-table-first.**
   - Workspace rows should still represent people with encounter context, circles, recent interaction metadata, and timeline hooks.
   - Avoid inventing a second web-only “contact table” semantics layer that drifts from mobile/store truth.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Web workspace data entrypoint | `web-companion/lib/data/people.ts#getCompanionWorkspaceData()` | S01 already centralized entitlement-aware workspace projection here; extending it keeps plan state, sync state, and future query results coherent per request. |
| Relationship-aware search semantics | `RelationshipMemoryStore.fetchContacts(matching:filters:)` plus recall match dimensions | The repo already knows how to match by company, circle, event, location, notes, and interest; S02 should preserve that vocabulary instead of inventing a web-only search model. |
| Existing plan gating and diagnostics | `planPanel`, `blockedCreate`, and `featureGates` from the S01 workspace loader | S02 should reuse the authoritative entitlement projection instead of re-deriving premium locks in page code. |
| Person timeline/detail projection | `PeopleOrganizationViewModel.makeDetail(...)` and `PersonDetailView.swift` | The repo already has an encounter-history and source-capture projection worth extending, even though attribution is still coarse. |
| Runnable web contract testing | `web-companion/scripts/run-tests.mjs` | The current Node runner is the truthful way to execute `.contract.tsx` / `.test.js` web proofs in this repo’s runtime. |

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — canonical relationship-memory query seam. Already supports all local contacts, recall matching, circle/event filters, recency ordering, encounter history, and stable contact IDs. Best source for S02 search/filter semantics.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — `fetchRecentContacts(limit:)` exists and is intentionally narrow. Good for recency surfaces; wrong as the primary S02 workspace boundary.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — current mobile organization/read-model seam. Useful reference for detail snapshots, encounter timeline projection, and circle membership editing.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — `refresh()` hardcodes `fetchRecentContacts(limit: 20)`, proving the current product shell is still free-cap/recent-centric rather than all-contacts workspace-grade.
- `web-companion/lib/data/people.ts` — strongest current S02 reuse point on web. It already assembles entitlement, sync, recent people, circles, search results, and detail lookup into one request-scoped workspace object.
- `web-companion/lib/data/live-people.ts` — current live web continuity adapter. Important constraint: live search only maps over `snapshot.recentPeople`, so “advanced search” is still fake on the live path.
- `web-companion/lib/auth/session.ts` — session seam already carries `continuityBearerToken`, which S02/S05 should use to reduce auth drift.
- `web-companion/lib/data/live-people.ts` — currently ignores `continuityBearerToken` and sends `Authorization: Bearer ${input.session.userId}`. That is a real cross-surface auth mismatch.
- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — live sync payload contract is too thin for workspace-grade backend data. `SyncRecordPayload` only contains `displayName`, sync metadata, and asset IDs.
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` — confirms the problem in practice: it only writes `/contacts` and `/source_captures`, and contact upserts currently zero out organization, role, notes, email, phone, LinkedIn, and interest tags.
- `backend/schema/sync-schema.sql` — backend storage shape is richer than the current runtime: contacts, circles, encounters, events, source captures, and entitlement snapshots all exist, but there is no workspace query/read implementation yet.
- `web-companion/app/(app)/people/page.js` and `web-companion/app/(app)/circles/page.js` — runnable web routes are thin wrappers over `getCompanionWorkspaceData()`. This is a good sign: the data seam is centralized already.
- `web-companion/server.mjs` — actual local runtime is still Node and `.js`-driven, not a full Next.js runtime. S02 changes must respect the runnable `.js` truth, not just `.tsx` authored files.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — good model-side proof seam for recents, circles, timeline ordering, and source-capture projection.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` — proves S01’s “workspace stays readable” contract, which S02 must preserve while expanding all-contacts depth.
- `web-companion/src/__tests__/people-live-continuity.test.js` and `people-workspace-entitlement.contract.tsx` — current web proofs are entitlement/recent/detail oriented; S02 will need new all-contacts query/timeline contract tests.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`, `web-companion/server.mjs`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, and multiple web page files — currently contain unresolved merge conflict markers. This is not the slice goal, but it is a real fragility in the touched area.

## Constraints

- **The executable web runtime is still Node + `.js` wrappers.** The authored App Router `.tsx` structure exists, but runnable truth still flows through `server.mjs` and `.js` route companions.
- **Mobile and web workspace reads are still recent-centric.** `PeopleOrganizationViewModel.refresh()` loads only `fetchRecentContacts(limit: 20)`, and live web search still scans only `snapshot.recentPeople`.
- **The live continuity auth seam is still asymmetric.** Web has a `continuityBearerToken` field in session, but `live-people.ts` still authenticates with `Bearer userId`.
- **The live sync contract is too narrow for truthful S02 proof.** `SyncRecordPayload` lacks the richer relationship-memory fields needed for real all-contacts workspace search and timeline views.
- **Backend code in-repo is schema-only today.** `backend/schema/sync-schema.sql` provides storage and entitlement views, but no workspace query/read code or SQL views for all-contacts desktop workflows.
- **Timeline/source attribution is still coarse.** `PeopleOrganizationViewModel.makeDetail()` currently applies the aggregate source label set across every encounter row, which is acceptable for today’s detail UI but risky for richer timeline/export projections.
- **Touched files already have merge conflict markers.** S02 implementation will be riskier until those are reconciled.

## Common Pitfalls

- **Building “all-contacts” UI on top of `recentPeople`** — that only makes the workspace look larger while still searching/filtering a small recency slice. S02 should move search/filter/timeline onto a broader query/read-model.
- **Using precomputed `searchResults` as if they were a real backend search** — seeded `searchResults` are fine for local fixtures, but they do not prove advanced search over synchronized data.
- **Overloading `PeopleOrganizationViewModel` into a desktop query engine** — it is a good mobile recency/detail seam, but S02 needs a backend/web query boundary, not more logic piled into the current mobile view model.
- **Inventing a web-only CRM row model** — keep rows relationship-aware and aligned with the existing `Contact` / `Encounter` / `Circle` semantics so S03 and S04 can reuse them.
- **Assuming backend storage equals backend truth** — the schema can store rich data, but the live runtime does not yet publish enough of it to make S02’s “real synchronized data” claim honest.
- **Ignoring the web auth drift** — continuing to use `Bearer userId` will make later live workspace/billing reconciliation harder and less trustworthy.
- **Updating only TS or only JS on the web side** — this repo still has mirrored `.ts` and runtime `.js` seams; S02 work must keep them aligned.
- **Starting feature expansion before clearing merge conflicts in touched files** — this increases the chance of chasing false failures unrelated to the slice’s real contract.

## Open Risks

- There is no backend workspace query implementation in the repo yet, so S02 may need to establish new backend SQL/view/API seams before it can show any truthful all-contacts UI.
- If the sync/runtime contract stays as thin as it is today, S02 can easily devolve into seeded or client-filtered proof instead of real synchronized workspace proof.
- Richer timeline views may expose misleading attribution until encounter-level source linkage is improved beyond the current “all source labels on every row” projection.
- The web runtime duplication (`.tsx` plus `.js`) will keep getting more expensive as S02 adds query states, timeline panels, and future bulk/export actions.
- Unresolved merge conflict markers in workspace-area files are an immediate fragility that can distort implementation/debugging work even if the research direction is correct.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| React / Next.js | `vercel-react-best-practices` | installed |
| PostgreSQL | `wshobson/agents@postgresql-table-design` | available — directly relevant to the all-contacts query/read-model and index/view design (`npx skills add wshobson/agents@postgresql-table-design`) |
| PostgreSQL | `github/awesome-copilot@postgresql-optimization` | available — high-install option if query/index performance work becomes the bottleneck (`npx skills add github/awesome-copilot@postgresql-optimization`) |
| SwiftData | `twostraws/swiftdata-agent-skill@swiftdata-pro` | available — promising if S02/S04 changes need deeper SwiftData query/model evolution (`npx skills add twostraws/swiftdata-agent-skill@swiftdata-pro`) |

## Sources

- `PeopleOrganizationViewModel.refresh()` still loads only `fetchRecentContacts(limit: 20)`, so the current mobile organization layer is recency-first rather than an all-contacts workspace (source: repository file `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- The existing relationship-memory search vocabulary already covers company, circle, event, location, notes, and interest, with reusable circle/event filters (source: repository file `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- The web companion already has a central entitlement-aware workspace loader in `getCompanionWorkspaceData()` and runnable route wrappers that depend on it (source: repository files `web-companion/lib/data/people.ts`, `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/circles/page.js`)
- Live web search still only searches `snapshot.recentPeople`, and live HTTP auth still uses `Authorization: Bearer ${input.session.userId}` rather than the session’s continuity token seam (source: repository file `web-companion/lib/data/live-people.ts`)
- The sync runtime is currently too thin for truthful all-contacts workspace proof because `SyncRecordPayload` only carries `displayName`, metadata, and asset IDs, while `LiveSyncBackendClient` posts blank contact detail fields and only writes `/contacts` and `/source_captures` (source: repository files `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`)
- The backend schema can store richer relationship-memory data than the live runtime currently exercises, but the repo has no backend workspace query/read implementation yet (source: repository file `backend/schema/sync-schema.sql`)
- Several files in the touched workspace area currently contain unresolved merge conflict markers, which is a real implementation fragility for S02 (source: local command `rg -n "<<<<<<<|>>>>>>>|=======" AllMyCircles web-companion backend` run in the repo)
- Promising non-installed skills for direct S02 technologies were found via `npx skills find "PostgreSQL"` and `npx skills find "SwiftData"` (source: local commands run in the repo)
