# S04: Account-backed sync and web companion integration — UAT

**Milestone:** M001
**Written:** 2026-03-11

## UAT Type

- UAT mode: mixed
- Why this mode is sufficient: S04 spans durable mobile sync state, service-layer orchestration, and a running authenticated web companion, so truthful acceptance requires both artifact-backed verification and live runtime/browser checks.

## Preconditions

- The iPhone app test target builds successfully.
- The seeded sync scenarios remain available through `UITestSeeder` / app launch configuration.
- The local web companion is running at `http://127.0.0.1:3000`.
- The synchronized seed snapshot in `web-companion/lib/data/people.ts` is unchanged or intentionally updated alongside the assertions.

## Smoke Test

Open `http://127.0.0.1:3000/people` and confirm the page shows `Needs attention`, `Last synced Jan 15, 2024 at 3:06 PM`, `sync.record.conflict`, and recent people including `Jordan Lee`.

## Test Cases

### 1. Happy-path synchronized continuity

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`.
2. Run `pnpm --dir web-companion test -- --runInBand people-sync-continuity`.
3. Open `http://127.0.0.1:3000/people`.
4. Navigate to `/circles` and `/people/person-jordan`.
5. **Expected:** sync metadata/coordinator/status tests pass, the continuity test passes, the web companion shows recent people, circles, Jordan Lee detail, and `Last synced Jan 15, 2024 at 3:06 PM`.

### 2. Failure-path visibility without silent data loss

1. Open `http://127.0.0.1:3000/people` against the seeded failure scenario.
2. Confirm the page shows `Needs attention` and `sync.record.conflict`.
3. Open `/circles`.
4. **Expected:** the companion still shows synchronized data while exposing failure context including `Record upload`; failure visibility is present without the people/circle/detail data disappearing.

## Edge Cases

### Targeted UI-test selector caveat

1. Inspect the `xcodebuild` output for the `AllMyCirclesUITests` bundle.
2. **Expected:** if the environment still reports `0` executed UI tests for the targeted selector, treat that as a known verification caveat rather than silent proof that the Sync tab UI executed.

## Failure Signals

- `pendingSyncRecords()` or `failedSyncRecords()` no longer align with the visible sync state.
- `/people` loads without sync badge/failure code/recency labels.
- `/circles` or `/people/person-jordan` fails to show seeded synchronized content.
- The continuity test fails or the browser-visible data no longer matches the seeded sync snapshot.
- The mobile sync command fails unit tests around asset-upload ordering, retry metadata, or local-only draft exclusion.

## Requirements Proved By This UAT

- R006 — proves users can remain local-first and later see account-backed synchronized continuity through passing sync tests plus browser-visible seeded sync state.
- R007 — proves the web companion is meaningful by exercising recent people, circles, contextual search continuity, and person detail on the running authenticated companion.
- R010 — proves sync failure visibility through `Needs attention`, `sync.record.conflict`, and `Record upload` while synchronized data remains inspectable.

## Not Proven By This UAT

- A real hosted backend adapter with live auth/database round-trips.
- Non-seeded production sync behavior across an actual remote account session.
- Full milestone-wide UI-suite health outside the S04 sync boundary.

## Notes for Tester

The current truthful proof boundary is deterministic local execution. The running companion and tests consume the same shared synchronized seed model. Keep the known targeted UI-test selector caveat explicit when evaluating the mobile UI portion of S04.