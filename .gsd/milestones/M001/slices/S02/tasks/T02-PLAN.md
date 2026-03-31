---
estimated_steps: 5
estimated_files: 7
---

# T02: Expand the local model and store for circles, events, and recent-people queries

**Slice:** S02 — Relationship memory model and circles
**Milestone:** M001

## Description

Implement the additive local data model that S02 depends on. This task makes circles and events durable SwiftData entities, wires them into finalized contacts and encounters without breaking S01 capture finalization, and exposes store-level queries for recent people, circle summaries, and membership/state inspection.

## Steps

1. Add additive `Circle` and `Event` SwiftData models with stable identifiers, timestamps, and lightweight metadata fields that match S02 scope and D008.
2. Update `Contact` and `Encounter` relationships so contacts can belong to circles and encounters can link to real lightweight events while preserving existing S01 persisted fields and delete-rule intent.
3. Expand `RelationshipMemoryStore` schema and persistence methods to create/fetch circles and events, attach memberships, resolve event reuse, and return recent-contact and circle-summary queries needed by the UI.
4. Keep `finalizeDraft` as the only draft-to-saved boundary while teaching it to create or associate lightweight event objects from draft encounter data and to preserve compatibility with S01 tests.
5. Adjust `CaptureFlowViewModel` only as needed so saved finalized state can refresh against the new store query surfaces without turning the capture object into the long-term organization boundary.

## Must-Haves

- [ ] The local schema is additive and preserves the verified S01 draft-finalize boundary instead of replacing it.
- [ ] The store exposes deterministic queries and persisted metadata for recent people, circles, memberships, and event-linked encounters.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests`
- Confirm the persistence tests prove circle/event storage, membership wiring, smart-rule seed metadata, and recent-order query behavior.

## Observability Impact

- Signals added/changed: Persisted membership counts, event references, last-encounter timestamps, and smart-rule seed metadata become inspectable local state.
- How a future agent inspects this: Store query methods and persistence tests provide the canonical inspection surface for organization-state debugging.
- Failure state exposed: Missing event links, orphaned circle memberships, or incorrect recent-order computation become visible via deterministic store assertions.

## Inputs

- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — failing proof defining the exact model/query contract.
- `AllMyCircles/Features/People/Models/Contact.swift` and `AllMyCircles/Features/People/Models/Encounter.swift` — existing S01 finalized entities to extend additively.

## Expected Output

- `AllMyCircles/Features/People/Models/Circle.swift` — durable circle entity with manual/smart metadata.
- `AllMyCircles/Features/People/Models/Event.swift` — lightweight event entity linked from encounters.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — expanded schema and query/membership/event persistence APIs.
- `AllMyCircles/Features/People/Models/Contact.swift` and `AllMyCircles/Features/People/Models/Encounter.swift` — updated relationships and recency helpers.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — minimal refresh integration with the expanded store.
