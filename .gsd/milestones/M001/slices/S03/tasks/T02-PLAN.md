---
estimated_steps: 4
estimated_files: 6
---

# T02: Implement store-backed contextual recall and match diagnostics

**Slice:** S03 — Contextual recall and recent-people experience
**Milestone:** M001

## Description

Build the real local recall contract at the persistence boundary, including any additive persisted metadata needed for interests/tags, deterministic ranking, and structured match diagnostics that future UI and tests can reuse.

## Steps

1. Introduce typed recall query/result models and add any minimal persisted fields needed so interests/tags are first-class stored data instead of implied-only metadata.
2. Extend `RelationshipMemoryStore` with deterministic recall fetch methods that search contacts, encounters, circles, events, company, notes, and recency while preserving local-first behavior.
3. Generate stable match metadata and empty-result diagnostics so tests and future agents can inspect which dimensions matched and why a query returned nothing.
4. Wire the new store contract into the People organization/read-model layer without moving filtering into SwiftUI views, then update the new tests until the persistence and orchestration layers pass.

## Must-Haves

- [ ] Every roadmap recall dimension for S03 is represented either by a dedicated persisted field or a deterministic store query path that the tests exercise.
- [ ] Result ordering and match reasons are explicit and testable rather than hidden in ad hoc array filtering.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests`
- The tests prove both happy-path recall matches and at least one empty/no-match diagnostic path.

## Observability Impact

- Signals added/changed: Typed recall result metadata, deterministic ranking inputs, and no-match diagnostic reasons at the store/view-model boundary.
- How a future agent inspects this: Query the new store methods directly in tests or inspect recall state through the view-model snapshots.
- Failure state exposed: Missing matched dimensions, unexpected ordering, or no-match reason regressions become assertion failures instead of opaque UI behavior.

## Inputs

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — the contract to satisfy.
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — orchestration expectations for recent vs recall result state.
- `AllMyCircles/Features/People/Models/Contact.swift` and `Encounter.swift` — current persisted people/context schema from S01/S02.
- S03 research — avoid hand-rolled view filtering and preserve encounter-aware recency.

## Expected Output

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — store-backed recall query and diagnostic APIs.
- `AllMyCircles/Features/People/Models/Contact.swift` — additive persisted fields if needed for tags/interests recall.
- `AllMyCircles/Features/People/Models/Encounter.swift` — additive persisted fields if needed for encounter-level recall metadata.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — recall-ready read-model composition built on the store contract.
- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — passing recall persistence proof.
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — passing orchestration proof.