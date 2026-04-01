---
estimated_steps: 5
estimated_files: 4
---

# T03: Wire review UI decisions and trust cues into the real draft flow

**Slice:** S03 — Review quality, conservative matching, and memory enrichment
**Milestone:** M002

## Description

Expose the new store-backed matching state in the real capture review experience so users can see candidate matches, understand why the draft is ambiguous or safe to merge, and explicitly choose merge or keep-separate before saving.

## Steps

1. Extend `CaptureFlowViewModel` to load/store match candidates, selected merge action, and review attention state as part of the live draft flow.
2. Update `DraftReviewView` to show a separate matching section with candidate cards, confidence/attention copy, and stable controls for merge, auto-merge confirmation visibility, and keep-as-new.
3. Ensure finalize CTA behavior reflects unresolved ambiguity truthfully: high-confidence auto-merge explains itself, ambiguous cases block or warn until a choice is made, and keep-separate stays explicit.
4. Update draft-flow tests to assert the view model exposes the correct review state and decisions across imported-source paths.
5. Update UI tests to exercise at least one ambiguous review path end to end using existing deterministic import fixtures.

## Must-Haves

- [ ] Review UI separates import/extraction trust cues from match trust cues so users know what is uncertain.
- [ ] Ambiguous repeat-encounter drafts cannot save silently; the user must see and resolve the merge decision in the real review flow.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
- UI tests assert stable identifiers for candidate cards/actions and visible ambiguous-review messaging.

## Observability Impact

- Signals added/changed: Real review UI now reflects persisted match candidates, confidence bands, selected decisions, and attention state.
- How a future agent inspects this: Open Review Draft or run the capture/UI tests to inspect whether the draft exposes candidate cards, decision controls, and blocking text.
- Failure state exposed: Ambiguous review remains user-visible and test-visible instead of disappearing inside finalize logic.

## Inputs

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — current draft orchestration boundary that already owns imported-source review state.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — existing review surface with provenance/diagnostics that must gain real match decision controls.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` / `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — failing-first S03 review expectations.

## Expected Output

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — real review-state wiring for match candidates and user decisions.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — visible matching/trust UI with stable test identifiers.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — passing draft-flow assertions for review state.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — passing end-to-end review-decision UI proof.
