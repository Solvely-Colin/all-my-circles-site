# S02: All-contacts workspace search, organization, and timeline

**Goal:** Replace the recent-only web workspace shell with one all-contacts read/query boundary so the companion can search, filter, sort, paginate, and inspect relationship timeline context across synchronized people data while preserving the authoritative entitlement surfaces established in S01.
**Demo:** A signed-in workspace user with more than 20 synchronized contacts opens the web people workspace, searches by relationship context, filters by circles or events, pages through all contacts, selects a person to inspect encounter timeline and source context, and sees the same S01 plan-status / blocked-create diagnostics without any route silently falling back to `recentPeople` or `Bearer userId` auth.

## Must-Haves

- One all-contacts workspace read-model exists over synchronized relationship-memory data with stable row identity, search text, circle/event filters, sort, pagination, selected-row identity, and person-timeline projection using the existing relationship vocabulary.
- The live web path no longer fakes advanced search by filtering `recentPeople`; it authenticates with the continuity session seam and consumes a backend/sync-projected all-contacts workspace payload.
- The synchronized/backend contract publishes enough person, circle, encounter, event, and source-capture context for truthful organization and timeline views instead of blank contact shells.
- People and Circles web routes render real all-contacts search, organization, pagination, and timeline UI while keeping S01 `planPanel`, `blockedCreate`, and `featureGates` coherent from one request-scoped workspace loader.
- Verification proves both happy-path and failure-path behavior across workspace query semantics, live auth/payload validation, and server-rendered web surfaces through named tests plus one slice verifier.

## Requirement Coverage

- **R022 — Web workspace for management, export, and bulk operations** *(primary slice owner)*: S02 directly advances this requirement by replacing recent-only workspace reads with a truthful all-contacts query/read-model, real advanced search/filter/sort/pagination, organization views, and selected-person timeline visibility on synchronized data.
- No other Active requirement is explicitly owned or supported by the roadmap for S02. This slice intentionally produces the reusable query, row identity, and timeline context that S03, S04, and S05 will consume later, but it does **not** claim bulk/export, follow-up inbox, or live billing validation here.

## Decomposition Reasoning

This slice is grouped by risk retirement order rather than by UI files alone. The main failure mode is not that the web workspace looks plain — it is that it could look richer while still being fake. Today the repo can already render recent people, circles, and entitlement state, but the live path still searches only `recentPeople`, authenticates with `Bearer userId`, and syncs too little relationship context to make “all contacts workspace” honest. That means the plan has to start by locking the stopping condition in tests, then clear the merge-conflict fragility, then widen the live contract, and only then spend effort on visible UI.

The task grouping follows the exact seam the milestone roadmap and research identified:

1. **Proof first.** S02 establishes a boundary contract, so the first task creates failing tests for the all-contacts query/read-model, live auth + payload contract, and rendered timeline state before any runtime changes can hand-wave success.
2. **Stabilize the broken area next.** The touched workspace seams currently contain merge-conflict markers. If that is not reconciled early, every later failure will be ambiguous.
3. **Widen truth before UI.** The biggest product risk is a fake workspace built on recent-only data. The third task therefore expands the sync/backend + live adapter contract so organization and timeline data are truly available from synchronized records, and fixes the continuity-token auth drift at the same time.
4. **Keep one authoritative loader.** S01 already established `getCompanionWorkspaceData()` as the request-scoped composition point for plan status, sync status, and workspace data. S02 extends that seam with all-contacts query state instead of introducing route-local fetch logic.
5. **Close on visible desktop workflow.** Only after the contract and loader are real does the plan wire the people/circles routes, filters, pagination, and selected-person timeline into the runnable Node companion and finish with one verifier script.

