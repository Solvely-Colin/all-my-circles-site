---
id: S02
parent: M002
milestone: M002
provides:
  - Normalized email-signature, LinkedIn URL, and phone-contact ingestion flows that preserve typed provenance, diagnostics, and saved-source continuity through the shared draft-first pipeline
requires:
  - slice: S01
    provides: Live hosted contact/source-capture continuity seams plus stable downstream diagnostics and verification surfaces
affects:
  - S03
key_files:
  - AllMyCircles/Features/Capture/Services/ImportedSourceModels.swift
  - AllMyCircles/Features/Capture/Services/EmailSignatureImportService.swift
  - AllMyCircles/Features/Capture/Services/LinkedInImportService.swift
  - AllMyCircles/Features/Capture/Services/PhoneContactImportMapper.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Features/Capture/Views/CaptureHomeView.swift
  - AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift
  - AllMyCircles/Features/Capture/Views/LinkedInImportView.swift
  - AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift
  - AllMyCircles/Features/Capture/Views/DraftReviewView.swift
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCirclesTests/Capture/ImportNormalizationTests.swift
  - AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift
  - AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift
  - AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift
key_decisions:
  - Additional ingestion sources remain typed entrypoints and source-aware normalizers that feed the existing draft-first pipeline instead of creating parallel import save paths.
  - Imported-source provenance, raw source material/reference, confidence, and stable diagnostics are persisted on both draft and saved source-capture models so failures stay inspectable.
  - UI-test phone-contact import uses deterministic fixture contacts and forced authorized permission state so the end-to-end review flow is executable without external simulator setup.
patterns_established:
  - New ingestion work should normalize into shared imported-source snapshot models, then be projected into ContactDraft and SourceCaptureDraft through CaptureFlowViewModel helpers.
  - Imported-source review UI should expose provenance, source reference, confidence, diagnostics, and encounter-context blockers in one shared draft-review surface.
observability_surfaces:
  - ImportNormalizationTests for source-normalization contracts and sparse/invalid diagnostics
  - CaptureFlowAdditionalSourcesTests for draft-state provenance, capture entrypoint, and finalize blockers
  - AdditionalIngestionSourcesUITests for real import entrypoints, review diagnostics, and save-blocker visibility
  - ImportedSourcePersistenceTests for saved-record provenance and readable labels
  - scripts/verify-s01-live-continuity.sh for hosted continuity regression on the supported contact/source-capture boundary
drill_down_paths:
  - .gsd/milestones/M002/slices/S02/tasks/T01-SUMMARY.md
  - .gsd/milestones/M002/slices/S02/tasks/T02-SUMMARY.md
  - .gsd/milestones/M002/slices/S02/tasks/T03-SUMMARY.md
  - .gsd/milestones/M002/slices/S02/tasks/T04-SUMMARY.md
duration: 4h 23m
verification_result: passed
completed_at: 2026-03-11T19:28:00-04:00
---

# S02: Additional ingestion sources and normalization

**Shipped real email-signature, LinkedIn URL, and phone-contact ingestion through the existing draft-review-save pipeline with typed provenance, deterministic diagnostics, and saved-source continuity that survives the hosted S01 boundary.**

## What Happened

S02 started by defining the proof surface first: normalization tests, capture-flow tests, persistence tests, and UI tests for email signatures, LinkedIn URLs, and phone contacts. Those tests established the contract for conservative parsing, typed imported-source provenance, deterministic failure diagnostics, shared encounter-context save blocking, and downstream saved-source visibility.

From there, the slice added a reusable imported-source normalization layer. `ImportedSourceModels.swift` now defines the shared provenance and diagnostics contract used by email-signature normalization, LinkedIn canonicalization, and phone-contact mapping. `ContactDraft`, `SourceCaptureDraft`, and persisted source-capture records were extended so imported flows can retain raw source text/reference, provenance kind, confidence, diagnostics, and stable import error codes instead of being flattened into quick add behavior.

The mobile runtime then exposed the new capture paths as real entrypoints in `CaptureHomeView`. New import views for pasted email signatures, LinkedIn URLs, and phone contacts all route through `CaptureFlowViewModel` into the existing shared `DraftReviewView`. That review surface now shows imported-source provenance, confidence, guidance, diagnostics, and source references while still enforcing the existing encounter-context validation boundary before save.

On the persistence side, the existing finalize/store mapping proved sufficient once the imported-source fields were wired through the shared model. Finalized imported drafts now persist through the same `Contact` / `Encounter` / `SourceCapture` path used elsewhere, and people/detail surfaces project readable labels for imported email signatures, LinkedIn URLs, and phone-contact records. The slice closed by re-running the hosted S01 continuity proof to confirm imported-source changes did not regress the supported live boundary.

One slice-close issue surfaced during final verification: the now-executing `ImportNormalizationTests` exposed two gaps in sparse-input behavior. I fixed the phone-contact diagnostic ordering and updated the email-signature name heuristic to stop treating courtesy lines like `Thanks,` as person names. After that fix, the slice-level verification contract passed truthfully instead of relying on the earlier 0-executed test caveat.

## Verification

Passed:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportNormalizationTests -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - `ImportNormalizationTests`: 6 passed
  - `CaptureFlowAdditionalSourcesTests`: 3 passed
  - `ImportedSourcePersistenceTests`: 3 passed
  - `AdditionalIngestionSourcesUITests`: 3 passed
- `bash scripts/verify-s01-live-continuity.sh`
  - mobile live backend contract: passed
  - web live continuity integration: passed
  - live continuity smoke flow: passed

Additional observability confirmation:

