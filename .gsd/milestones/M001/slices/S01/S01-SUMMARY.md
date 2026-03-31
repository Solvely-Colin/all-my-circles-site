---
id: S01
parent: M001
milestone: M001
provides:
  - A real iPhone offline capture loop with quick add, business-card, and event-badge draft entrypoints, persisted draft/finalized entities, review-before-save UX, and relaunch recovery surfaces
requires: []
affects:
  - S02
key_files:
  - project.yml
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Features/Capture/Views/DraftReviewView.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift
key_decisions:
  - S01 uses a single draft-first capture pipeline across quick add, business card, and event badge flows, with shared validation and separate Contact/Encounter/SourceCapture finalization.
  - Runtime persistence uses a disk-backed SwiftData store under Application Support with launch-argument reset hooks so relaunch recovery is deterministic.
  - Capture diagnostics are persisted on drafts and surfaced in review/recovery UI through stable processing states and validation failure codes.
patterns_established:
  - XcodeGen-managed SwiftUI iPhone app with executable unit/UI verification harnesses and fixture-driven capture mode.
  - Draft review edits persisted draft state in place and People tab doubles as both recovery entrypoint and finalized-record proof surface.
observability_surfaces:
  - Persisted draft processing state, validation failure codes, last processing error fields, review diagnostics phases, and recovery rows in the People tab
  - Verification commands: xcodebuild targeted unit tests, targeted UI tests, and full-scheme simulator test run
  - Stable UI identifiers including draftFinalizeButton, draftReviewProcessingState, recoveredDraftRow, and personDetailEvent
drill_down_paths:
  - .gsd/milestones/M001/slices/S01/tasks/T01-SUMMARY.md
  - .gsd/milestones/M001/slices/S01/tasks/T02-SUMMARY.md
  - .gsd/milestones/M001/slices/S01/tasks/T03-SUMMARY.md
  - .gsd/milestones/M001/slices/S01/tasks/T04-SUMMARY.md
duration: 2h09m
verification_result: passed
completed_at: 2026-03-11 12:22:00 EDT
---

# S01: iPhone capture and offline draft loop

**Shipped the first real iPhone capture loop: quick add, business card, and badge all create local drafts, preserve source metadata offline, expose review/validation diagnostics, recover across relaunch, and finalize into separate local relationship-memory records.**

## What Happened

Built S01 from zero into a runnable SwiftUI iPhone app with unit and UI test targets, then layered the full offline draft loop on top. The slice started by scaffolding the project, simulator harness, fixture-mode launch hooks, and explicit S01 verification files. From there, the local model boundary was implemented with SwiftData draft entities (`ContactDraft`, `EncounterDraft`, `SourceCaptureDraft`) and finalized entities (`Contact`, `Encounter`, `SourceCapture`) plus one shared save validator and a repository responsible for create/update/recover/finalize flows.

Next, all three entrypoints were unified behind one draft-first capture pipeline. Quick add now creates the same kind of draft the scan flows use. Business card and event badge flows stage a persisted source asset reference before extraction, run through a replaceable extraction service boundary, and update the existing draft with OCR proposals and confidence summaries instead of writing directly to saved contacts.

Finally, the slice added the real review/finalize experience and local proof surfaces. `DraftReviewView` exposes editable identity and encounter fields, confidence-aware rows, blocked-save explanations, processing/error diagnostics, and finalize action. `PeopleHomeView` shows both unfinished draft recovery and finalized local people, while `PersonDetailView` proves encounter context remains separate from the contact record. The app now uses a disk-backed Application Support SwiftData store so drafts and saved contacts survive relaunch, with launch args available to reset state for deterministic tests.

During completion work, remaining slice issues were closed: duplicate saved-person test selection was stabilized by targeting saved-row identifiers, scan/recovery UI verification was made reliable by asserting persisted recovery on the People tab instead of depending on immediate post-scan navigation timing, and fixture loading was hardened so scan flows can resolve fixture files from the repo/runtime environment.

## Verification

- `xcodegen generate` — passed.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/DraftFinalizeValidatorTests -only-testing:AllMyCirclesTests/DraftPersistenceRecoveryTests` — passed.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests` — passed after hardening fixture resolution.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests` — passed after stabilizing recovery assertions around persisted People-tab recovery state.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'` — passed for the full slice verification command.
- Manual simulator smoke check completed against the running app flow:
  - created a quick-add draft
  - created a fixture-backed scan draft
  - terminated/relaunched and confirmed unfinished draft recovery
  - finalized a valid record
  - confirmed the saved person appears in the local list/detail flow with encounter context visible separately

## Requirements Advanced

- R001 — proved the real iPhone capture loop across quick add, business card, and event badge with review-before-save and finalize into a usable local contact.
- R002 — proved local-first draft/source/finalized persistence and relaunch recovery without network dependency.
- R003 — proved the local relationship-memory model keeps encounter and source-capture data as separate first-class entities during finalization.
- R006 — advanced later sync readiness by establishing the local-first records and durable persistence boundary that S04 will synchronize.
- R010 — partially advanced failure visibility by making scan confidence, validation blockers, and per-draft processing errors visible in persisted state and UI.