The verification strategy is chosen to retire the slice’s actual risks, not just snapshot UI output. One Swift persistence test locks the relationship-aware query semantics over all contacts. One sync contract test locks the widened hosted payload and fan-out shape needed to make synchronized workspace data truthful. Two web contract tests and one page/timeline render contract ensure the server-side workspace loader, live auth, and visible workspace/timeline UI all operate on the same contract. The slice verifier then runs those phases together and performs a local server smoke so “done” means the shipped runtime path works, not just isolated helpers.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` — asserts all-contacts workspace query semantics, contextual search/filter behavior, stable row identity, pagination, and selected-person timeline projection over relationship-memory data.
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — asserts the widened hosted workspace sync payload/auth contract carries organization, context, and timeline-supporting data with structured failure diagnostics.
- `web-companion/src/__tests__/people-live-workspace.test.js` — asserts live workspace reads use the continuity auth seam, reject incomplete all-contacts payloads, and do not fall back to `recentPeople` filtering.
- `web-companion/src/__tests__/people-workspace-query.contract.tsx` — asserts `getCompanionWorkspaceData()` exposes all-contacts rows, applied filters, sort/page state, empty-state diagnostics, and selected-row identity from one request-scoped projection.
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` — asserts the runnable people/circles workspace render shows the all-contacts list plus selected-person timeline/context surfaces and preserved S01 plan diagnostics.
- `bash scripts/verify-m003-s02-workspace.sh`

## Observability / Diagnostics

- Runtime signals: workspace query summary (`query`, applied filters, sort key, page/pageSize, total count, selected row id), stable live workspace auth/payload failure codes, and the existing S01 plan/sync status projections.
- Inspection surfaces: `backend/schema/sync-schema.sql` workspace views, `RelationshipMemoryStore` workspace query result, `web-companion/lib/data/people.ts` / `live-people.ts` loader output, the rendered people/circles workspace `data-testid` hooks, and `bash scripts/verify-m003-s02-workspace.sh`.
- Failure visibility: invalid or incomplete live workspace payloads remain structured errors instead of empty-state fallback; filtered empty states expose applied filters and empty reason; selected-row timeline state is inspectable via stable ids instead of hidden client-only selection logic.
- Redaction constraints: do not log bearer tokens, raw extracted text, or unbounded encounter notes in diagnostics. Diagnostics should surface counts, ids, filter state, and redacted failure summaries only.

## Integration Closure

- Upstream surfaces consumed: `RelationshipMemoryStore` recall semantics and contact detail projection, S01 `getCompanionWorkspaceData()` / `planPanel` / `blockedCreate` / `featureGates`, `web-companion/lib/auth/session.ts`, `SyncModels.swift`, `LiveSyncBackendClient.swift`, and `backend/schema/sync-schema.sql`.
- New wiring introduced in this slice: a widened workspace-grade sync/live payload, continuity-token-authenticated all-contacts live workspace reads, one request-scoped workspace loader with query state, and server-rendered people/circles routes that compose all-contacts results with selected-person timeline detail.
- What remains before the milestone is truly usable end-to-end: paid bulk edit and curated CSV export on the new row-selection contract (S03), relationship-linked follow-up inbox reuse of the new person/timeline context (S04), Stripe + StoreKit provider ingestion into the same entitlement model (S05), and eventual refinement of encounter-level source attribution before downstream export/follow-up flows rely on it heavily.

## Tasks

- [x] **T01: Add failing proof and a named verifier for all-contacts workspace query, live auth, and timeline state** `est:1h`
  - Why: S02 is a contract slice. The risk is fake workspace depth, so the first task must lock the all-contacts query, live-auth, and rendered timeline behavior in executable proof before implementation starts.
  - Files: `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`, `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`, `web-companion/src/__tests__/people-live-workspace.test.js`, `web-companion/src/__tests__/people-workspace-query.contract.tsx`, `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`, `scripts/verify-m003-s02-workspace.sh`
  - Do: Create failing-first Swift and web tests that assert all-contacts search/filter/sort/pagination behavior, stable selected-row/timeline projection, continuity-token live auth, rejection of incomplete workspace payloads, and rendered people/circles workspace state; add a slice verifier that runs the direct mobile/web phases and rejects zero-test false greens.
  - Verify: `bash scripts/verify-m003-s02-workspace.sh`
  - Done when: The intended all-contacts workspace contract is encoded in real named tests and a verifier script, and those proofs are red because S02 behavior is missing rather than because there are no assertions.
