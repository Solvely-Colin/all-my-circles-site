---
estimated_steps: 3
estimated_files: 4
---

# T01: Add failing proof for circles, events, and organization flows

**Slice:** S02 — Relationship memory model and circles
**Milestone:** M001

## Description

Create the executable proof for S02 before implementation. This task adds the failing unit and UI tests that define the slice boundary: circles and events must persist as real local entities, recent people and circle organization must be queryable, and the app must expose circles/history flows through stable UI anchors.

## Steps

1. Add `RelationshipMemoryModelPersistenceTests` covering additive SwiftData persistence for circles, events, contact-circle membership, encounter-event linkage, recent-contact ordering, and smart-rule seed metadata.
2. Add `PeopleOrganizationViewModelTests` covering the query/orchestration layer that will power recent people, circle summaries, circle members, and detail-ready encounter history from the real store.
3. Add `CirclesAndHistoryUITests` plus any minimal shared UI-test support updates needed to seed fixture/local data and assert top-level Circles navigation, recent-people visibility, circle detail membership, and multi-encounter person detail output.

## Must-Haves

- [ ] New S02 tests compile and fail because circles/events/organization behavior is not implemented yet, not because the harness is broken.
- [ ] The tests name the exact accessibility identifiers, query surfaces, and persisted relationships that the implementation must satisfy.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
- Confirm the failures point to missing S02 behavior such as absent models, queries, or UI surfaces.

## Observability Impact

- Signals added/changed: Stable test assertions for persisted membership/event links, recent ordering, circle counts, and detail-history UI identifiers.
- How a future agent inspects this: Run the targeted xcodebuild command and read the failing assertion names to localize which S02 contract is still broken.
- Failure state exposed: Missing circle models, broken query wiring, absent navigation targets, or incomplete detail/history rendering become explicit failing proofs.

## Inputs

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — current S01 persistence boundary to extend rather than replace.
- `AllMyCircles/App/RootView.swift` and existing People/detail views — current navigation and UI anchors the new tests must preserve or intentionally extend.

## Expected Output

- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — failing contract tests for circles/events/recents persistence.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — failing orchestration/query tests for recent people and circles.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — failing end-to-end UI proof for circles-first navigation and accumulated history.
- `AllMyCirclesUITests/Support/UITestSupport.swift` — any support helpers required to seed and launch the app for the new UI proof.
