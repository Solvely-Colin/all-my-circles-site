---
estimated_steps: 3
estimated_files: 5
---

# T01: Add failing recall contract tests and seeded recall scenario

**Slice:** S03 — Contextual recall and recent-people experience
**Milestone:** M001

## Description

Create the executable proof harness for S03 before implementation by adding failing persistence, view-model, and UI tests for contextual recall plus a deterministic seeded UI-test scenario rich enough to exercise the promised recall dimensions.

## Steps

1. Add `RelationshipMemoryRecallPersistenceTests` covering typed recall queries across company, circle, event, location, notes, interests/tags metadata, recency ordering, and no-match diagnostics against a real in-memory store.
2. Add `PeopleRecallViewModelTests` covering active query state, recent-vs-results behavior, match reasons, and detail-ready result snapshots composed from the store.
3. Add `ContextualRecallUITests` and extend `UITestSeeder`/`AppLaunchConfiguration` with a deterministic recall scenario used by the People-tab UI flow, keeping the new tests failing on missing runtime implementation rather than broken seeding.

## Must-Haves

- [ ] New S03 tests explicitly name the recall contract and assert behavior for all roadmap dimensions this slice owns or supports.
- [ ] The seeded UI-test scenario contains enough stored data to distinguish recent browsing, contextual filtering, and empty-state diagnostics.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests`
- The command fails because recall implementation is missing or incomplete, not because fixtures, launch arguments, or seed wiring are broken.

## Observability Impact

- Signals added/changed: Planned test assertions for result match reasons, deterministic ordering, and empty-state diagnostics.
- How a future agent inspects this: Read the new test files and use the seeded recall UI path to localize whether failures are at persistence, orchestration, or presentation.
- Failure state exposed: Missing dimensions, bad ranking, absent diagnostics, or broken UI anchors fail in separate test layers.

## Inputs

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — existing recent-contact and circle/event query seams that S03 extends.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — current organization snapshot boundary to compose recall state from.
- `AllMyCircles/App/UITestSeeder.swift` — existing deterministic seed path from S02.
- S03 research and S02 forward intelligence — recall must build on the store/view-model seam and keep UI-test seeding deterministic.

## Expected Output

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — failing contract tests for the recall store boundary.
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — failing orchestration tests for the recall view-model surface.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — failing seeded UI tests for the People-tab recall experience.
- `AllMyCircles/App/UITestSeeder.swift` — deterministic recall fixture data for UI verification.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — launch-argument plumbing for the new seed scenario.