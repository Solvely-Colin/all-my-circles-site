---
estimated_steps: 5
estimated_files: 7
---

# T04: Build the real draft review and finalize experience with recovery diagnostics

**Slice:** S01 — iPhone capture and offline draft loop
**Milestone:** M001

## Description

Finish the slice with the actual review/edit/finalize UI, blocked-save explanations, relaunch recovery behavior, and a minimal saved-person surface that proves the loop works in the real app.

## Steps

1. Build the draft review form with editable identity and encounter fields, confidence display, and processing-state presentation.
2. Add a validation status surface that explains blocked finalize conditions in plain language and updates as the user edits the draft.
3. Wire finalize/save to the shared repository so valid drafts become `Contact`, `Encounter`, and `SourceCapture` records.
4. Add relaunch recovery/resume behavior for unfinished drafts and a minimal people list/detail flow that shows the finalized saved record and preserved encounter context.
5. Make the UI tests pass, then run the full test suite and manual simulator smoke check.

## Must-Haves

- [ ] The app has a real review UI, not a placeholder, for scan and quick-add drafts.
- [ ] Users can see confidence/processing state, understand why finalize is blocked, and finalize successfully once valid.
- [ ] Relaunch recovery and finalized local record presentation both work in the running app.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`
- Manual simulator smoke check covering draft recovery, blocked finalize explanation, and saved-person display.

## Observability Impact

- Signals added/changed: review-screen status panel bound to persisted processing/validation state and finalize success/failure transitions.
- How a future agent inspects this: use the review UI, people list/detail UI, or the passing UI tests to localize where the loop breaks.
- Failure state exposed: unfinished drafts, blocked finalize reasons, and last processing error remain visible after relaunch instead of disappearing.

## Inputs

- `.gsd/milestones/M001/slices/S01/tasks/T03-PLAN.md` — capture pipeline output feeding the review surface.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — executable demo contract for the user-facing loop.

## Expected Output

- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — real review/edit/finalize screen.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — reusable confidence-aware field presentation.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — save-blocking explanation UI.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — minimal saved-people list.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — detail view showing preserved encounter context.
- `AllMyCircles/App/RootView.swift` — runtime composition for capture, recovery, and saved-person flows.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — passing end-user flow verification.
