---
id: S01
parent: M003
milestone: M003
provides:
  - Backend-authenticated entitlement snapshot truth, authoritative free-tier contact-limit enforcement, and matched iOS/web plan diagnostics with preserved read continuity over the limit.
requires: []
affects:
  - M003/S02
  - M003/S03
  - M003/S04
  - M003/S05
key_files:
  - backend/schema/sync-schema.sql
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift
  - AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift
  - AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift
  - AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - web-companion/lib/data/people.ts
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/circles/page.tsx
  - scripts/verify-m003-s01-entitlement-contract.sh
key_decisions:
  - Keep the backend entitlement snapshot authoritative; iOS and web normalize from that payload and reject missing entitlement data instead of inferring plan state locally.
  - Enforce the free-tier 20-contact cap only at the store finalize/save boundary so browse/search/detail/circle access to existing data stays available.
  - Recompute finalized-contact usage at the store seam before enforcing or projecting entitlement state, even when a paid or stale snapshot override is present.
  - Derive web plan badge, blocked-create state, and premium-gate messaging from one request-scoped workspace loader per render to avoid drift across people/circles surfaces.
  - Run entitlement-seeded iOS UI scenarios against an in-memory store and preboot the explicit simulator UDID in the slice verifier to keep proof deterministic.
patterns_established:
  - Normalize stale-attention semantics and provider-neutral entitlement fields once across backend schema, iOS models, and web loaders.
  - Project shared entitlement summaries (`planPanel`, `blockedCreate`, `featureGates`, usage/attention metadata) outward from authoritative store/runtime seams rather than view-local heuristics.
  - Mirror the existing sync-status observability pattern for entitlement state with stable attention codes, refresh metadata, and reusable status UI.
  - Treat `.contract.tsx` web tests plus the phase-by-phase verifier script as the authoritative closeout surface for entitlement contract work.
observability_surfaces:
  - `backend/schema/sync-schema.sql` (`entitlement_snapshots`, `entitlement_snapshot_projection`)
  - `RelationshipMemoryStore.StoreError.entitlementBlocked` and `fetchEntitlementSnapshot()`
  - `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift`
  - `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift`
  - `web-companion/lib/data/people.ts` (`getCompanionWorkspaceData`, `planPanel`, `blockedCreate`, `featureGates`)
  - `web-companion/src/support/renderPeopleSyncCompanion.ts`
  - `scripts/verify-m003-s01-entitlement-contract.sh`
drill_down_paths:
  - .gsd/milestones/M003/slices/S01/tasks/T01-SUMMARY.md
  - .gsd/milestones/M003/slices/S01/tasks/T02-SUMMARY.md
  - .gsd/milestones/M003/slices/S01/tasks/T03-SUMMARY.md
  - .gsd/milestones/M003/slices/S01/tasks/T04-SUMMARY.md
  - .gsd/milestones/M003/slices/S01/tasks/T05-SUMMARY.md
duration: 12h 25m
verification_result: passed
completed_at: 2026-03-14 18:26:06 EDT
---

# S01: Entitlement truth and over-limit access contract

**Shipped one authoritative entitlement contract across backend, iOS, and web, enforced the 20-contact free-tier cap at the store finalize boundary, and made plan/usage/attention diagnostics visible without locking users out of existing relationship memory.**

## What Happened

S01 started by locking the entitlement behavior in executable proof instead of prose. The slice added failing-first mobile unit tests, iOS UI tests, web continuity/render contracts, and one named verifier so the work had to prove a stable entitlement vocabulary, over-limit failure code, preserved read/search continuity, and visible diagnostics before any runtime implementation could claim success.

With the proof surface in place, the slice established the backend-authenticated entitlement contract. `backend/schema/sync-schema.sql` now contains additive entitlement snapshot storage and a normalized projection view. Mobile gained a real entitlement model and live client that decode one provider-neutral payload vocabulary, while the web companion now treats entitlement data as required and fails explicitly when it is missing or malformed instead of silently defaulting plan state.

