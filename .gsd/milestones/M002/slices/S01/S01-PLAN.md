# S01: Live backend continuity and proof hardening

**Goal:** Replace the seeded continuity seam with a runtime-selectable live backend path for mobile sync and web read access, while retiring the remaining M001 UI-proof caveats by making capture, recall, and sync verification execute truthfully and pass on the intended surfaces.
**Demo:** A signed-in user can create or update relationship-memory data on iPhone, sync it through the hosted backend adapter, and see the same record in the web companion; targeted and full-surface verification commands execute the intended UI tests and the capture review regressions are green with inspectable sync diagnostics when failures occur.

## Must-Haves

- Real hosted backend and auth/session runtime selection exists behind the existing mobile `SyncBackendClient` seam and web companion data/session seams without breaking the local-first fake/seed paths used for deterministic tests.
- Mobile sync writes and web companion reads target the real backend contract truthfully enough to prove live continuity for the supported S01 entity set, with scope limits explicitly documented where broader schema coverage is deferred.
- Capture review UI regressions are fixed, and the slice defines truthful targeted and broader verification commands that execute the intended capture, recall, and sync tests instead of relying on 0-executed selector success.
- Sync/continuity diagnostics remain inspectable through stable persisted status, failure summaries, and testable failure-path signals so future agents can localize backend/auth/sync problems quickly.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync/LiveSyncBackendClientTests -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability / Diagnostics

- Runtime signals: persisted sync metadata transitions on queued records, explicit live-backend adapter error codes for auth/network/schema failures, and structured continuity verification output from `scripts/verify-s01-live-continuity.sh`.
- Inspection surfaces: mobile sync status UI/view-model state, store-backed sync metadata queries, hosted backend continuity tables defined by `backend/schema/sync-schema.sql`, and web continuity integration test fixtures/assertions.
- Failure visibility: last sync phase, retry count, last attempted timestamp, redacted failure summary, and adapter-specific failure code are all inspectable in tests or UI when continuity fails.
- Redaction constraints: never log raw credentials, tokens, or sensitive freeform contact notes beyond existing redacted failure summaries.

## Integration Closure

- Upstream surfaces consumed: `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`, `web-companion/lib/data/people.ts`, `web-companion/lib/auth/session.ts`, `backend/schema/sync-schema.sql`, existing UI test suites, and existing seed continuity contracts.
- New wiring introduced in this slice: runtime environment/config selection for mobile auth and sync backend implementations, a live mobile backend client behind `SyncBackendClient`, a web data/session adapter that can read live backend state, and an executable live continuity verification script joining mobile sync plus web read proof.
- What remains before the milestone is truly usable end-to-end: additional ingestion sources, conservative repeat-encounter review/enrichment work, and Bento-guided visual refresh for the broader M002 touched surfaces.

## Tasks

- [x] **T01: Add failing live continuity contracts and truthful proof commands** `est:1h`
  - Why: S01 needs an objective stopping condition first so live continuity and UI-proof hardening are driven by failing executable proof instead of prose.
  - Files: `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift`, `web-companion/src/__tests__/people-live-continuity.integration.tsx`, `scripts/verify-s01-live-continuity.sh`, `.gsd/milestones/M002/slices/S01/S01-PLAN.md`
  - Do: Create the mobile live-backend contract tests, web live continuity integration test, and an end-to-end verification script that asserts supported entity sync plus diagnostic failure visibility against the hosted adapter seam; keep the tests failing initially by targeting the not-yet-implemented live runtime path and document the exact targeted/full-surface commands this slice will close.
  - Verify: Run the new targeted test commands and `bash scripts/verify-s01-live-continuity.sh`; confirm they fail for missing live adapter wiring rather than passing vacuously.
  - Done when: New tests and verification script exist, fail for the right missing-live-path reasons, and the slice has an unambiguous truthful proof target.
- [x] **T02: Wire mobile runtime selection and live sync backend diagnostics** `est:2h`
  - Why: The iPhone app currently hardwires fake auth/backend clients, which blocks R019 and prevents truthful mobile-to-backend proof.
  - Files: `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`, `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`
  - Do: Introduce environment-based runtime selection for auth and sync backend clients, implement the live backend client against the hosted schema contract for the S01-supported entity set, preserve fake/test seams for deterministic modes, and surface stable adapter failure codes and timestamps through existing sync diagnostics.
  - Verify: Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync/LiveSyncBackendClientTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests` and confirm the live-backend contract plus sync-status diagnostics assertions pass.
  - Done when: Mobile runtime can choose fake or live backends without breaking local-first behavior, supported records sync through the live adapter, and failure metadata is inspectable through the existing sync status surfaces.
- [x] **T03: Replace seeded web continuity reads with a live adapter path** `est:90m`
  - Why: Web continuity is currently hardcoded to seed snapshots, so even a real mobile sync cannot be observed truthfully in the shipped companion.
  - Files: `web-companion/lib/data/people.ts`, `web-companion/lib/auth/session.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.integration.tsx`
  - Do: Add environment-selected live backend reads behind the existing people data boundary, preserve deterministic seed behavior for current contract tests, document S01 entity coverage limits in the data layer, and assert that auth and continuity failures surface structured errors instead of silent empty states.
  - Verify: Run `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`.
  - Done when: The web companion can read the live continuity dataset via the shared session/data seams, existing seeded tests remain valid, and live-path failures are explicit and test-covered.
- [x] **T04: Fix capture review regressions and lock stable UI verification execution** `est:2h`
  - Why: R020 is still red because capture review tests fail even though recall and sync targeted suites now execute truthfully.
  - Files: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCircles/Features/Capture/Views/CaptureReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleListView.swift`
  - Do: Repair the capture review UI or harness assumptions causing the failing saved-person and recovered-draft assertions, tighten identifiers/seed timing where necessary, and confirm the targeted plus full-surface UI commands execute the intended suites without the old 0-executed caveat.
  - Verify: Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests` and `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests`.
  - Done when: Capture, recall, and sync UI suites execute and pass on the intended simulator, and there is no remaining truthful 0-executed or red-capture caveat for S01 proof.
- [x] **T05: Prove live mobile-to-backend-to-web continuity end to end** `est:90m`
  - Why: S01 is only complete once the real mobile/backend/web path is exercised as one runtime with inspectable diagnostics, not just implemented in isolated pieces.
  - Files: `scripts/verify-s01-live-continuity.sh`, `backend/schema/sync-schema.sql`, `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift`, `web-companion/src/__tests__/people-live-continuity.integration.tsx`, `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`
  - Do: Finish the live continuity script so it seeds or authenticates a test session, drives a supported mobile sync write, verifies hosted persistence and web visibility, and asserts at least one diagnosable failure-path signal; update slice proof notes with any explicit supported-entity boundary that remains inside S01.
  - Verify: Run `bash scripts/verify-s01-live-continuity.sh` and the full verification list in this plan.
  - Done when: The slice has one repeatable command set proving live continuity plus failure visibility across mobile, backend, and web, with no hidden dependency on deterministic seed stand-ins for the claimed S01 demo.

## Files Likely Touched

- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
- `AllMyCircles/Features/Sync/Services/SyncModels.swift`
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCircles/App/UITestSeeder.swift`
- `AllMyCircles/Features/Capture/Views/CaptureReviewView.swift`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/live-people.ts`
- `web-companion/lib/auth/session.ts`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/src/__tests__/people-live-continuity.integration.tsx`
- `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift`
- `scripts/verify-s01-live-continuity.sh`
- `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`