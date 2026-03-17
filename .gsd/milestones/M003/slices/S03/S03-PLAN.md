# S03: Bulk edit, CSV export, and premium workspace actions

**Goal:** Turn the truthful all-contacts workspace from S02 into a real premium desktop workflow by adding explicit bulk-edit and curated CSV export contracts, wiring those actions through the runnable web companion, and keeping free/stale users on coherent upgrade or attention paths instead of silent no-ops.
**Demo:** A paid workspace user filters the all-contacts people or circles view, selects multiple visible contacts by stable row ID, adds or removes a circle in one bulk action, downloads a curated CSV for the explicit selection, and sees success details reflected in the workspace; a free or attention-state user sees the same action surfaces but receives explicit upgrade/attention messaging and stable blocking reasons.

## Must-Haves

- `getCompanionWorkspaceData()` exposes first-class workspace action descriptors for bulk edit and CSV export, derived from S01 entitlement truth with action-specific blocking reasons, CTA copy, and explicit selection semantics.
- The first real bulk edit is narrow and relationship-first: add or remove circle membership for an explicit set of stable workspace row IDs, without drifting into generic CRM-style field editing or fake cross-page “select all filtered” behavior.
- CSV export is generated from an explicit curated mapper over workspace/detail data, with stable headers and relationship context columns while excluding internal sync metadata, remote asset identifiers, source-capture references, auth data, and other internal-only fields.
- The runnable web companion exposes real multi-select, paid-gated bulk-action, and CSV download routes/hooks on top of the shared workspace loader so premium actions are no longer labels-only.
- Verification proves happy-path and failure-path behavior across bulk mutation semantics, premium gating, live continuity auth/query behavior for actions, and a downloadable CSV artifact through named tests plus one slice verifier.

## Requirement Coverage

- **R022 — Web workspace for management, export, and bulk operations** *(supporting slice)*: S03 closes the remaining premium desktop-workflow gap by adding real bulk edit and curated CSV export on top of the truthful all-contacts workspace from S02.
- **R009 — Pricing foundation with free habit loop and paid expansion** *(supporting slice)*: S03 makes paid workspace value concrete through premium-only bulk/export actions while preserving coherent free-tier upgrade messaging and non-destructive browse/search continuity.

## Decomposition Reasoning

The main risk in S03 is not missing buttons; it is shipping premium-looking controls that still do nothing or drift from the real workspace dataset. That drives the order here.

1. **Lock the stop condition first.** This slice establishes a new mutation/export boundary, so it starts with failing tests and a named verifier that prove bulk edits mutate the right contacts, free users are blocked coherently, and CSV export produces a real artifact with the right columns.
2. **Extend the shared workspace contract before rendering more UI.** S01 and S02 already established `getCompanionWorkspaceData()` as the request-scoped source of workspace truth. S03 should add action descriptors, selection semantics, and curated export mapping there instead of inventing route-local gating or hand-built CSV dumps.
3. **Keep bulk edit intentionally narrow.** The strongest authoritative mutation seam in-repo is circle membership. Scoping the first bulk action to add/remove circle membership delivers real desktop value while avoiding generic field editing sprawl and preserving the relationship-first model that later HubSpot work depends on.
4. **Treat export as an explicit product contract.** The first CSV should be useful and safe, not a serialized snapshot object. That means a dedicated mapper, stable headers, and explicit exclusions for internal sync/source fields.
5. **Close on the shipped runtime path.** The slice only counts as done when the runnable Node companion can accept a bulk action and return a downloadable CSV under the same premium-gated workspace shell, with one verifier covering both tests and server smoke.