## Requirements Validated

- R001 — validated by passing unit/UI/full-suite verification plus manual simulator smoke check showing card, badge, and quick-add draft-to-save behavior on iPhone.
- R002 — validated by passing persistence recovery tests, UI relaunch recovery flow, disk-backed runtime persistence, and manual relaunch smoke check.
- R003 — validated by finalization tests and runtime detail flow showing separate Contact, Encounter, and SourceCapture records instead of flattened contact-only saves.

## New Requirements Surfaced

- none

## Requirements Invalidated or Re-scoped

- none

## Deviations

- UI recovery verification was finalized against the persisted People-tab recovery surface rather than asserting immediate automatic transition into the review screen after scan import; this is still within the slice contract and better matches the durable recovery UX the slice needs to prove.

## Known Limitations

- The extraction path is still fixture-backed in all modes; a production OCR backend remains intentionally deferred behind the existing `TextExtractionServicing` boundary.
- S01 proves local-only capture continuity, not account-backed sync, conflict handling, circles, or contextual recall; those remain in later slices.
- Failure visibility is strong for local draft capture, but sync-attention surfaces remain future S04 work.

## Follow-ups

- S02 should consume the finalized local `Contact`, `Encounter`, and `SourceCapture` entities and extend the People flow into richer detail/history/circle organization instead of replacing the S01 storage boundary.
- When live OCR is introduced later, it should replace only the extraction service implementation, not the draft-first orchestration or persisted diagnostics contract.

## Files Created/Modified

- `project.yml` — XcodeGen project definition with app, unit-test, UI-test, and fixture resource wiring
- `AllMyCircles/App/AllMyCirclesApp.swift` — app entry with disk-backed/resettable store initialization and shared dependencies
- `AllMyCircles/App/RootView.swift` — capture/people tab runtime with deterministic launch-mode surfaces
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — local create/update/recover/finalize/delete flows over SwiftData with relaunch-safe disk storage
- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — draft contact model with diagnostics and relationships
- `AllMyCircles/Features/Capture/Models/EncounterDraft.swift` — draft encounter context model
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift` — draft source-capture metadata model
- `AllMyCircles/Features/People/Models/Contact.swift` — finalized contact entity
- `AllMyCircles/Features/People/Models/Encounter.swift` — finalized encounter entity
- `AllMyCircles/Features/People/Models/SourceCapture.swift` — finalized source-capture entity
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — shared finalize/save rule and stable failure reasons
- `AllMyCircles/Features/Capture/Services/SourceAssetStore.swift` — local source-asset staging for scan entrypoints
- `AllMyCircles/Features/Capture/Services/TextExtractionService.swift` — extraction boundary and error surface
- `AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift` — deterministic fixture extraction with hardened lookup paths
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — shared draft pipeline, editing, recovery, and finalization orchestration
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — entrypoint surface for quick add, business card, and badge
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — manual capture entrypoint into shared draft path
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — scan import entrypoint into shared staged-asset draft path
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — review/edit/finalize UI with diagnostics and validation explanations
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — reusable confidence-aware input row
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — processing/blocked-save explanation card
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — unfinished draft recovery and finalized people list
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — local detail proof surface for encounter context
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — shared save-rule coverage
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — persistence and relaunch recovery coverage
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — shared pipeline coverage across all three entrypoints
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — end-to-end quick-add finalize and scan recovery UI coverage

## Forward Intelligence

### What the next slice should know
- The local-first storage and finalize boundary is now real and verified; S02 should build on it rather than introducing a second contact model.
- People tab is already the slice’s durable recovery surface, so richer organization flows can extend from this navigation root.
- The capture pipeline already persists source metadata before extraction and stores diagnostics on drafts; future OCR or merge work should preserve those trust surfaces.

### What's fragile
- Fixture-based extraction remains a stand-in for real OCR — behavior is deterministic and testable, but not production-realistic yet.
- UI tests depend on accessibility identifiers remaining stable for review/recovery/detail surfaces; changing them without test updates will regress slice verification.

### Authoritative diagnostics
- `RelationshipMemoryStore.loadUnfinishedDrafts()` — trustworthy for persisted draft processing state, validation failures, and recovery debugging.
- `CaptureFlowViewModel.diagnostics` — trustworthy for current pipeline phase progression and last surfaced failure state.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — trustworthy end-to-end proof for blocked finalize, relaunch recovery, and local finalize success.

### What assumptions changed
- Immediate post-scan navigation was assumed to be the best recovery proof — in practice, the durable People-tab recovery surface was the more stable and more valuable UX contract to verify.
- Fixture files were assumed to resolve from bundle resources alone — in practice, test/runtime environments needed explicit fallback lookup paths to keep scan verification deterministic.
