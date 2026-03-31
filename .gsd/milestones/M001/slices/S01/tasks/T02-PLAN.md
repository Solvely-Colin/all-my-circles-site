---
estimated_steps: 5
estimated_files: 8
---

# T02: Implement the local draft/finalized data model and shared validator

**Slice:** S01 — iPhone capture and offline draft loop
**Milestone:** M001

## Description

Define the persistent local model boundary for drafts versus finalized records, then implement the shared validator and repository behavior that every capture path will rely on.

## Steps

1. Add SwiftData models for `ContactDraft`, `EncounterDraft`, and `SourceCaptureDraft` with capture type, timestamps, confidence, processing state, and failure fields.
2. Add finalized SwiftData models for `Contact`, `Encounter`, and `SourceCapture` with encounter context preserved as its own entity rather than flattened onto contact.
3. Implement a persistence/repository layer that creates drafts, updates draft state, reloads unfinished drafts, and finalizes drafts into stable records.
4. Implement the shared finalize validator that enforces the save rule and returns stable, inspectable failure reasons.
5. Run the targeted unit tests and make the validator plus persistence tests pass.

## Must-Haves

- [ ] Draft and finalized entities are both persisted locally and survive relaunch-style store recreation.
- [ ] The shared validator enforces one save rule used by all capture flows.
- [ ] Finalization writes separate `Contact`, `Encounter`, and `SourceCapture` records and preserves source-capture metadata.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/DraftFinalizeValidatorTests -only-testing:AllMyCirclesTests/DraftPersistenceRecoveryTests`
- Targeted assertion review in the passing tests for failure reasons and relaunch recovery behavior.

## Observability Impact

- Signals added/changed: persistent draft processing state, validation failure reasons, and last-error metadata on draft records.
- How a future agent inspects this: inspect SwiftData-backed repository results through tests or draft review UI bindings.
- Failure state exposed: invalid finalize attempts and processing problems become stable structured state instead of ephemeral view-only messages.

## Inputs

- `.gsd/milestones/M001/slices/S01/tasks/T01-PLAN.md` — test file names and failing assertions to satisfy.
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — executable contract for save-rule behavior.

## Expected Output

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — persistent contact-draft model.
- `AllMyCircles/Features/Capture/Models/EncounterDraft.swift` — persistent encounter-draft model.
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift` — persistent source-capture draft model.
- `AllMyCircles/Features/People/Models/Contact.swift` — finalized contact model.
- `AllMyCircles/Features/People/Models/Encounter.swift` — finalized encounter model.
- `AllMyCircles/Features/People/Models/SourceCapture.swift` — finalized source capture model.
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — shared save-rule logic with stable failure reasons.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — create/update/recover/finalize persistence wiring.
