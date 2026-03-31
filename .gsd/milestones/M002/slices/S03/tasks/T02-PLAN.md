---
estimated_steps: 5
estimated_files: 5
---

# T02: Implement store-backed candidate matching and conditional finalize

**Slice:** S03 — Review quality, conservative matching, and memory enrichment
**Milestone:** M002

## Description

Make `RelationshipMemoryStore` the authoritative matching boundary by adding persisted draft-side candidate metadata and a conditional finalize path that either auto-merges, requires confirmation, or preserves a new contact while keeping encounter/source history intact.

## Steps

1. Extend `ContactDraft` with persisted matching fields for candidate summaries, match confidence band, selected merge action, and attention/error state without overloading imported-source confidence.
2. Add store APIs that compute conservative candidates from existing contacts using identity/contact fields, imported provenance/diagnostics, and recent encounter context.
3. Replace the current always-new `finalizeDraft(id:)` behavior with a conditional finalize branch that auto-merges only at high confidence, blocks unresolved ambiguity, and supports explicit keep-as-new behavior.
4. Ensure merge finalization appends encounter and source-capture records to the surviving contact instead of replacing history, and persist merge outcome diagnostics that can be projected later.
5. Make the matching and persistence tests pass without weakening conservative thresholds or hiding failure states.

## Must-Haves

- [ ] Matching confidence is distinct from extraction/import confidence, and ambiguous cases stay confirmation-first.
- [ ] Merge finalization preserves existing contact identity plus all old/new encounters and source captures with durable outcome diagnostics.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`
- Matching tests prove candidate ranking and ambiguity behavior; persistence tests prove merge vs keep-separate outcomes and saved continuity.

## Observability Impact

- Signals added/changed: Persisted candidate summaries, selected merge decision, match confidence/attention state, and merge outcome metadata.
- How a future agent inspects this: Fetch the draft or contact through `RelationshipMemoryStore` and inspect the persisted matching/outcome fields used by tests and UI.
- Failure state exposed: Unresolved ambiguity remains a stable stored state with a code/decision surface instead of a transient UI-only condition.

## Inputs

- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` — failing-first contract for candidate ranking, ambiguity, and auto-merge thresholds.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — failing persistence expectations for merge/new outcomes and history preservation.
- D005 / S03 research — silent merges are unacceptable; the store owns identity truth.

## Expected Output

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — persisted draft-side matching and decision fields.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — candidate lookup and conditional finalize/merge behavior.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — store-facing hooks for loading persisted match state during review.
- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` — passing matching contract tests.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — passing persistence proof for merge/new outcomes.
