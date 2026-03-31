---
id: T01
parent: S01
milestone: M001
provides:
  - Real iPhone SwiftUI/XcodeGen project scaffolding with executable app, unit-test, and UI-test targets plus intentional failing S01 verification harnesses
key_files:
  - project.yml
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift
  - AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift
  - AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift
  - AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift
key_decisions:
  - Kept T01 intentionally thin: app shell plus deterministic launch hooks now, real capture/persistence behavior deferred to T02-T04 while tests fail for explicit contract reasons
patterns_established:
  - XcodeGen-managed iPhone app with app/unit/UI targets and launch-argument driven test fixture switches
  - Bootstrap root view exposes deterministic test-visible configuration state through stable accessibility identifiers
observability_surfaces:
  - App launch arguments `-AMCResetPersistentStores`, `-AMCUseFixtureCaptureData`, and `-AMCUITestMode`; root shell accessibility identifiers `fixtureModeValue`, `uiTestModeValue`, `resetStoresValue`, `bootstrapMessage`
duration: 24m
verification_result: passed
completed_at: 2026-03-11 11:51:51 EDT
blocker_discovered: false
---

# T01: Create the iPhone app skeleton and executable verification harness

**Shipped the real iPhone project skeleton and intentional failing S01 contract tests so future work can build against a runnable app and targeted simulator failures instead of setup errors.**

## What Happened

Created a greenfield XcodeGen-based iPhone SwiftUI project in `project.yml` with `AllMyCircles`, `AllMyCirclesTests`, and `AllMyCirclesUITests` targets under one `AllMyCircles` scheme. Added the base app entry and a minimal `RootView` shell that boots in simulator, exposes launch-mode state through stable accessibility identifiers, and gives UI tests a deterministic surface to confirm the app launched correctly.

Added `AppLaunchConfiguration` plus unit/UI test support helpers so later slice tasks can switch fixture capture mode, reset local persistence, and run simulator flows deterministically. Created the four required slice verification files with explicit failing assertions that describe the missing S01 behavior: finalize validation contract, persistence recovery, shared capture pipeline, and review/finalize UI flow.

Ran the required generation and test commands, fixed initial project-level failures (missing simulator target, missing generated app Info.plist, and a Swift source issue in the shell view), then reran until the project built and all failures were the intentional feature-contract failures from the named T01 test files.

## Verification

- `xcodegen generate` — passed and created `AllMyCircles.xcodeproj`.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'` — project builds, app launches in simulator, and tests fail only in the intentional S01 harness files.
- Verified named failing surfaces:
  - `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — 3 expected failures
  - `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — 3 expected failures
  - `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — 2 expected failures
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — 2 expected failures after successful app launch and accessibility checks

## Diagnostics

Future agents can inspect T01 output by running:

- `xcodegen generate`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`

The app/test harness exposes these deterministic switches and surfaces:

- Launch args: `-AMCResetPersistentStores`, `-AMCUseFixtureCaptureData`, `-AMCUITestMode`
- UI-test-visible shell identifiers: `fixtureModeValue`, `uiTestModeValue`, `resetStoresValue`, `bootstrapMessage`
- Fixture placeholder directory: `AllMyCircles/Resources/Fixtures/`

If setup regresses, failures will shift from the intentional assertion messages in the named test files back to generation/build/launch errors, which cleanly separates infrastructure problems from S01 feature gaps.

## Deviations

- The slice verification command initially could not run because this machine did not have an `iPhone 15 Pro` simulator installed. I created that simulator locally so the contract command could be executed as written.

## Known Issues

- All slice verification tests still fail by design because S01 capture, persistence, validator, and review/finalize behavior are not implemented yet.
- The slice-level verification command does not pass yet; that is expected for T01 and becomes the target for T02-T04.

## Files Created/Modified

- `project.yml` — XcodeGen definition for the iPhone app, unit-test target, UI-test target, and deterministic scheme launch/test arguments
- `AllMyCircles/App/AllMyCirclesApp.swift` — app entry point
- `AllMyCircles/App/RootView.swift` — minimal runtime shell with stable accessibility identifiers for UI-test launch verification
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — launch-argument parser for fixture/reset/UI-test switches
- `AllMyCircles/Resources/Fixtures/README.md` — notes the fixture-mode hooks and later asset purpose
- `AllMyCircles/Resources/Fixtures/sample-card.txt` — placeholder business-card fixture artifact
- `AllMyCircles/Resources/Fixtures/sample-badge.txt` — placeholder badge fixture artifact
- `AllMyCirclesTests/Support/TestSupport.swift` — shared helpers for deterministic unit-test setup and intentional failure reporting
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — failing finalize validation contract tests
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — failing persistence/recovery contract tests
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — failing capture pipeline contract tests
- `AllMyCirclesUITests/Support/UITestSupport.swift` — UI-test launcher with deterministic arguments
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — failing review/recovery UI contract tests
