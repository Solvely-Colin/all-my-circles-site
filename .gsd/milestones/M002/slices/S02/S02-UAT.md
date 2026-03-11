# S02: Additional ingestion sources and normalization — UAT

**Milestone:** M002
**Written:** 2026-03-11

## UAT Type

- UAT mode: artifact-driven
- Why this mode is sufficient: The slice plan explicitly marks human UAT as not required, and the shipped behavior is covered by executable normalization, persistence, UI, and hosted-continuity proof that exercises the real runtime surfaces touched by S02.

## Preconditions

- Xcode and the iPhone 17 simulator are available.
- The repo builds in its current generated-project configuration.
- Hosted-continuity regression inputs used by `scripts/verify-s01-live-continuity.sh` remain configured as they were for S01.

## Smoke Test

Run:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`

This confirms the three new import entrypoints appear in the real app and that imported drafts still hit shared review with save blocked until encounter context exists.

## Test Cases

### 1. Email signature import normalizes conservatively and stays inside shared review

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
2. Inspect the passing cases covering email-signature parsing and UI review flow.
3. **Expected:** A pasted signature produces a normalized draft with preserved raw source, imported-source provenance, stable confidence/diagnostics, and save remains blocked without encounter context.

### 2. LinkedIn URL import canonicalizes supported URLs and exposes deterministic invalid guidance

1. Re-run the targeted command above or just `-only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`.
2. Inspect the passing LinkedIn normalization and invalid-URL UI cases.
3. **Expected:** Supported `/in/...` URLs canonicalize cleanly; unsupported LinkedIn paths produce a deterministic visible error message/code instead of silently falling back.

### 3. Phone-contact import preserves source reference and saved provenance

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`.
2. Inspect the passing phone-contact review and persistence cases.
3. **Expected:** Selected contact data maps conservatively into the shared draft model, retains a contact reference and imported-source provenance, and still requires encounter context before save.

### 4. Imported-source changes do not regress the hosted continuity boundary

1. Run `bash scripts/verify-s01-live-continuity.sh`.
2. **Expected:** Mobile live backend contract, web live continuity integration, and live continuity smoke flow all pass after the S02 ingestion changes.

## Edge Cases

### Sparse email signature

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests`.
2. **Expected:** Sparse signatures produce `signature_too_sparse` plus stable missing-data diagnostics instead of invented person/company/contact fields.

### Unsupported LinkedIn profile path

1. Run the LinkedIn invalid-input UI or normalization cases from the targeted suite.
2. **Expected:** The app shows deterministic unsupported-path guidance and keeps the failure visible in review/import state.

### Name-only phone contact

1. Run `-only-testing:AllMyCirclesTests/ImportNormalizationTests`.
2. **Expected:** Name-only contacts emit `contact_missing_reliable_fields` and sparse diagnostics instead of pretending the import is high confidence.

## Failure Signals

- `ImportNormalizationTests` fails on sparse-input expectations, indicating the conservative normalization heuristics regressed.
- `CaptureFlowAdditionalSourcesTests` fails on `captureEntryPoint`, `captureKind`, provenance, or finalize blockers, indicating imported drafts are drifting away from the shared contract.
- `AdditionalIngestionSourcesUITests` fails to find import entrypoints, review provenance surfaces, or encounter-context blocker text, indicating the real mobile flow regressed.
- `ImportedSourcePersistenceTests` fails on saved source metadata or readable labels, indicating imported provenance is being lost after finalization.
- `scripts/verify-s01-live-continuity.sh` fails, indicating S02 changes damaged the supported hosted continuity seam.

## Requirements Proved By This UAT

- R011 — Artifact-driven proof confirms email signatures can create normalized imported drafts, surface provenance/diagnostics, and persist through the shared save path.
- R012 — Artifact-driven proof confirms LinkedIn URL and phone-contact imports create or enrich normalized drafts, preserve source metadata, and route through the shared encounter-aware review/save flow.

## Not Proven By This UAT

- R008 — Conservative repeat-encounter confirmation/merge behavior is not proved here; that belongs to S03.
- R021 — This UAT proves the imported-source diagnostics/provenance foundation only, not the full richer enrichment and trust workflow planned for S03.
- R024 — This UAT does not prove the final Bento-guided premium refresh; S04 owns the visual-system completion and human-experience judgment.
- The broader out-of-scope S01 full-suite UI regression is not retired by this UAT.

## Notes for Tester

The slice intentionally favors conservative normalization over aggressive field invention. If a sparse import looks under-filled but carries explicit diagnostics, that is the intended trust-preserving behavior for S02 rather than a product bug by itself.
