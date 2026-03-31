---
estimated_steps: 4
estimated_files: 4
---

# T01: Add failing proof for conservative matching and merge outcomes

**Slice:** S03 — Review quality, conservative matching, and memory enrichment
**Milestone:** M002

## Description

Define S03’s truthful stopping condition before implementation by adding failing-first tests for store-backed candidate matching, ambiguous-review attention state, explicit merge vs keep-separate decisions, and preserved encounter/source history after save.

## Steps

1. Create `ContactDraftMatchingTests.swift` to codify candidate ranking, high-confidence auto-merge eligibility, and ambiguous confirmation-first behavior at the store boundary.
2. Extend `CaptureFlowAdditionalSourcesTests.swift` so the draft flow must expose match candidates, persisted decision state, and blocked finalize behavior when ambiguity is unresolved.
3. Extend `ImportedSourcePersistenceTests.swift` with merge-path assertions proving encounter/source history is appended to an existing contact and keep-separate behavior still creates a new record.
4. Extend `AdditionalIngestionSourcesUITests.swift` with review-flow assertions for visible match cards, explicit merge/keep-separate controls, and stable ambiguous-review messaging.

## Must-Haves

- [ ] The tests name the concrete S03 behaviors: auto-merge only at high confidence, confirmation-first for ambiguous candidates, and preserve-as-new as an explicit supported path.
- [ ] At least one test asserts a diagnostic/attention signal, not just the happy-path save outcome.

## Verification

- New and extended test files compile into the existing test targets and fail for the intended missing S03 behavior rather than for unrelated harness issues.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`

## Observability Impact

- Signals added/changed: Expected persisted match confidence, attention state, and merge-decision signals become explicit in tests before runtime wiring exists.
- How a future agent inspects this: Read the new matching test file and the extended capture/persistence/UI assertions to see the intended boundary contract.
- Failure state exposed: Ambiguous drafts without a user decision must fail visibly in tests instead of silently saving.

## Inputs

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — current persisted draft state with imported-source diagnostics but no matching fields yet.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — current always-create-new finalize path that S03 must replace with conditional merge/new behavior.
- S03 research: matching must be store-owned, conservative, and preserve encounter/source history with inspectable diagnostics.

## Expected Output

- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` — failing-first matching contract tests for candidate ranking and merge confidence behavior.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — extended draft-flow assertions for visible match review state and blocked ambiguous finalize behavior.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — extended persistence proof for merge vs keep-separate outcomes.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — extended UI proof for explicit review decisions and trust cues.
