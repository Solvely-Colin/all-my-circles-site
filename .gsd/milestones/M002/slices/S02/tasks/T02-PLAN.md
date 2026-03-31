---
estimated_steps: 4
estimated_files: 7
---

# T02: Extend draft provenance and implement source-specific normalizers

**Slice:** S02 — Additional ingestion sources and normalization
**Milestone:** M002

## Description

Expand the draft/source metadata model beyond the original three capture kinds and implement conservative normalizers for email signatures, LinkedIn URLs, and phone-contact selections. This task creates the shared imported-source contract that later UI and persistence work depend on.

## Steps

1. Extend `CaptureEntryPoint`, `SourceCaptureDraft`, and any additive `ContactDraft` metadata so imported sources carry typed provenance, raw source material/reference, confidence, and deterministic import diagnostics.
2. Implement `EmailSignatureImportService` to extract likely identity/contact fields conservatively while keeping the raw signature text inspectable when parsing is incomplete.
3. Implement `LinkedInImportService` for canonicalizing supported LinkedIn profile URL variants and `PhoneContactImportMapper` for mapping selected `CNContact` fields into the shared draft shape without inventing encounter data.
4. Run the normalization-focused tests and tighten the contract until invalid, sparse, and happy-path cases all behave deterministically.

## Must-Haves

- [ ] Imported sources are represented with real new entrypoint/capture kinds and preserved raw source provenance instead of being flattened into `manualQuickAdd`.
- [ ] Email, LinkedIn, and phone-contact normalization stay conservative, expose deterministic diagnostics on imperfect input, and do not weaken shared finalize rules.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests`

## Observability Impact

- Signals added/changed: Typed imported-source provenance, raw source text/reference fields, confidence values, and stable import error diagnostics for invalid or incomplete normalization.
- How a future agent inspects this: Read draft/source metadata through tests and `CaptureFlowViewModel` state to see exactly what the normalizers produced.
- Failure state exposed: Bad LinkedIn variants, weak signature extraction, or sparse phone contacts surface structured import diagnostics rather than disappearing into generic quick-add state.

## Inputs

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` and `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift` — current normalized draft/source boundaries.
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — shared finalize rules that must remain intact.

## Expected Output

- `AllMyCircles/Features/Capture/Models/CaptureEntryPoint.swift`, `AllMyCircles/Features/Capture/Models/ContactDraft.swift`, `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift`, `AllMyCircles/Features/Capture/Services/EmailSignatureImportService.swift`, `AllMyCircles/Features/Capture/Services/LinkedInImportService.swift`, and `AllMyCircles/Features/Capture/Services/PhoneContactImportMapper.swift` — working normalization primitives that make the new tests pass.