The save-boundary invariant then moved into `RelationshipMemoryStore`. Free users at 20 finalized contacts are now blocked only when they attempt a net-new finalize/save, using a dedicated `entitlement.contact_limit.exceeded` path. The store recomputes finalized-contact usage before enforcement so persisted product truth wins over stale counters, and merge/update/read paths remain usable. `CaptureFlowViewModel` and `PeopleOrganizationViewModel` now project entitlement summary, usage, and blocked-create state directly from that store-owned truth.

From there, the slice made entitlement visible in the shipped iOS app. A dedicated `EntitlementStatusViewModel` / `EntitlementStatusView` pair mirrors the existing sync-style observability model with badge, usage, authority, refresh, and attention metadata. Seeded free-at-limit, paid, and stale scenarios are now deterministic, People shows explicit blocked-create diagnostics without hiding recall or recent people, and the app shell has a reusable plan-status surface future billing work can reuse.

Finally, S01 closed the web surface and the verifier. The web companion now loads one request-scoped workspace snapshot, derives plan panel, blocked-create state, and premium-gate messaging from that shared projection, and renders visible plan diagnostics plus disabled create/export/bulk affordances while keeping people, circles, and recall visible. The final verifier preboots the simulator by UDID, runs every mobile/web phase directly, rejects zero-test false greens, and now passes end to end.

## Verification

Verified across the full slice boundary with:

