# S01: Entitlement truth and over-limit access contract

**Goal:** Establish one backend-authenticated entitlement snapshot and contact-limit contract so free users can keep browsing/searching existing relationship data after reaching 20 contacts, while iOS and web render the same plan state, usage, and attention diagnostics from backend truth.
**Demo:** A signed-in free user reaches the 20-contact limit, sees an explicit blocked-create explanation instead of silently creating contact 21, can still open people/circles/search results on both iOS and web, and sees matching plan-status surfaces sourced from one backend entitlement snapshot with stable attention codes and refresh metadata.

## Must-Haves

- A backend-authenticated entitlement snapshot exists with normalized plan tier, authority/source label, contact usage counters, refresh timestamps, stable attention/error codes, and forward-compatible feature gates for follow-up/workspace premium actions.
- `RelationshipMemoryStore` enforces the free-tier contact limit at the authoritative finalize/save boundary with a stable over-limit failure code while preserving reads, recall/search, people detail, and circles access for existing data.
- iOS projects entitlement truth into durable user-visible status surfaces and blocked-create messaging using the existing sync-style observability pattern rather than hidden local heuristics.
- Web workspace routes consume the same explicit entitlement payload, render plan/usage diagnostics plus blocked-create or locked-upgrade messaging, and keep people/circles/search data visible while over limit.
- Verification proves both happy-path and failure-path behavior across backend contract validation, iOS store/view-model/UI surfaces, web snapshot/page rendering, and one slice-level verification script.

## Requirement Coverage

- **R022 — Web workspace for management, export, and bulk operations** *(primary slice owner in M003/S01)*: advanced here by the entitlement-aware workspace read/gate contract, visible plan-status surfaces, and preserved browse/search behavior while blocked from new contact creation.
- **R009 — Pricing foundation with free habit loop and paid expansion** *(supporting slice)*: advanced here by authoritative free-tier counting, blocked-create enforcement at 20 contacts, and preserved access to existing relationship memory after the limit.
- **R013 — Follow-up reminders and inbox workflow** *(supporting slice)*: advanced here by establishing provider-neutral premium gate fields and entitlement diagnostics that later paid follow-up entry points will consume.
- **R023 — Shared billing and entitlement model across iOS and web** *(supporting dependency for later primary ownership)*: advanced here by defining one backend-authenticated entitlement snapshot and projecting it coherently into both iOS and web surfaces.

## Decomposition Reasoning

This slice is grouped around risk retirement, not technology layers in isolation. The highest launch risk is entitlement drift and habit-loop damage, so the plan starts by fixing the stopping condition in executable tests before adding any runtime code. From there, the order follows the truth boundary outward: backend snapshot contract first, authoritative store enforcement second, then iOS and web projection work last. That ordering keeps the same normalized entitlement model flowing through every surface instead of letting mobile or web invent their own plan semantics.

The key product-risk choice is to block creation at the authoritative finalize/save seam while preserving read/search/detail/circle access. That protects the free habit loop from punitive lockout and avoids fragile UI-only gating. Verification therefore centers on contract and integration proof, not screenshots alone: failing-first unit/UI/web tests define the entitlement payload, over-limit failure codes, and preserved-access semantics; later tasks make those exact tests pass and close the slice with one script that exercises backend contract, mobile projections, and web rendering together.

Observability is planned as a first-class slice deliverable because entitlement drift will otherwise become a silent support problem. The plan deliberately mirrors the existing sync-status vocabulary: stable attention codes, last refresh timestamps, authority/source labels, and visible plan/usage panels on both iOS and web. That gives future agents clear inspection surfaces when billing-provider wiring arrives in later slices.

