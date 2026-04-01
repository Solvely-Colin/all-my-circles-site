---
estimated_steps: 4
estimated_files: 6
---

# T03: Ship the People-tab recall experience on the real app shell

**Slice:** S03 — Contextual recall and recent-people experience
**Milestone:** M001

## Description

Turn the recall contract into a real user-facing People-tab experience that preserves recovery and recent browsing, exposes contextual search/filtering with stable UI identifiers, and routes result selection into the existing person-detail surface.

## Steps

1. Add recall-oriented state/actions to the People-side view-model so the People tab can switch between recent browsing and contextual results without duplicating store logic in views.
2. Update `PeopleHomeView` to present the recovery row, recent people section, recall query input, filter affordances, result rows, match diagnostics, and empty-state messaging in one coherent flow.
3. Reuse `PersonDetailView` and existing detail snapshots for result navigation so recall rows open the same durable detail surface used elsewhere in the app.
4. Add and stabilize UI identifiers in the running app, then make `ContextualRecallUITests` pass against the seeded recall scenario.

## Must-Haves

- [ ] The running app exposes a real People-tab recall flow with recent people, query/filter controls, result rows, empty state, and detail navigation.
- [ ] Recovery from S01 remains visible and functional; S03 does not bury or remove the unfinished-draft entrypoint.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests`
- The UI test proves result discovery and empty-state diagnostics from the seeded People tab, then opens a real person detail from a recall result.

## Observability Impact

- Signals added/changed: Stable accessibility identifiers for recall query entry, filters, result rows, match-reason labels, and empty-state surfaces.
- How a future agent inspects this: Run the seeded UI tests or inspect the People-tab UI state directly in the simulator with deterministic identifiers.
- Failure state exposed: Broken recall composition, missing rows, or absent empty-state diagnostics fail through specific UI anchors instead of broad visual guesses.

## Inputs

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — recall-ready People state from T02.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recent-people plus recovery shell from S02.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — seeded UI contract to satisfy.
- S02 summary forward intelligence — keep the People tab as the recall surface and preserve deterministic UI-test seeding.

## Expected Output

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — real People-tab recall UI.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — user-facing recall state/actions used by the view.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — any small detail-surface adjustments needed for recall-driven navigation or diagnostics.
- `AllMyCircles/App/RootView.swift` — updated composition if the shared People view-model wiring changes.
- `AllMyCircles/App/AllMyCirclesApp.swift` — runtime injection updates if the People-tab recall state needs app-level composition.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — passing app-shell recall proof.