- [x] **T02: Resolve conflicted workspace seams so the new proof runs against one baseline** `est:45m`
  - Why: The touched workspace area already has merge-conflict markers. Until they are reconciled, every later failure is ambiguous and the new proof cannot truthfully localize S02 work.
  - Files: `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/src/support/renderPeopleSyncCompanion.js`
  - Do: Reconcile the existing merge markers in the iOS/web workspace seams by preserving the shipped S01 entitlement/people/detail behavior, keep the JS and TS mirrors aligned, and make the new verifier reach meaningful test failures instead of compiler or parser errors.
  - Verify: `bash -lc "! rg -n '<<<<<<<|>>>>>>>|=======' AllMyCircles web-companion" && bash scripts/verify-m003-s02-workspace.sh`
  - Done when: The touched runtime seams are conflict-free, xcodebuild/Node can parse them again, and the verifier fails only on missing S02 contract behavior.
- [x] **T03: Widen the sync/backend workspace contract and live auth beyond recent-only snapshots** `est:1h 30m`
  - Why: The slice cannot honestly claim “all synchronized contacts” while the live path uploads thin blank shells, ignores the continuity token, and only searches recent people.
  - Files: `backend/schema/sync-schema.sql`, `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`, `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/data/live-people.js`
  - Do: Expand the contact-owned sync payload to carry the organization, notes, interest, circle membership, encounter/event, and source-capture context needed for workspace rows and timelines; add additive backend workspace views/projections over that data; update the live web adapter to authenticate with `continuityUserId` / `continuityBearerToken` and decode the richer workspace payload instead of deriving search from `recentPeople`.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/WorkspaceSyncContractTests && bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace.test.js"`
  - Done when: Hosted workspace sync + live-read contracts expose workspace-grade relationship context with structured auth/payload failures, and the live workspace contract tests pass.
- [x] **T04: Extend the shared web loader with all-contacts query, pagination, and selected-person timeline projection** `est:1h 15m`
  - Why: S01 already centralized workspace projection in one loader. S02 must deepen that seam rather than inventing route-local fetch logic that would drift from plan and sync state.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/people.js`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/src/support/renderPeopleSyncCompanion.js`, `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`, `web-companion/src/__tests__/people-workspace-query.contract.tsx`
  - Do: Add a canonical all-contacts workspace query/result shape with search, circle/event filters, sort, page metadata, stable row identity, empty-state diagnostics, and selected-person timeline detail; teach `getCompanionWorkspaceData()` and the render helper to project that state while preserving S01 `planPanel`, `blockedCreate`, and `featureGates` from the same request-scoped snapshot.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests && bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-query.contract.tsx"`
  - Done when: The shared loader returns truthful all-contacts workspace state — not recent-only data — and the store + loader contract tests pass.
- [x] **T05: Render people and circles all-contacts workspace views and close slice verification** `est:1h 15m`
  - Why: R022 is user-facing. The slice only closes when the runnable web companion visibly exposes all-contacts search, organization, pagination, and selected-person timeline state on top of the shared loader.
  - Files: `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.js`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/server.mjs`, `web-companion/app/globals.css`, `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`, `scripts/verify-m003-s02-workspace.sh`
  - Do: Wire URL query state (`q`, `circle`, `event`, `sort`, `page`, `selected`) through the page wrappers and local server, render the all-contacts workspace rows plus organization/circle summaries and selected-person timeline/context panel, keep S01 plan/blocked-create surfaces visible, and finish the verifier with a local server smoke that proves the runnable web surface no longer depends on `recentPeople` for its main workspace results.
  - Verify: `bash scripts/verify-m003-s02-workspace.sh`
  - Done when: The people/circles routes show real all-contacts workspace behavior with timeline visibility, the selected-person state is inspectable via stable hooks, and the full slice verifier passes.

## Files Likely Touched

- `backend/schema/sync-schema.sql`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/Sync/Services/SyncModels.swift`
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`
- `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`
- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`
- `web-companion/lib/data/live-people.ts`
- `web-companion/lib/data/live-people.js`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/people.js`
- `web-companion/src/support/renderPeopleSyncCompanion.ts`
- `web-companion/src/support/renderPeopleSyncCompanion.js`
- `web-companion/app/(app)/people/page.js`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/circles/page.js`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/src/__tests__/people-live-workspace.test.js`
- `web-companion/src/__tests__/people-workspace-query.contract.tsx`
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`
- `web-companion/server.mjs`
- `web-companion/app/globals.css`
- `scripts/verify-m003-s02-workspace.sh`
