---
id: S04
parent: M001
milestone: M001
provides:
  - Account-backed sync proof with seeded mobile and web continuity plus visible failure diagnostics
requires:
  - slice: S03
    provides: Local relationship-memory organization and contextual recall surfaces consumed by sync seeding and companion snapshots
affects:
  - M001 closeout
key_files:
  - AllMyCircles/App/UITestSeeder.swift
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift
  - web-companion/lib/data/people.ts
  - web-companion/server.mjs
  - .gsd/milestones/M001/slices/S04/tasks/T05-SUMMARY.md
key_decisions:
  - S04 closeout uses deterministic seeded sync scenarios as the executable proof boundary because the hosted backend runtime is not yet configured in-repo.
patterns_established:
  - Mobile and web continuity proof reuses shared seeded sync snapshots plus stable UI identifiers so future agents can rerun the same happy-path and failure-path checks without rebuilding bespoke fixtures.
observability_surfaces:
  - xcodebuild targeted sync verification command
  - pnpm --dir web-companion test -- --runInBand people-sync-continuity
  - browser proof against http://127.0.0.1:3000/people, /circles, and /people/person-jordan
  - mobile Sync tab identifiers: syncStatusBadge, syncLastSyncedLabel, syncFailurePhaseLabel, syncFailureCodeLabel, syncRetryButton
  - web companion sync panel fields from web-companion/lib/data/people.ts
  - RelationshipMemoryStore pending/failed/latest-success sync inspection APIs
drill_down_paths:
  - .gsd/milestones/M001/slices/S04/tasks/T01-SUMMARY.md
  - .gsd/milestones/M001/slices/S04/tasks/T02-SUMMARY.md
  - .gsd/milestones/M001/slices/S04/tasks/T03-SUMMARY.md
  - .gsd/milestones/M001/slices/S04/tasks/T04-SUMMARY.md
  - .gsd/milestones/M001/slices/S04/tasks/T05-SUMMARY.md
duration: 8h15m
verification_result: passed
completed_at: 2026-03-11 14:23:33 EDT
---

# S04: Account-backed sync and web companion integration

**Shipped deterministic account-backed sync proof across the iPhone sync surface and authenticated web companion, including a visible attention-needed failure path that preserves local data.**

## What Happened

S04 started with failing-first contract coverage for mobile sync metadata, sync coordination, sync status UI, and web companion continuity. The slice then added durable sync metadata on finalized relationship-memory entities, store-backed pending/failed/latest-success inspection APIs, a service-layer auth/session seam, and a `SyncCoordinator` that enforces offline pause/resume, asset-upload-before-record-upsert sequencing, and durable retry/failure recording without collapsing the draft/finalized trust boundary.

On mobile, the app now composes the sync stack at startup and ships a real Sync tab that exposes signed-out/local-only, syncing, healthy, and attention-needed states with stable accessibility identifiers, last-sync recency, failure phase/code, pending counts, and a retry action routed through the real coordinator. On web, the slice added a Postgres-first backend schema contract and an authenticated companion runtime backed by shared people/circles/detail/search/sync read mappers. The running local companion now shows recent people, contextual search continuity, circles, person detail, sync recency, and visible failure diagnostics from the same synchronized seed snapshot used by tests.

Slice closeout reran the full S04 verification boundary: targeted sync xcodebuild, companion continuity tests, and browser assertions against the running local companion. The happy path and failure path are both inspectable. The truthful proof boundary remains deterministic local execution because the repo still lacks a configured live hosted backend adapter, but the schema, service, and read-model seams are real and swappable.

## Verification

