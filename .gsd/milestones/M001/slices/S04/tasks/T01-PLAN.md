---
estimated_steps: 5
estimated_files: 8
---

# T01: Add failing sync contract and companion continuity tests

**Slice:** S04 — Account-backed sync and web companion integration
**Milestone:** M001

## Description

Define S04 with executable tests before implementation. This task adds failing iPhone unit/UI tests and web companion tests that lock the sync metadata contract, reconnect behavior, sync-state visibility, and synchronized recent-people/circle/detail/search continuity.

## Steps

1. Add new iPhone unit tests for sync metadata, queue behavior, reconnect/resume, and sync status state derivation.
2. Add a new iPhone UI test that exercises signed-out/local-only, healthy sync, and attention-needed sync surfaces through seeded scenarios.
3. Add a seeded sync scenario path to the existing UI-test seeding boundary so the tests can launch into deterministic success and failure states.
4. Add a web companion continuity test that asserts authenticated recent people, circles, person detail, contextual search, and sync status render from synchronized data.
5. Wire the new test files into project configuration and verify both iPhone and web commands fail because S04 runtime code does not exist yet.

## Must-Haves

- [ ] Tests explicitly assert that drafts remain local-only while finalized entities require durable sync metadata and inspectable failure state.
- [ ] Tests cover both happy-path continuity and one failure-path diagnostics surface across mobile or web.
- [ ] Test failures point to missing sync/web functionality, not missing harness wiring.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `pnpm --dir web-companion test -- --runInBand people-sync-continuity`

## Observability Impact

- Signals added/changed: Named assertions for sync phase, failure code, pending counts, and sync visibility become the first durable contract for S04 diagnostics.
- How a future agent inspects this: Run the targeted xcodebuild and web test commands to see which sync boundary is still missing.
- Failure state exposed: Missing or incorrect sync metadata, missing UI state, and missing web continuity all fail with targeted test assertions.

## Inputs

- `project.yml` — existing XcodeGen target wiring for app, tests, and UI tests.
- `AllMyCircles/App/UITestSeeder.swift` — existing deterministic seed pattern from S02 and S03.
- S03 summary forward intelligence — preserve the existing People/recall read-model seam and do not invent a new recall contract for web.

## Expected Output

- `AllMyCirclesTests/Sync/SyncMetadataAndQueueTests.swift` — failing sync metadata contract tests.
- `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift` — failing reconnect/resume and asset-upload sequencing tests.
- `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift` — failing mobile sync-state derivation tests.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — failing mobile sync UI tests.
- `web-companion/src/__tests__/people-sync-continuity.test.tsx` — failing web continuity test.
- `project.yml` and `package.json` — updated to run the new tests.
