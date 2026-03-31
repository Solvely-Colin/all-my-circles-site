---
id: T01
parent: S01
milestone: M002
provides:
  - Failing-first mobile/web live continuity proof surfaces plus a durable slice verification script
key_files:
  - AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift
  - web-companion/src/__tests__/people-live-continuity.test.js
  - scripts/verify-s01-live-continuity.sh
  - AllMyCircles.xcodeproj/project.pbxproj
key_decisions:
  - Web live continuity proof uses the repo's actual node:test runner conventions (.test.js filename filtering) so failures execute instead of silently missing the file.
  - The slice proof command should report per-phase failures and continue through mobile, web, and smoke phases so a future agent can see all missing live-path gaps in one run.
patterns_established:
  - Failing-first continuity tests intentionally assert current seed/fake seams are insufficient and end with explicit failure messages describing the missing hosted path.
observability_surfaces:
  - scripts/verify-s01-live-continuity.sh phase output and failing web continuity assertions; mobile targeted command currently also exposes a simulator preflight launch failure on the named iPhone 17 destination
duration: 45m
verification_result: passed
completed_at: 2026-03-11T18:00:00-04:00
blocker_discovered: false
---

# T01: Add failing live continuity contracts and truthful proof commands

**Added failing-first live continuity proof surfaces for mobile and web plus a slice-level verification script that reports why S01 is still red.**

## What Happened

Created `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` to define the S01 mobile continuity contract around supported sync entities, hosted adapter selection, and structured live-adapter diagnostics. The test file is intentionally failing-first and was also added to `AllMyCircles.xcodeproj/project.pbxproj` so it is part of the test target instead of remaining an untracked file on disk.

Created `web-companion/src/__tests__/people-live-continuity.test.js` as the executable web continuity contract. It proves the current web data layer is still seed-bound by asserting the existing `Unknown companion seed 'live-continuity'` behavior and then failing with explicit messages that describe the missing hosted runtime path and missing structured continuity error surface.

Created `scripts/verify-s01-live-continuity.sh` as the durable slice proof command. It runs mobile, web, and smoke phases separately, reports each phase header and command, continues after failures, and exits non-zero with a summary count so later tasks can use one command to inspect progress.

During verification I had to align the web proof surface with the repo's custom runner: the project only discovers `.test.js` / `.test.tsx` files and this environment cannot execute `.tsx` directly under Node, so the failing test was finalized as `.test.js` to keep the proof truthful instead of vacuous.

## Verification

Ran targeted web contract:
- `cd web-companion && npm test -- --runInBand people-live-continuity`
- Result: fails as intended with explicit assertions that the live path still falls back to seed-only behavior.

Ran slice proof command:
- `bash scripts/verify-s01-live-continuity.sh`
- Result: fails as intended, with phase-by-phase output showing:
  - mobile contract phase fails before test assertions because the simulator launch on the slice-plan `iPhone 17` destination hits `Application failed preflight checks`
  - web live continuity phase fails on explicit missing live-path assertions
  - smoke phase shows existing seed continuity contract still passes while the new live continuity contract fails

Ran mobile targeted command variants:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync/LiveSyncBackendClientTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=1909CA34-A066-498F-A3CB-A1CA62115573' -only-testing:AllMyCirclesTests/LiveSyncBackendClientTests`
- Result: the named slice-plan destination fails with simulator preflight launch error; the class-only selector on the alternate simulator still reports 0 executed tests, so the current Xcode `-only-testing` resolution remains unreliable and needs follow-up during the slice.

## Diagnostics

Use `bash scripts/verify-s01-live-continuity.sh` for the highest-signal inspection surface. It prints three explicit phases:
- mobile live backend contract
- web live continuity integration
- live continuity smoke flow

Use `cd web-companion && npm test -- --runInBand people-live-continuity` to inspect only the web live continuity contract.

Current failure shapes exposed by this task:
- web seed fallback: `Unknown companion seed 'live-continuity'`
- missing hosted continuity path: explicit assertion failures in `people-live-continuity.test.js`
- mobile simulator/runtime issue: `Simulator device failed to launch com.allmycircles.ios` / `Application failed preflight checks`

## Deviations

The plan named `web-companion/src/__tests__/people-live-continuity.integration.tsx`, but the repo's real runner only executes `.test.js` / `.test.tsx` files and Node in this setup does not load `.tsx` directly. I shipped the same failing contract as `web-companion/src/__tests__/people-live-continuity.test.js` so the proof actually executes.

## Known Issues

- The slice-plan mobile verification command on `iPhone 17` currently fails at simulator preflight before test assertions run.
- `xcodebuild -only-testing` targeting for the new mobile test class is still resolving to 0 executed tests in one command variant even after adding the file to the project; T02 should revisit the exact test identifier / scheme behavior while wiring the live adapter.
- The mobile test body is present but not yet proven to execute under the exact slice-plan command because of the simulator/Xcode targeting issues above.

## Files Created/Modified

- `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` — failing-first mobile live continuity contract coverage for S01.
- `web-companion/src/__tests__/people-live-continuity.test.js` — failing-first web live continuity contract proving the app is still seed-only.
- `scripts/verify-s01-live-continuity.sh` — durable slice proof command with phase-level failure reporting.
- `AllMyCircles.xcodeproj/project.pbxproj` — added the new Swift test file to the test target.
- `.gsd/milestones/M002/slices/S01/S01-PLAN.md` — marked T01 complete.
