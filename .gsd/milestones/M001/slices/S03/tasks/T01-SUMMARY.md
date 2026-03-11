---
id: T01
parent: S03
milestone: M001
provides:
  - failing recall contract tests across persistence, view-model orchestration, and People-tab UI plus a deterministic contextual-recall seed scenario
key_files:
  - AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift
  - AllMyCirclesTests/People/PeopleRecallViewModelTests.swift
  - AllMyCirclesUITests/People/ContextualRecallUITests.swift
  - AllMyCircles/App/UITestSeeder.swift
  - AllMyCircles/Core/Support/AppLaunchConfiguration.swift
  - AllMyCircles.xcodeproj/project.pbxproj
key_decisions:
  - Added recall tests as compile-failing contract tests against the intended store/view-model API so T02/T03 can implement toward an executable spec.
  - Typed UI-test seed scenarios in AppLaunchConfiguration now gate deterministic seeding for both circles/history and contextual recall.
patterns_established:
  - Recall behavior is specified in three layers: store contract, PeopleOrganizationViewModel orchestration, and seeded UI anchors.
  - Seeded UI scenarios must be rich enough to distinguish recent browsing, contextual filtering, and empty-state diagnostics.
observability_surfaces:
  - failing store/view-model/UI assertions for match reasons, deterministic ordering, filters, and empty-state diagnostics
duration: 1h
verification_result: passed
completed_at: 2026-03-11T13:24:00-04:00
blocker_discovered: false
---

# T01: Add failing recall contract tests and seeded recall scenario

**Added failing S03 recall contract tests and a deterministic contextual-recall UI seed path.**

## What Happened

Created the three S03 proof files before runtime implementation:

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` defines the intended store recall contract over company, circle, event, location, notes, interests metadata, recency ordering, filters, and no-match diagnostics.
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` defines the intended PeopleOrganizationViewModel orchestration contract for query state, recent-vs-results visibility, result match reasons, detail-ready snapshots, filters, and empty-state messaging.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` defines the intended People-tab recall UI flow and stable anchors for query input, filters, result rows, and empty-state diagnostics.

Extended deterministic seeding so UI tests can launch into a recall-rich dataset without runtime recall implementation:

- `AllMyCircles/App/UITestSeeder.swift` now supports both existing `circlesAndHistory` data and a new `contextualRecall` dataset containing recent people, circle membership, founder-dinner/event overlap, location overlap, and note/interest-rich data.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` now parses typed UI-test seed scenarios instead of raw strings.
- `AllMyCirclesUITests/Support/UITestSupport.swift` now exposes the new `contextualRecall` scenario.

Also updated `AllMyCircles.xcodeproj/project.pbxproj` so the new test files are actually compiled by the unit/UI test targets.

## Verification

Ran:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesUITests/ContextualRecallUITests`

Observed outcome:

- Build initially failed because the new test files were not yet in the Xcode project; fixed by wiring them into `project.pbxproj`.
- Final run fails for the expected reason: missing recall implementation on `PeopleOrganizationViewModel` (missing recallQuery / recallResults / filter orchestration APIs), not broken seeding or launch-argument wiring.
- The deterministic seed path and launch plumbing compile successfully.

## Diagnostics

A future agent can inspect recall intent and failure boundaries here:

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — store API contract and ranking/match-reason expectations
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — view-model state contract and empty-state diagnostics
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — UI anchors and end-to-end recall expectations
- `AllMyCircles/App/UITestSeeder.swift` — seeded contextual recall dataset used for UI verification

Current failure signal is compile-time and localized: `PeopleOrganizationViewModel` does not yet expose the recall state and operations the contract expects.

## Deviations

- Added `AllMyCircles.xcodeproj/project.pbxproj` updates even though the task plan did not list it explicitly, because the new tests had to be included in the test targets for verification to be meaningful.
- Used `-only-testing:AllMyCirclesUITests/ContextualRecallUITests` for the concrete xcodebuild run because that matches the actual target/test naming in this project; the inlined plan path-style selector does not resolve in the current Xcode project layout.

## Known Issues

- `RelationshipMemoryRecallPersistenceTests.swift` also targets store APIs (`fetchContacts(matching:)`, recall diagnostics/result types) that do not exist yet, but the current build stops earlier at the missing view-model surface. Those missing store APIs remain intentional contract failures for T02.
- Existing unrelated UI test files still emit Swift concurrency warnings; they did not block this task.

## Files Created/Modified

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — new failing persistence-level recall contract tests
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — new failing view-model recall orchestration tests
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — new failing seeded People-tab recall UI tests
- `AllMyCircles/App/UITestSeeder.swift` — added deterministic contextual recall seed scenario and scenario switch
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — added typed UI-test seed scenario parsing
- `AllMyCirclesUITests/Support/UITestSupport.swift` — added `contextualRecall` launch helper enum case
- `AllMyCircles.xcodeproj/project.pbxproj` — wired new test files into unit/UI test targets
