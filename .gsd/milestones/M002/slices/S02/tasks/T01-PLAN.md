---
estimated_steps: 4
estimated_files: 4
---

# T01: Add failing proof for additional ingestion normalization and UI flows

**Slice:** S02 — Additional ingestion sources and normalization
**Milestone:** M002

## Description

Create the executable proof surface for S02 before implementation by adding failing unit, persistence, and UI tests for email-signature import, LinkedIn URL import, and phone-contact import. This makes the slice stop condition explicit and prevents the work from drifting into ad hoc ingestion helpers without verified user-facing behavior.

## Steps

1. Add `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` covering conservative signature parsing, LinkedIn URL canonicalization, device-contact mapping, and deterministic invalid/sparse-input diagnostics.
2. Add `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` asserting each new source creates a draft with the right `captureEntryPoint`, `sourceCapture.captureKind`, raw source provenance, confidence, and shared finalize blockers.
3. Add `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` plus `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` to prove imported drafts persist through the existing save path and the real capture UI exposes the new entrypoints and review flow.
4. Run the new targeted test commands and confirm they fail for missing S02 behavior or missing source metadata rather than malformed harness setup.

## Must-Haves

- [ ] New unit, persistence, and UI tests assert the real S02 normalization and imported-source review contract and fail against the current limited three-source runtime.
- [ ] The new UI proof includes at least one failure-path assertion for invalid or sparse imports and keeps encounter-context save blocking explicit.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`

## Observability Impact

- Signals added/changed: Expected import error/validation assertions, typed imported-source provenance assertions, and stable UI identifiers for new capture entrypoints and review diagnostics.
- How a future agent inspects this: Run the targeted S02 test files directly to see whether normalization, draft creation, persistence, or UI flow is broken.
- Failure state exposed: Invalid LinkedIn URLs, sparse signatures, phone-contact mapping gaps, and missing encounter-context handling become explicit failing assertions instead of silent quick-add fallback.

## Inputs

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — current draft-first orchestration seam the tests must pin.
- `.gsd/milestones/M002/slices/S02/S02-RESEARCH.md` — source-specific constraints, especially provenance preservation and encounter-context requirements.

## Expected Output

- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, and `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — failing executable proof surfaces for the full S02 contract.
