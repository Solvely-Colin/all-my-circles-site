---
id: T03
parent: S02
milestone: M001
provides:
  - Added the organization view-model boundary and top-level People/Circles UI surfaces, but the UI test seed path is still not hydrating circles in the launched app.
key_files:
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCircles/App/UITestSeeder.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
key_decisions:
  - The new organization UI reads through a dedicated PeopleOrganizationViewModel instead of binding People/Circles screens directly to CaptureFlowViewModel state.
patterns_established:
  - Recent people and person detail now consume snapshot-style detail data with stable accessibility identifiers for history and membership rows.
observability_surfaces:
  - Stable identifiers for recent rows, circle rows, circle counts, member rows, and person-detail history rows; UITestSeeder scenario hook in AppLaunchConfiguration.
duration: 1h25m
verification_result: failed
completed_at: 2026-03-11T12:54:00-04:00
blocker_discovered: false
---

# T03: Build recent people, circles navigation, and richer detail/history surfaces

**Added the organization view-model/UI scaffolding for recent people, circles, and richer person detail, but T03 is not actually complete because the Circles UI test still fails in the seeded launch path.**

## What Happened

Implemented a dedicated `PeopleOrganizationViewModel` that exposes recent-person summaries, circle summaries, members, and detail snapshots. Reworked `PeopleHomeView` to show a recent-people surface while preserving draft recovery. Added `CirclesHomeView` and `CircleDetailView`, promoted Circles to a top-level tab in `RootView`, and upgraded `PersonDetailView` to render memberships plus encounter history rows with stable accessibility identifiers.

Also added a launch-argument-based UI test seeder hook (`uiTestSeedScenario`) and an app-side `UITestSeeder` intended to seed the `circlesAndHistory` scenario at startup.

The unit-level organization view-model proof passes, but the UI scenario still launches into a state where `organizationViewModel.circleSummaries` is empty, so the Circles UI test fails on `circlesSummaryCountLabel == "1 circle"`.

## Verification

Failed / partial verification:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
  - `PeopleOrganizationViewModelTests` passed
  - `CirclesAndHistoryUITests` failed because `circlesSummaryCountLabel` rendered `0 circles` instead of `1 circle`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
  - failed with the same seeded-launch issue

Slice-level verification was not completed because T03 remains incomplete.

## Diagnostics

To resume quickly:

1. Inspect the launch seeding path in:
   - `AllMyCircles/App/AllMyCirclesApp.swift`
   - `AllMyCircles/App/UITestSeeder.swift`
   - `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
2. Confirm the seed scenario actually survives app launch and populates the same store instance read by `RootView`/`PeopleOrganizationViewModel`.
3. Re-run:
   - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
4. If needed, inspect whether `PeopleOrganizationViewModel.refresh()` is racing or reading before seeding is committed.

## Deviations

- Added an app-side UI test seeding hook (`UITestSeeder`) because the existing codebase had launch arguments for seed scenarios but no runtime implementation that consumed them.

## Known Issues

- `CirclesAndHistoryUITests` still fails: the seeded launch path shows `0 circles`.
- T03 should not be considered shipped yet; slice verification remains blocked on the UI path.

## Files Created/Modified

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — added the organization-focused recent/circle/detail boundary.
- `AllMyCircles/App/RootView.swift` — added the Circles tab and shared organization refresh trigger.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — reworked People into a recent-people surface with recovery preserved.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — added memberships and multi-encounter history identifiers.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — added circles list surface and summary count identifier.
- `AllMyCircles/Features/People/Views/CircleDetailView.swift` — added circle member detail surface.
- `AllMyCircles/App/UITestSeeder.swift` — added startup seeding for the circles/history UI scenario.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — added parsing for the UI test seed scenario argument.
- `AllMyCircles/App/AllMyCirclesApp.swift` — wired startup seeding attempt into app launch.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — exposed the store for organization-view-model composition.
- `AllMyCirclesTests/Support/TestSupport.swift` — updated launch configuration construction for the new seed argument.
- `AllMyCircles.xcodeproj/project.pbxproj` — added new source files to the app target.