Five tasks is the right size here because each task closes one boundary contract in one context window: proof, backend contract, store enforcement, iOS projection, and web projection/closeout. Splitting further would create bookkeeping-only tasks; merging further would hide the critical wiring points that must stay explicit for later slices.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift` — asserts normalized entitlement snapshot decoding/derivation, stable attention codes, feature-gate flags, and refresh metadata handling from backend-authenticated payloads.
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` — asserts free finalize blocks contact 21 with a stable entitlement error while existing contacts, recall/search, and detail queries remain available.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` — asserts People projections expose usage counts, blocked-create state, and entitlement summaries without collapsing existing people/circle data.
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — exercises seeded free-at-limit, paid, and stale-entitlement states in the real app UI and proves blocked-create plus diagnostics copy are visible.
- `web-companion/src/__tests__/people-entitlement-continuity.test.js` — asserts live entitlement snapshot validation, structured error codes, and no-store backend reads for web runtime truth.
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` — asserts workspace rendering keeps people/circles/search visible while plan-status and blocked-create surfaces reflect the entitlement snapshot.
- `bash scripts/verify-m003-s01-entitlement-contract.sh`

## Observability / Diagnostics

- Runtime signals: normalized entitlement tier/source, contact usage counts, allowed feature gates, last refresh/success timestamps, stale age, and stable attention/error codes including over-limit, stale snapshot, backend unavailable, and reconciliation pending.
- Inspection surfaces: backend entitlement tables/views in `backend/schema/sync-schema.sql`, iOS `EntitlementStatusView` / People blocked-create state, web workspace plan panel/banner rendering, the new entitlement-focused unit/UI/web tests, and `bash scripts/verify-m003-s01-entitlement-contract.sh`.
- Failure visibility: blocked finalize exposes a durable entitlement failure code instead of a generic validation error; stale or unavailable backend snapshots remain visible in mobile/web status surfaces with last-refresh context; web live payload validation fails explicitly instead of silently defaulting missing entitlement data.
- Redaction constraints: do not expose raw Stripe receipts, StoreKit transactions, bearer tokens, or provider payload blobs in diagnostics; only normalized plan state, counts, timestamps, and redacted codes/summaries may surface.

## Integration Closure

- Upstream surfaces consumed: `backend/schema/sync-schema.sql`, `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `AppLaunchConfiguration`, `RootView`, `SyncStatusViewModel` / `SyncStatusView` patterns, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, and existing authenticated web render helpers.
- New wiring introduced in this slice: backend entitlement schema/view contract, mobile entitlement runtime + snapshot decoding, store-owned over-limit enforcement, iOS entitlement status and blocked-create UI projection, web entitlement snapshot validation, and workspace plan-status / blocked-create rendering.
- What remains before the milestone is truly usable end-to-end: real Stripe Checkout/Portal and StoreKit purchase-provider ingestion into the backend snapshot, relationship-aware follow-up inbox/workflows, workspace bulk/export/advanced-search depth, and final cross-surface assembled upgrade proof in S02-S04.

## Tasks

- [x] **T01: Add failing proof for entitlement snapshot, over-limit blocking, and cross-surface diagnostics** `est:1h`
  - Why: S01 is a contract slice; failing-first proof must define the backend snapshot shape, authoritative over-limit behavior, and the exact user-visible diagnostics before implementation starts.
  - Files: `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift`, `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift`, `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`, `web-companion/src/__tests__/people-entitlement-continuity.test.js`, `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`, `scripts/verify-m003-s01-entitlement-contract.sh`
  - Do: Create failing unit, UI, and web tests that encode provider-neutral entitlement snapshot fields, stable attention/error codes, free-tier finalize blocking at 20 contacts, preserved read/search access while over limit, and explicit plan-status / blocked-create messaging on both iOS and web; add a slice verification script that runs the direct suite selectors and web tests phase by phase.
  - Verify: `bash scripts/verify-m003-s01-entitlement-contract.sh`
  - Done when: The intended S01 snapshot, limit, diagnostics, and cross-surface rendering behavior are captured in real executable tests that fail for missing implementation rather than harness gaps.
- [x] **T02: Implement backend entitlement schema and runtime snapshot contract** `est:1h 30m`
  - Why: The rest of S01 depends on one backend-authenticated source of entitlement truth; without the schema and normalized payload contract, iOS and web will drift.
  - Files: `backend/schema/sync-schema.sql`, `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift`, `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift`, `web-companion/src/__tests__/people-entitlement-continuity.test.js`
  - Do: Extend the backend schema with entitlement snapshot storage/projection fields for tier, authority/source, usage, refresh metadata, and stable attention codes; add mobile snapshot models plus a live client/runtime selection seam; extend the web companion snapshot and payload validation so entitlement data is required and fetched with request-fresh semantics instead of inferred defaults.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementSnapshotTests && bash -lc "cd web-companion && npm test -- --runInBand people-entitlement-continuity"`
  - Done when: Backend-authenticated entitlement payloads decode into normalized mobile/web models, missing or invalid entitlement data fails with stable codes, and the new contract tests pass.
