---
estimated_steps: 4
estimated_files: 7
---

# T03: Wire mobile capture entrypoints and shared draft review for imported sources

**Slice:** S02 — Additional ingestion sources and normalization
**Milestone:** M002

## Description

Expose the new source types through real capture UI and route them through the shared draft-review flow so users can actually use the new imports in the app. This task closes the user-facing part of R011 and R012.

## Steps

1. Add real capture-home entrypoints for Email Signature, LinkedIn URL, and Phone Contacts while preserving the existing business-card, badge, and quick-add flows.
2. Extend `CaptureFlowViewModel` to invoke the new import services/mappers, create drafts with typed source provenance, and reuse the existing review-navigation path.
3. Add or adapt lightweight input UI for pasted signatures, LinkedIn URLs, and phone-contact selection/permission handling, keeping the review screen as the shared editing/finalization destination.
4. Update `DraftReviewView` to show source-aware guidance, confidence, and import diagnostics for imported sources while preserving explicit encounter-context validation and save blocking.

## Must-Haves

- [ ] Users can start all three new imports from the real capture UI and land in the shared draft review flow with normalized imported data.
- [ ] Phone-contact permission and sparse-import states are handled visibly and conservatively; imported drafts still require encounter context before save.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`

## Observability Impact

- Signals added/changed: Stable accessibility identifiers and review-state signals for imported-source entrypoints, permission messaging, source badges, and validation guidance.
- How a future agent inspects this: Exercise the new UI tests or inspect `CaptureFlowViewModel` draft state after each import path.
- Failure state exposed: Permission denial, invalid URL input, or weak signature parsing remain visible in UI review state instead of silently failing or skipping review.

## Inputs

- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` and `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the real user-facing seams that must host the new source flows.
- `T02` normalization contract — imported-source services and provenance fields that the UI must wire into the shared draft path.

## Expected Output

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/QuickAddView.swift`, `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`, and `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — working in-app imported-source flows backed by the shared review pipeline.
