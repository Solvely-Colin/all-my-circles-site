---
estimated_steps: 5
estimated_files: 8
---

# T03: Build recent people, circles navigation, and richer detail/history surfaces

**Slice:** S02 — Relationship memory model and circles
**Milestone:** M001

## Description

Turn the expanded local model into a real product surface. This task introduces the organization-facing view-model boundary, promotes circles to top-level navigation, renders recent-people and circle list/detail flows, and upgrades person detail to show accumulated relationship context over time.

## Steps

1. Add a dedicated `PeopleOrganizationViewModel` (or equivalently focused boundary) that loads recent contacts, circle summaries, selected circle members, and detail-ready relationship context from the store.
2. Update `RootView` so the app shell clearly exposes Capture, People, and Circles as first-class destinations without destabilizing existing S01 capture entry.
3. Rework `PeopleHomeView` into a recent-people surface that preserves unfinished draft recovery while using the new organization query layer for saved contacts and stable recent ordering.
4. Add `CirclesHomeView` and `CircleDetailView` backed by real local data, with visible member counts, smart/manual labeling, and navigation into member detail.
5. Upgrade `PersonDetailView` to render circle membership, multiple encounters, linked event context, and source captures through stable accessibility identifiers that the new UI tests assert.

## Must-Haves

- [ ] Circles are a real top-level destination with list/detail/member flows backed by local store data.
- [ ] Person detail and recent people show accumulated relationship-memory context rather than only a single encounter row.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
- Manual simulator smoke check if needed: verify Capture / People / Circles tabs exist and a saved person can be opened from recent people and from a circle.

## Observability Impact

- Signals added/changed: Stable UI identifiers for recent rows, circle rows, membership counts, encounter history rows, and event labels.
- How a future agent inspects this: UI tests plus the organization view model’s published state localize whether failures are data-query, navigation, or rendering issues.
- Failure state exposed: Empty circles, wrong member counts, missing history rows, or misordered recent people become visible on deterministic UI surfaces.

## Inputs

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — expanded query/membership/event APIs from T02.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` and `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — failing proof defining the organization shell and view requirements.

## Expected Output

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — organization-specific recent/circle/detail state boundary.
- `AllMyCircles/App/RootView.swift` — top-level navigation exposing Circles alongside Capture and People.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `CirclesHomeView.swift`, `CircleDetailView.swift`, and `PersonDetailView.swift` — real recent/circle/history UI backed by local data.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` and `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — passing proof for the organization surfaces.