- [x] **T03: Enforce the contact-limit invariant at the store and projection boundary** `est:1h 30m`
  - Why: R009 and R022 fail if the contact cap is only a disabled button; the authoritative save path and people projections must agree on what is blocked and what remains usable.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift`, `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift`
  - Do: Add a store-owned entitlement gate failure for contact-limit enforcement at finalize/save, count only finalized contacts toward the free limit, keep recent people/detail/recall/circle queries readable while over limit, and project blocked-create plus usage metadata into capture/people view-model state instead of relying on view-local logic.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
  - Done when: Free users cannot finalize contact 21, paid or upgraded entitlement snapshots lift the block, and People/capture projections still return existing saved data with explicit blocked-create state.
- [x] **T04: Add iOS entitlement status and blocked-create surfaces using seeded diagnostics** `est:1h 15m`
  - Why: S01 must produce real iOS user-facing progress, not just backend/store logic; the app needs a durable plan-status surface and visible blocked-create explanation patterned after Sync.
  - Files: `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift`, `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`
  - Do: Mirror the `SyncStatusViewModel` / `SyncStatusView` pattern for entitlement state, add seeded free-at-limit/paid/stale-entitlement scenarios, wire the entitlement panel into the app shell plus People/create-entry surfaces, and surface actionable blocked-create copy with stable accessibility identifiers for UI proof.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests`
  - Done when: The real iOS app shows consistent plan status, usage, last-refresh, and attention information, and the over-limit path is visibly blocked with explicit explanation while existing data remains accessible.
- [x] **T05: Render web workspace entitlement panels, blocked-create messaging, and close slice verification** `est:1h 15m`
  - Why: R022 is the slice’s primary requirement, so the web workspace must truthfully render the same entitlement contract and visibly preserve browsing/search while over limit.
  - Files: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/lib/data/people.ts`, `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`, `web-companion/src/__tests__/people-entitlement-continuity.test.js`, `scripts/verify-m003-s01-entitlement-contract.sh`
  - Do: Extend the server-rendered workspace helpers/pages to include plan badge, usage counts, refresh diagnostics, and a visible disabled "Add contact" / upgrade surface sourced from the entitlement snapshot; keep people/circles/search results readable when over limit; and finish the slice by making the verification script green across mobile unit/UI and web tests.
  - Verify: `bash scripts/verify-m003-s01-entitlement-contract.sh`
  - Done when: Web people/circles routes show the same entitlement truth as iOS, a blocked-create control is visibly explained from backend entitlement state, existing workspace reads remain usable over limit, and the full slice verification list passes.

## Files Likely Touched

- `backend/schema/sync-schema.sql`
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCircles/App/RootView.swift`
- `AllMyCircles/App/UITestSeeder.swift`
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift`
- `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`
- `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift`
- `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift`
- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift`
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift`
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/live-people.ts`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/src/support/renderPeopleSyncCompanion.ts`
- `web-companion/src/__tests__/people-entitlement-continuity.test.js`
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`
- `scripts/verify-m003-s01-entitlement-contract.sh`
