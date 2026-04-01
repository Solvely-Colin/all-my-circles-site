# S02: Additional ingestion sources and normalization

**Goal:** Expand the verified draft-first capture pipeline so users can ingest contacts from email signatures, LinkedIn URLs, and device contacts, review normalized drafts with preserved provenance, and finalize them into the existing relationship-memory model without bypassing encounter/context rules.
**Demo:** In the iPhone app, a user can choose Email Signature, LinkedIn URL, or Phone Contacts from capture entrypoints, create a draft populated from the imported source, review source-aware diagnostics and provenance, save the person through the existing draft review flow, and then see the normalized saved record plus source label survive the proven S01 contact/source-capture continuity boundary.

## Must-Haves

- Email signature paste creates or enriches a `ContactDraft` through a real parser/normalizer that preserves raw signature text, source provenance, confidence, and import diagnostics.
- LinkedIn URL import canonicalizes supported LinkedIn variants into normalized draft/source metadata, preserves the raw URL reference, and routes through the same shared draft review/finalize path.
- Device contact import maps selected `CNContact` data conservatively into the shared draft model, respects permission-state handling, and still requires encounter context review before finalization.
- Capture/source enums, draft/source metadata, and saved source-capture display surfaces are extended for the new input types without regressing the existing business-card, badge, or quick-add flows.
- Slice verification proves both the normalization contracts and the integrated mobile-to-saved-record path, including at least one diagnostic/failure-path signal for sparse or invalid imports and one regression pass through `bash scripts/verify-s01-live-continuity.sh`.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` — asserts conservative email-signature parsing, LinkedIn URL canonicalization/validation, and device-contact mapping behavior including sparse-input diagnostics.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — asserts each new source creates a draft with the correct `captureEntryPoint`, `sourceCapture.captureKind`, raw source provenance, confidence/import diagnostics, and shared finalize blockers.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — asserts normalized imported drafts finalize into existing `Contact` / `Encounter` / `SourceCapture` structures and preserve imported-source labels/metadata for downstream people/detail usage.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — exercises the real capture entrypoints for email signature, LinkedIn URL, and phone contact import, verifies the draft review flow surfaces source-aware guidance, and proves save behavior still depends on encounter context.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability / Diagnostics

- Runtime signals: persisted `captureEntryPoint` / `captureKind` for imported sources, source raw text/reference, import confidence, and stable import error/validation guidance for invalid LinkedIn URLs, sparse signatures, permission denial, or missing encounter context.
- Inspection surfaces: normalization-focused unit tests, `CaptureFlowViewModel` draft state, `DraftReviewView` source/provenance cards, `PersonDetailView` imported-source labels, and `bash scripts/verify-s01-live-continuity.sh` for continuity regression.
- Failure visibility: invalid or underspecified imports expose deterministic import diagnostics instead of silent fallback to quick add; phone-contact permission or sparse-contact issues remain visible in review state; save remains blocked by explicit encounter-context validation.
- Redaction constraints: preserve raw imported source material only inside the existing local draft/source-capture boundary; do not log secrets or expose device-contact data outside persisted product surfaces and tests.

## Integration Closure

- Upstream surfaces consumed: `CaptureFlowViewModel`, `ContactDraft`, `SourceCaptureDraft`, `DraftFinalizeValidator`, `RelationshipMemoryStore`, `DraftReviewView`, `CaptureHomeView`, `PersonDetailView`, and the S01 hosted contact/source-capture continuity seam.
- New wiring introduced in this slice: additional capture entrypoint/source enums, source-specific import normalizers, iOS capture UI flows for paste/URL/contact import, shared draft-creation hooks for all three sources, and saved-source display mapping for imported provenance.
- What remains before the milestone is truly usable end-to-end: S03 still has to improve review richness, confidence presentation, and conservative repeat-encounter matching; S04 still has to apply the full Bento refresh and re-prove the assembled milestone surfaces.

## Tasks

- [x] **T01: Add failing proof for additional ingestion normalization and UI flows** `est:1h`
  - Why: S02 needs explicit executable proof before implementation so the slice closes on real imported-source behavior instead of vague plumbing.
  - Files: `AllMyCirclesTests/Capture/ImportNormalizationTests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Create failing unit, store, and UI tests that assert conservative email-signature parsing, LinkedIn canonicalization, device-contact mapping, source-aware draft provenance/diagnostics, required encounter-context review, and post-save imported-source visibility without depending on future S03 matching behavior.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - Done when: The new S02-specific tests compile and fail for missing additional-ingestion behavior or missing source metadata, not because of malformed harness setup.