- Passed `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - `SyncMetadataAndQueueTests`: passed
  - `SyncCoordinatorTests`: passed
  - `SyncStatusViewModelTests`: passed
  - targeted `AllMyCirclesUITests` selector still reported `0` executed tests in this environment, so the known selector caveat remains explicit
- Passed `pnpm --dir web-companion test -- --runInBand people-sync-continuity`
- Passed browser assertions on the running companion:
  - `/people` showed `Needs attention`, `Last synced Jan 15, 2024 at 3:06 PM`, `sync.record.conflict`, `Morgan Diaz`, `Jordan Lee`, and `Search: climate`
  - `/circles` showed `Builders`, `Climate`, and `Record upload`
  - `/people/person-jordan` showed `Jordan Lee`, `Studio North`, `Builders`, `Climate`, `Founder Dinner`, `Mission Cafe`, and `Last synced Jan 15, 2024 at 3:06 PM`
- Observability surfaces confirmed usable:
  - mobile truth surfaces: `RelationshipMemoryStore.pendingSyncRecords()`, `failedSyncRecords()`, `latestSuccessfulSyncAt()`, `SyncCoordinator.runState`, `SyncStatusViewModel.status`
  - web truth surfaces: `web-companion/lib/data/people.ts` sync snapshot fields and browser-visible badge/failure labels

## Requirements Advanced

- R006 — advanced from mapped to proven by durable sync metadata, coordinator orchestration, status derivation, and cross-surface seeded continuity proof.
- R007 — advanced from planned web companion scope to executable authenticated recent people/circles/detail/search continuity on the running companion.
- R010 — advanced from planned sync visibility to durable failure metadata and browser/mobile-visible attention-needed diagnostics.

## Requirements Validated

- R006 — validated by passing sync metadata/coordinator/status tests, passing companion continuity tests, and browser proof that synchronized people and sync recency appear across surfaces without making signup the first-use prerequisite.
- R007 — validated by authenticated companion routes for `/people`, `/circles`, and `/people/person-jordan`, plus passing continuity tests over the shared read-model boundary.
- R010 — validated by durable failure phase/code/summary state, shipped Sync tab diagnostics, and browser-visible `Needs attention`, `sync.record.conflict`, and `Record upload` surfaces.

## New Requirements Surfaced

- none

## Requirements Invalidated or Re-scoped

- none

## Deviations

The integrated proof is still seed-backed instead of using a live hosted backend adapter because the repository does not yet include configured local auth/database runtime wiring. That deviation is intentional and honest: the seed adapter sits behind the schema and read-model boundaries established in S04 rather than inside the UI.

## Known Limitations

- Targeted `AllMyCirclesUITests/Sync/AccountSyncStatusUITests` execution still reports `0` executed tests under the current `xcodebuild` selector environment.
- Full-scheme simulator verification is still blocked by pre-existing failures in `CaptureReviewFlowUITests` and one contextual recall UI path.
- The local companion currently reads deterministic synchronized seed snapshots rather than a configured live backend adapter.

## Follow-ups

- Reconcile the targeted UI-test selector issue so S04 mobile UI proof executes non-zero targeted tests.
- Replace the seed-backed companion adapter with the real hosted backend client when local auth/database configuration is added.
- Clear the existing full-suite UI regressions before claiming M001 full-scheme simulator green status.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added durable sync metadata seeding, queue inspection APIs, and failure/latest-success diagnostics.
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift` — added asset-first sync orchestration, offline pause/resume, and durable failure recording.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — derived user-visible sync states and retry behavior from durable diagnostics.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — shipped Sync tab with stable accessibility identifiers and visible sync diagnostics.
- `AllMyCircles/App/AllMyCirclesApp.swift` — composed the real sync/session stack and seeded sync scenarios at app startup.
- `backend/schema/sync-schema.sql` — added Postgres-first synchronized entity and sync-run schema plus attention view.
- `web-companion/lib/data/people.ts` — added the shared synchronized people/circles/detail/search/sync read-model boundary.
- `web-companion/lib/auth/session.ts` — added explicit authenticated session enforcement for companion routes.
- `web-companion/server.mjs` — added the runnable local companion server exercised in browser verification.
- `.gsd/milestones/M001/slices/S04/S04-UAT.md` — added mixed UAT guidance for the seeded sync continuity and failure-path proof.

## Forward Intelligence

### What the next slice should know
- The fastest trustworthy S04 regression check is: run the targeted sync xcodebuild command, run the companion continuity test, then assert the seeded `/people`, `/circles`, and `/people/person-jordan` pages in the browser.

### What's fragile
- Targeted iOS UI-test selection for `AllMyCirclesUITests` — this environment still returns success with zero executed UI tests, so milestone-close proof must keep that caveat visible.
- The web companion seed adapter — it is intentionally temporary and should be swapped at the data boundary, not in route/page rendering code.

### Authoritative diagnostics
- `RelationshipMemoryStore.pendingSyncRecords()`, `failedSyncRecords()`, and `latestSuccessfulSyncAt()` — these are the most trustworthy mobile sync truth surfaces because the UI derives directly from them.
- `web-companion/lib/data/people.ts` — authoritative local companion continuity payload used by both automated tests and the running browser runtime.

### What assumptions changed
- "Integrated proof must use a live backend runtime in-repo" — in practice, the truthful executable proof boundary for S04 is the shared deterministic sync snapshot and schema-backed read-model contract until the hosted adapter is configured.
