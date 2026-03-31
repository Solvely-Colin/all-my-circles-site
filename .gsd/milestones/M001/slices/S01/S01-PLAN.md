# S01: iPhone capture and offline draft loop

**Goal:** Build the first real iPhone capture loop so users can create local-first relationship drafts from business cards, event badges, and quick add, preserve source captures and encounter context offline, review extracted fields with visible confidence, and finalize only when the shared save rule passes.
**Demo:** On iPhone simulator, a user can start from card, badge, or quick add, create a persisted draft, recover it after relaunch, review/edit extracted identity and encounter fields, see why finalize is blocked when requirements are incomplete, and save into stable local records with attached source capture metadata.

## Must-Haves

- Three capture entrypoints exist in the iPhone app: `businessCard`, `eventBadge`, and `quickAdd`.
- The app persists `ContactDraft`, `EncounterDraft`, and `SourceCaptureDraft` locally with offline-safe recovery across relaunch.
- Card and badge flows persist the source asset reference before extraction and attach OCR proposals to the draft instead of writing directly to a saved contact.
- Quick add uses the same draft/finalization path and save validator as scan-based capture.
- Draft review UI exposes editable extracted fields, confidence indicators, save-blocking explanations, and a finalize action.
- Finalization produces stable local `Contact`, `Encounter`, and `SourceCapture` records while preserving encounter context as a separate entity.
- Diagnostic state makes draft processing and validation failures inspectable instead of silent.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: yes

## Verification

- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — asserts the shared save rule, scan-to-draft behavior, and invalid-draft failure reasons.
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — asserts draft, encounter, and source-capture persistence survive save/load cycles and relaunch-style store reinitialization.
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — asserts business card, badge, and quick-add flows all create drafts and expose processing/validation diagnostics.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — drives the real app through quick add and fixture-backed scan review, verifies blocked finalize messaging, finalize success, and draft recovery UI.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'` passes.
- Manual simulator smoke check: launch the app, create one quick-add draft and one fixture-backed scan draft, terminate/relaunch, recover draft state, finalize a valid record, and confirm the saved person appears in the local list/detail flow.

## Observability / Diagnostics

- Runtime signals: structured capture lifecycle and finalization events emitted through a shared app logger with stable phase/state names (`draftCreated`, `ocrStarted`, `ocrCompleted`, `validationBlocked`, `finalized`).
- Inspection surfaces: draft review UI status panel, persisted draft state in SwiftData, and test-visible repository/view-model state for capture progress and last failure.
- Failure visibility: per-draft processing status, validation failure reasons, and last processing error/timestamp are stored and surfaced in UI/tests.
- Redaction constraints: never log raw source images, full OCR blobs, or sensitive contact field values; diagnostics use draft IDs, capture type, confidence summaries, and error codes only.

## Integration Closure

- Upstream surfaces consumed: new iPhone app target, SwiftData model container, Vision-backed extraction service boundary, fixture image assets for scan simulation, and SwiftUI navigation/review flows.
- New wiring introduced in this slice: app entrypoint to model container, capture entrypoints to shared draft pipeline, source asset persistence to extraction pipeline, shared validator to review/finalize action, and finalized-record write path into local list/detail surfaces.
- What remains before the milestone is truly usable end-to-end: circles/event-first organization depth (S02), contextual recall/search (S03), and account-backed sync plus web continuity (S04).

## Tasks

- [x] **T01: Create the iPhone app skeleton and executable verification harness** `est:1.5h`
  - Why: S01 is greenfield; the slice needs a real iPhone runtime, SwiftData-backed test target, and failing verification files before feature work can be proven.
  - Files: `project.yml`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift`, `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift`, `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Do: Scaffold the iPhone SwiftUI/XcodeGen project and test targets; configure SwiftData test support and simulator schemes; add the named unit/UI test files with initial failing assertions for the shared save rule, draft persistence/recovery, capture pipeline state, and capture review UI flow; add fixture plumbing needed for later scan-flow tests.
  - Verify: `xcodegen generate && xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'` fails for the expected unimplemented assertions while the project and targets build.
  - Done when: A real iPhone project exists, the app/test targets are wired, and the slice verification files run with intentional failures that describe the missing S01 behavior.
- [x] **T02: Implement the local draft/finalized data model and shared validator** `est:2h`
  - Why: The slice contract depends on a stable local-first boundary between drafts and finalized records, plus one shared save rule used by every capture path.
  - Files: `AllMyCircles/Features/Capture/Models/ContactDraft.swift`, `AllMyCircles/Features/Capture/Models/EncounterDraft.swift`, `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift`, `AllMyCircles/Features/People/Models/Contact.swift`, `AllMyCircles/Features/People/Models/Encounter.swift`, `AllMyCircles/Features/People/Models/SourceCapture.swift`, `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift`, `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
  - Do: Define SwiftData models for draft and finalized entities, including capture type, confidence, processing state, timestamps, source asset metadata, and failure fields; implement repository/store methods for create/update/finalize/recover; implement the shared validator that enforces “name or enough identifying information plus one context field”; make finalization produce separate `Contact`, `Encounter`, and `SourceCapture` records.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/DraftFinalizeValidatorTests -only-testing:AllMyCirclesTests/DraftPersistenceRecoveryTests`
  - Done when: Drafts and finalized records persist locally, relaunch-style recovery tests pass, and invalid drafts expose stable failure reasons through the shared validator.
- [x] **T03: Wire card, badge, and quick-add entrypoints through one draft pipeline** `est:2h`
  - Why: R001/R002 are not met until all three entrypoints create offline drafts through the same pipeline and preserve source-capture state before review.
  - Files: `AllMyCircles/Features/Capture/Services/SourceAssetStore.swift`, `AllMyCircles/Features/Capture/Services/TextExtractionService.swift`, `AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/QuickAddView.swift`, `AllMyCircles/Features/Capture/Views/ScanImportView.swift`
  - Do: Add the three capture entrypoints; persist source asset references immediately for card/badge flows; run extraction asynchronously through a replaceable service with fixture-backed simulator coverage; update drafts with OCR proposals, confidence summaries, and processing/error state; route quick add through the same draft creation and validator path instead of a separate save model.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests`
  - Done when: All three entrypoints create or update local drafts, scan flows never write directly to finalized contacts, and capture diagnostics are inspectable in tests via stable view-model/repository state.
- [x] **T04: Build the real draft review and finalize experience with recovery diagnostics** `est:2.5h`
  - Why: The slice demo requires real user-facing review, editable confidence-aware fields, blocked-save explanations, finalize success, and draft recovery after relaunch.
  - Files: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`, `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Do: Implement the review form for extracted and manual fields, show confidence and processing states, explain blocked finalize conditions in plain language, add finalize/save action wired to the shared store, surface recoverable draft state after app relaunch, and show the finalized person in a minimal local list/detail flow that proves encounter context stayed separate.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests && xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`
  - Done when: The UI tests pass, manual simulator smoke check confirms relaunch recovery and finalize behavior, and a stakeholder can see a real working capture-review-save loop in the app.

## Files Likely Touched

- `project.yml`
- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCircles/App/RootView.swift`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/Capture/Models/ContactDraft.swift`
- `AllMyCircles/Features/Capture/Models/EncounterDraft.swift`
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift`
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift`
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift`
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Models/Contact.swift`
- `AllMyCircles/Features/People/Models/Encounter.swift`
- `AllMyCircles/Features/People/Models/SourceCapture.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift`
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift`
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