The first-pass selection model stays explicit and current-scope only: a separate multi-select state travels as stable workspace row IDs, while `selectedPersonId` remains the single-row detail/timeline focus from S02. That keeps selection semantics honest and avoids over-promising cross-page “select all filtered” behavior before a stronger live action contract exists.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` — asserts batch circle-membership updates operate on explicit contact IDs and curated workspace export rows exclude internal-only fields.
- `web-companion/src/__tests__/people-live-workspace-actions.test.js` — asserts live bulk/export actions use the continuity auth seam, carry explicit target/query state, and fail with structured diagnostics when the live action contract is unavailable or invalid.
- `web-companion/src/__tests__/people-workspace-actions.contract.tsx` — asserts the shared loader/render contract exposes premium action descriptors, explicit multi-select state, blocking reasons, and bulk-action result surfaces on people/circles workspace routes.
- `web-companion/src/__tests__/people-workspace-export.contract.tsx` — asserts curated CSV headers, row mapping, filename/content-disposition behavior, and exclusion of internal sync/source fields.
- `bash scripts/verify-m003-s03-workspace-actions.sh`

## Observability / Diagnostics

- Runtime signals: workspace action descriptors (`enabled`, `reasonCode`, `message`, `upgradeLabel`, `selectionMode`), explicit selection counts/ids, bulk-action result summaries (`updatedCount`, `skippedCount`, `circleId`, `operation`), and CSV export metadata (`filename`, `rowCount`, `columnCount`).
- Inspection surfaces: `RelationshipMemoryStore` workspace action/export helpers, `getCompanionWorkspaceData()` action payload, runnable web companion `data-testid` hooks for selection/action/result panels, and the CSV artifact emitted by `bash scripts/verify-m003-s03-workspace-actions.sh`.
- Failure visibility: locked premium actions show stable blocking reasons instead of silent no-ops; invalid or missing live action contracts stay structured errors; CSV verification fails on header drift, unexpected internal fields, or empty exports.
- Redaction constraints: never surface auth tokens, remote asset IDs, source-capture references, or internal sync diagnostics inside CSV output or action result notices.

## Integration Closure

- Upstream surfaces consumed: `RelationshipMemoryStore.setMembership(contactID:circleID:isMember:)`, S01 entitlement `featureGates` / `planPanel` / `blockedCreate`, S02 `workspaceRows` / `querySummary` / `selectedPersonTimeline`, `web-companion/lib/data/live-people.ts`, and the runnable `web-companion/server.mjs` people/circles routes.
- New wiring introduced in this slice: one shared workspace action/export contract, explicit multi-select route state separate from `selectedPersonId`, seeded and live workspace action adapters, premium-gated server POST/download routes, and downloadable curated CSV output.
- What remains before the milestone is truly usable end-to-end: relationship-linked follow-up inbox flows (S04) and real Stripe + StoreKit purchase/restore assembly proof feeding the same entitlement contract (S05).

## Tasks

- [x] **T01: Add failing proof and a named verifier for bulk circle edits, premium gating, and curated CSV export** `est:1h`
  - Why: S03’s main risk is fake premium workflow UI. The first task must lock the bulk-edit, export, and gating boundary in executable proof before any runtime implementation can claim success.
  - Files: `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift`, `web-companion/src/__tests__/people-live-workspace-actions.test.js`, `web-companion/src/__tests__/people-workspace-actions.contract.tsx`, `web-companion/src/__tests__/people-workspace-export.contract.tsx`, `scripts/verify-m003-s03-workspace-actions.sh`
  - Do: Create failing-first Swift and web tests that assert explicit workspace action descriptors, circle-membership batch mutation on stable contact IDs, premium-gated blocking reasons, continuity-authenticated live bulk/export requests, curated CSV headers/rows, and one slice verifier that runs named test phases plus a runnable server bulk/download smoke while rejecting zero-test false greens.
  - Verify: `bash scripts/verify-m003-s03-workspace-actions.sh`
  - Done when: The intended S03 action/export contract is encoded in real named tests and a verifier script, and those proofs are red because the feature is missing rather than because the harness is incomplete.
- [x] **T02: Extend the shared workspace loader with action descriptors and a curated export projection** `est:1h 30m`
  - Why: S01 and S02 already centralized truthful workspace state in one loader. S03 needs to add action-specific premium semantics and safe export mapping there instead of inventing route-local heuristics or dumping raw snapshot objects.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/people.js`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/data/live-people.js`, `web-companion/lib/data/workspace-actions.ts`, `web-companion/lib/data/workspace-actions.js`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/src/support/renderPeopleSyncCompanion.js`
  - Do: Introduce a first-class workspace action contract with bulk/export descriptors, explicit selection semantics, and stable blocking reason codes; add a curated CSV row/column mapper sourced from workspace/detail data and explicitly excluding internal-only fields; add seeded and live action/export adapters that reuse continuity auth, take explicit target IDs plus query state, and fail loudly when live action support is unavailable.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceActionTests && bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace-actions.test.js && node scripts/run-tests.mjs people-workspace-export.contract.tsx"`
  - Done when: The shared workspace boundary returns actionable premium descriptors and curated export data from one truthful seam, and the targeted store/live/export contract tests pass.