- Sparse or invalid imports now produce stable visible diagnostics instead of silently degrading into quick add.
- Draft review still blocks save until encounter context is supplied, including for all new imported sources.
- Hosted continuity regression remains green on the supported S01 contact/source-capture seam after imported-source changes.

## Requirements Advanced

- R011 — Users can now paste an email signature into a real capture entrypoint, generate a normalized draft with preserved provenance/diagnostics, review it, and finalize it through the shared relationship-memory flow.
- R012 — Users can now import from LinkedIn URLs and phone contacts through real mobile entrypoints, preserve canonical/raw source data plus diagnostics, and finalize through the same encounter-aware review path.
- R021 — This slice advanced the review-quality foundation by adding source-aware provenance cards, confidence, guidance, and deterministic sparse/invalid diagnostics for imported drafts, though the richer enrichment/matching trust work remains in S03.
- R024 — This slice lightly advanced the requirement by adding calmer, source-aware review surfaces and dedicated import screens on touched M002 capture flows, but the actual Bento-guided premium refresh remains owned by S04.

## Requirements Validated

- R011 — Validated by green `ImportNormalizationTests`, `CaptureFlowAdditionalSourcesTests`, `ImportedSourcePersistenceTests`, and `AdditionalIngestionSourcesUITests`, which together prove email-signature ingestion from normalization through real UI review/save-path blocking and saved-source persistence.
- R012 — Validated by the same green normalization, capture-flow, persistence, and UI suites for LinkedIn URL and phone-contact imports, including canonicalization, permission/test-mode handling, visible diagnostics, and saved-source continuity.

## New Requirements Surfaced

- none

## Requirements Invalidated or Re-scoped

- none

## Deviations

- `project.yml` was updated during the slice so the generated test target includes app sources directly; this was required to make the new capture/import tests compile and execute truthfully.
- Final slice verification exposed real sparse-input normalization mismatches that were not closed during T04. Those were fixed before slice completion so the slice now closes on actually passing proof rather than the earlier task-level assumption.

## Known Limitations

- S02 stops at normalization, provenance, and shared-save-path wiring. It does not implement conservative repeat-encounter confirmation, richer enrichment, or higher-trust merge decisions; that remains S03.
- The broader M002/UI-proof caveat outside this slice still exists: the older S01 broad relaunch UI regression remains out of scope here.
- The new import screens are functional and inspectable, but the full Bento-guided premium visual refresh is still deferred to S04.

## Follow-ups

- S03 should build on the new imported-source provenance and diagnostics fields instead of inventing a second review-quality model.
- S03 should use the imported-source confidence and diagnostics surfaces to drive conservative repeat-contact review and explicit user confirmation behavior.
- S04 should style the added import entry/review/detail surfaces with the Bento system rather than restyling them ad hoc later.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Services/ImportedSourceModels.swift` — shared imported-source provenance, confidence, and diagnostics contract for normalization and review
- `AllMyCircles/Features/Capture/Services/EmailSignatureImportService.swift` — conservative signature parser with sparse-input diagnostics and courtesy-line filtering
- `AllMyCircles/Features/Capture/Services/LinkedInImportService.swift` — canonical LinkedIn profile URL normalization plus deterministic unsupported-path diagnostics
- `AllMyCircles/Features/Capture/Services/PhoneContactImportMapper.swift` — conservative contact-field mapping with stable sparse-contact diagnostics
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — imported-source draft creation helpers and invalid-input preservation through review state
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — real entrypoints for Email Signature, LinkedIn URL, and Phone Contacts
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — pasted-signature import flow into shared review
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — LinkedIn URL entry flow with deterministic invalid-URL guidance
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — conservative permission/contact selection flow with deterministic UI-test fixtures
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — imported-source provenance, confidence, guidance, diagnostics, and source-reference surfaces
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — imported-source metadata carried through finalize/save mapping
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — readable labels for imported source kinds on detail/timeline surfaces
- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` — executable normalization proof for conservative imported-source behavior
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — executable draft-flow proof for imported-source provenance and shared finalize blockers
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — executable saved-record/source-label persistence proof for imported drafts
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — real mobile UI proof for all three new import entrypoints and review/save-blocker behavior
- `project.yml` — generated test target wiring aligned with app runtime sources so targeted import tests execute truthfully

## Forward Intelligence

### What the next slice should know
- Imported-source provenance is now a real first-class contract across normalization, draft state, review UI, persistence, and detail rendering. S03 should consume those fields directly instead of re-deriving context from raw imports.
- The import-specific diagnostics already expose the trust signals S03 needs for conservative matching: sparse signatures, unsupported LinkedIn paths, and weak phone-contact data are explicit and stable.
- The targeted S02 tests now actually execute, so future slice work can rely on them as a truthful regression surface instead of treating them like placeholder proof.

### What's fragile
- `EmailSignatureImportService` still uses lightweight heuristics for person-name and role/company extraction — it is intentionally conservative, but small parsing changes can easily alter sparse-signature behavior.
- `PhoneContactImportView` relies on deterministic fixture contacts in UI-test mode — useful for proof, but future permission/runtime changes should keep that seam intact so UI verification does not become environment-dependent.

### Authoritative diagnostics
- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` — fastest trustworthy signal for whether import heuristics changed in a way that weakens conservative parsing
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — best signal that the real mobile entrypoints, review diagnostics, and encounter-context blockers still work together end to end
- `bash scripts/verify-s01-live-continuity.sh` — authoritative regression check that imported-source changes did not damage the supported hosted continuity seam

### What assumptions changed
- The earlier task summaries assumed slice-close verification was already green once T04 passed — in practice, once the new normalization tests were executing for real, they exposed two remaining sparse-input mismatches that had to be fixed before S02 could be truthfully closed.