- `bash scripts/verify-m003-s01-entitlement-contract.sh`
  - `AllMyCirclesTests/EntitlementSnapshotTests`
  - `AllMyCirclesTests/ContactLimitEnforcementTests`
  - `AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
  - `AllMyCirclesUITests/EntitlementAndContactLimitUITests`
  - `web-companion/src/__tests__/people-entitlement-continuity.test.js`
  - `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`
- Task-level proof already recorded in T02-T05 also passed, including the targeted iOS/UI/web selectors and runnable web companion HTTP checks for over-limit entitlement rendering.
- Observability surfaces were confirmed working through the passing verifier, visible iOS entitlement accessibility identifiers exercised by the UI suite, and the web workspace contract tests that read plan panel / blocked-create / feature-gate projection output.

## Requirements Advanced

- R009 — proved authoritative free-tier counting and save-time blocking at 20 contacts, while preserving browse/search/detail access and showing upgrade-facing diagnostics.
- R013 — established provider-neutral premium gate fields and entitlement diagnostics that the paid follow-up inbox can consume later.
- R022 — advanced the web workspace with entitlement-aware plan panels, blocked-create messaging, and preserved people/circles/search continuity over the limit.
- R023 — established one backend-authenticated entitlement snapshot contract projected coherently into backend, iOS, and web surfaces.

## Requirements Validated

- none

## New Requirements Surfaced

- none

## Requirements Invalidated or Re-scoped

- R009, R013, R022, R023 — remained active but were re-scoped in `.gsd/REQUIREMENTS.md` so later slices own final validation (`S02`/`S04`/`S05`) now that S01 has retired the entitlement-contract layer without yet proving real billing-provider ingestion, all-contacts workspace depth, or the follow-up workflow itself.

## Deviations

- Added `AllMyCirclesTests/Entitlements/EntitlementUITestSeederTests.swift` and an entitlement-specific in-memory launch mode even though they were not in the original file list, because deterministic UI proof required isolating seeded entitlement scenarios from simulator residue.
- Updated `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`, `web-companion/server.mjs`, and `web-companion/app/globals.css` during closeout even though they were not all listed in the earlier task plans, because the slice could not close truthfully until the last iOS continuity assertion passed and the runnable web companion showed the shipped entitlement surfaces.

## Known Limitations

- Real Stripe Checkout/Billing Portal and StoreKit purchase/restore ingestion are not part of S01; entitlement truth is authoritative now, but provider reconciliation is still a later-slice job.
- The web workspace is still recent-centric beyond the new entitlement/gating layer; all-contacts queries, advanced search/filter depth, timeline views, bulk edit, export, and reminder workflows remain for S02-S05.
- Entitlement-seeded UIs are deterministic because of the special in-memory launch mode; future changes to launch configuration or app shell structure still need regression coverage from the named verifier.

## Follow-ups

- S02 should replace recent-only workspace reads with all-contacts search/filter/sort/pagination/timeline contracts while reusing the shared web workspace entitlement loader and People-side entitlement summaries.
- S03 should reuse the new `featureGates` / blocked-create contract for paid bulk edit and CSV export entry points rather than inventing new gating copy.
- S05 should feed Stripe and StoreKit events into the same entitlement snapshot, then reuse the existing iOS/web plan-status and refresh/attention surfaces for reconciliation diagnostics.

## Files Created/Modified

- `backend/schema/sync-schema.sql` — added entitlement snapshot storage and normalized projection views.
- `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` — defined the provider-neutral entitlement vocabulary, stale normalization, and shared projection helpers.
- `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` — added hosted entitlement fetch/validation with structured unavailable and invalid-payload failures.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — made contact-limit enforcement authoritative at finalize/save and exposed effective entitlement projection.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — surfaced entitlement-specific blocked-finalize diagnostics to capture flows.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — projected entitlement usage, blocked-create state, and attention metadata alongside existing people/circle/read surfaces.
- `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift` — added the sync-style entitlement status projection and refresh behavior for iOS.
- `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift` — added the reusable iOS plan/attention status UI with stable identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — embedded entitlement status and People-specific blocked-create messaging while keeping read continuity visible.
- `web-companion/lib/data/people.ts` — added the shared workspace loader and derived web plan/blocked-create/feature-gate projection.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — mirrored the entitlement projection into the executable workspace harness.
- `web-companion/app/(app)/people/page.tsx` — rendered plan diagnostics, blocked-create messaging, and preserved People workspace content.
- `web-companion/app/(app)/circles/page.tsx` — rendered matching entitlement diagnostics and locked premium controls while keeping circles visible.
- `scripts/verify-m003-s01-entitlement-contract.sh` — became the authoritative slice closeout command with simulator preboot and zero-test protection.

## Forward Intelligence

### What the next slice should know
- `web-companion/lib/data/people.ts` already exposes `getCompanionWorkspaceData`, `planPanel`, `blockedCreate`, and `featureGates`; S02 should extend that one loader for all-contacts/timeline work instead of building parallel people/circles fetch paths.
- `RelationshipMemoryStore.fetchEntitlementSnapshot()` is the authoritative mobile seam for plan/usage/attention projection; downstream slices should consume that rather than recount contacts or re-derive upgrade copy in view models.
- The seeded entitlement scenarios now cover free-at-limit, paid, and stale states across iOS and web. Reuse them before inventing new fixtures for later premium-gated workspace or follow-up work.

### What's fragile
- The iOS entitlement UI proof depends on stable accessibility identifiers plus a scrollable People layout; shell or card-order changes can break hittability even when the underlying entitlement state is correct.
- The web companion still maintains both TS and runtime JS mirrors for its data/render helpers; changing only one side will desynchronize Node tests and the custom server.

### Authoritative diagnostics
- `bash scripts/verify-m003-s01-entitlement-contract.sh` — the fastest trustworthy answer for whether the entitlement contract, store gate, iOS diagnostics, and web workspace surfaces are all still aligned.
- `backend/schema/sync-schema.sql` and `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` — the canonical entitlement vocabulary and stale-attention normalization boundary.
- `web-companion/lib/data/people.ts` — the request-scoped web entitlement projection actually consumed by the shipped companion routes.

### What assumptions changed
- “Seeded entitlement UI scenarios can safely use the default disk-backed store.” — False; deterministic proof required a dedicated in-memory launch mode because prior simulator data polluted entitlement-focused runs.
- “Web entitlement state can be derived independently on each page/card.” — False; one request-scoped workspace projection was needed to keep plan, blocked-create, and premium-gate messaging coherent within a single render.