- [x] **T02: Extend draft provenance and implement source-specific normalizers** `est:1h 15m`
  - Why: The slice cannot preserve trust or support later review-quality work unless imported sources carry real typed provenance, raw material, confidence, and diagnostics through the shared draft model.
  - Files: `AllMyCircles/Features/Capture/Models/CaptureEntryPoint.swift`, `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift`, `AllMyCircles/Features/Capture/Models/ContactDraft.swift`, `AllMyCircles/Features/Capture/Services/EmailSignatureImportService.swift`, `AllMyCircles/Features/Capture/Services/LinkedInImportService.swift`, `AllMyCircles/Features/Capture/Services/PhoneContactImportMapper.swift`, `AllMyCirclesTests/Capture/ImportNormalizationTests.swift`
  - Do: Add the new capture/source enums and any additive draft/source metadata needed for imported provenance, implement conservative normalizers for email signatures and LinkedIn URLs plus a mapper for selected `CNContact` fields, and keep raw source text/URL/contact-reference plus import diagnostics inspectable without weakening finalize rules.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests`
  - Done when: Each imported source can be normalized into the shared draft shape with typed provenance, confidence, and deterministic invalid/sparse-input diagnostics, and the normalization-focused tests pass.
- [x] **T03: Wire mobile capture entrypoints and shared draft review for imported sources** `est:1h 30m`
  - Why: R011 and R012 are not advanced unless the app exposes real user-facing entrypoints that feed the existing draft-review flow instead of hidden helpers or placeholder screens.
  - Files: `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/QuickAddView.swift`, `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - Do: Add real capture-home actions for Email Signature, LinkedIn URL, and Phone Contacts; route each action through `CaptureFlowViewModel` into the shared draft creation/review path; handle phone-contact permission and selection state conservatively; and surface source-aware guidance, confidence, and import diagnostics in the review UI without bypassing encounter-context validation.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - Done when: A user can start all three new imports from the actual capture UI, land in `DraftReviewView` with normalized imported data and source-aware diagnostics, and the new UI flow tests pass.
- [x] **T04: Persist imported-source records, surface saved provenance, and close slice verification** `est:1h`
  - Why: The slice is only complete if finalized imported drafts survive as normal saved records, remain visible in people/detail surfaces, and do not regress the hosted continuity boundary established in S01.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `web-companion/lib/data/live-people.ts`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Extend finalize/store mapping so imported-source drafts persist through the existing `Contact` / `Encounter` / `SourceCapture` path with stable imported-source labels and metadata, keep people/detail and live-read mapping tolerant of the new capture kinds, and run the full targeted verification plus `bash scripts/verify-s01-live-continuity.sh` regression guard.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests` then `bash scripts/verify-s01-live-continuity.sh`
  - Done when: Saved imported contacts remain visible with correct source provenance after finalization, the new persistence/UI tests pass, and the S01 hosted continuity proof still passes on the supported contact/source-capture boundary.

## Files Likely Touched

- `AllMyCircles/Features/Capture/Models/CaptureEntryPoint.swift`
- `AllMyCircles/Features/Capture/Models/ContactDraft.swift`
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift`
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift`
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/Capture/Services/EmailSignatureImportService.swift`
- `AllMyCircles/Features/Capture/Services/LinkedInImportService.swift`
- `AllMyCircles/Features/Capture/Services/PhoneContactImportMapper.swift`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `web-companion/lib/data/live-people.ts`
- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift`
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