- [ ] **T03: Wire premium-gated multi-select circle membership actions into people and circles workspace routes** `est:1h 30m`
  - Why: R022 only advances if the shipped workspace can act on real rows, not just describe premium features. This task turns stable row identity into an explicit multi-select bulk-edit workflow while keeping single-person timeline inspection intact.
  - Files: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/circles/page.js`, `web-companion/server.mjs`, `web-companion/app/globals.css`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/src/support/renderPeopleSyncCompanion.js`
  - Do: Add a separate multi-select state keyed by `workspaceRows[].id`, render paid-gated bulk circle add/remove controls and result notices with stable hooks, preserve `selectedPersonId` for detail/timeline focus, and add runnable server action handling that updates explicit selected rows while returning upgrade/attention messaging instead of silent no-op behavior for blocked users.
  - Verify: `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-actions.contract.tsx"`
  - Done when: People and circles routes expose explicit selection, bulk circle edit controls, and structured result or blocking state on the shared workspace shell, with contract tests passing.
- [ ] **T04: Ship the curated CSV download route and close slice verification on the runnable companion** `est:1h 15m`
  - Why: The slice closes on desktop usefulness only when the shipped server can return a real CSV artifact from the same truthful workspace/action boundary.
  - Files: `web-companion/server.mjs`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/circles/page.js`, `web-companion/src/__tests__/people-workspace-export.contract.tsx`, `scripts/verify-m003-s03-workspace-actions.sh`
  - Do: Add a downloadable CSV route with correct content-disposition and explicit selected-row/query handling, surface export CTA/status messaging on people and circles views, keep free/stale upgrade blocking coherent with the shared action contract, and finish the verifier with local server smoke that applies a bulk action, downloads a CSV artifact, and checks its headers and row content.
  - Verify: `bash scripts/verify-m003-s03-workspace-actions.sh`
  - Done when: The named verifier passes end to end, including a runnable server bulk-action smoke and a checked CSV artifact generated from the curated export contract.

## Files Likely Touched

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/people.js`
- `web-companion/lib/data/live-people.ts`
- `web-companion/lib/data/live-people.js`
- `web-companion/lib/data/workspace-actions.ts`
- `web-companion/lib/data/workspace-actions.js`
- `web-companion/src/support/renderPeopleSyncCompanion.ts`
- `web-companion/src/support/renderPeopleSyncCompanion.js`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/page.js`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/app/(app)/circles/page.js`
- `web-companion/src/__tests__/people-live-workspace-actions.test.js`
- `web-companion/src/__tests__/people-workspace-actions.contract.tsx`
- `web-companion/src/__tests__/people-workspace-export.contract.tsx`
- `web-companion/server.mjs`
- `web-companion/app/globals.css`
- `scripts/verify-m003-s03-workspace-actions.sh`
