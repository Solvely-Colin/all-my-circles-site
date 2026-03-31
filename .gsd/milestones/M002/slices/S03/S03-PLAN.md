# S03: Review quality, conservative matching, and memory enrichment

**Goal:** Add a persisted review-time matching boundary so imported and repeat-encounter drafts can either merge into an existing person or stay new with explicit trust cues, while preserving encounter/source history and inspectable diagnostics.
**Demo:** A user imports or captures someone they may already know, sees ranked match candidates plus clear confidence/attention guidance in Review Draft, confirms merge vs keep separate when needed, and then lands on a saved person detail view that shows preserved encounter history, multiple source captures, and truthful merge diagnostics.

## Must-Haves

- Conservative repeat-encounter matching exists at the store boundary with explicit candidate metadata, high-confidence auto-merge only, and confirmation-first behavior for ambiguous matches.
- Draft review shows separate extraction/import trust vs match trust, exposes ambiguous-match attention state, and lets the user choose merge vs keep separate before save.
- Finalization preserves existing person history by appending new encounter/source capture data on merge instead of replacing prior memory.
- Saved-memory surfaces expose merged source/encounter continuity and durable match diagnostics so a future agent can inspect what happened.
- Verification proves both happy-path merge/new-contact outcomes and at least one diagnostic/failure-path signal for ambiguous review.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability / Diagnostics

- Runtime signals: persisted draft match candidates, selected merge decision, match confidence band, and last match attention/error code on `ContactDraft`; saved merge outcome summaries on the surviving contact/detail projection.
- Inspection surfaces: `DraftReviewView` review cards and attention copy, `PeopleOrganizationViewModel` / `PersonDetailView` merged timeline + source-capture projection, and the new matching/persistence test suites.
- Failure visibility: ambiguous-match state remains visible before save, blocked finalize keeps a durable draft-side decision/attention record, and merged contacts expose source/encounter continuity instead of hiding the merge.
- Redaction constraints: do not add raw hidden source payloads beyond the already-approved imported-source references/text; diagnostics must stay code-driven and avoid secrets or extra PII.

## Integration Closure

- Upstream surfaces consumed: `ContactDraft`, imported-source provenance/diagnostics from S02, `CaptureFlowViewModel`, `DraftReviewView`, `RelationshipMemoryStore`, `PeopleOrganizationViewModel`, and `PersonDetailView`.
- New wiring introduced in this slice: store-owned match candidate lookup plus conditional finalize path, draft-review merge-decision state in `CaptureFlowViewModel`, review UI controls/trust presentation, and person-detail projection for merged encounter/source continuity.
- What remains before the milestone is truly usable end-to-end: the S04 Bento refresh plus assembled milestone proof across live continuity, matching, enrichment, and the touched mobile/web surfaces.

## Tasks

- [x] **T01: Add failing proof for conservative matching and merge outcomes** `est:1h`
  - Why: S03 needs truthful stopping conditions before implementation; the new slice boundary is matching-plus-conditional-finalize, so tests must define merge, ambiguous-review, and keep-separate behavior first.
  - Files: `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Create failing-first unit and UI coverage for store candidate ranking, explicit ambiguous-match attention state, high-confidence auto-merge, keep-as-new selection, and preserved encounter/source history after save; extend existing imported-source tests instead of replacing them.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
  - Done when: The slice’s intended merge/new-contact/ambiguous-review behavior is encoded in real failing tests with named assertions and no placeholder expectations.
- [x] **T02: Implement store-backed candidate matching and conditional finalize** `est:2h`
  - Why: R008 cannot be met in the UI alone; the store must own candidate truth, merge confidence, and whether finalize creates a new contact or appends to an existing one.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Capture/Models/ContactDraft.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
  - Do: Add persisted draft-side candidate/decision/attention models, implement conservative matching from identity/contact/provenance signals, add a conditional finalize branch for auto-merge vs confirm-first vs keep-new, and preserve encounter/source history plus durable diagnostics on the surviving record.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`
  - Done when: The store returns inspectable match candidates, ambiguous drafts stay confirmation-first, high-confidence merges append history to an existing contact, and persistence tests pass.
- [x] **T03: Wire review UI decisions and trust cues into the real draft flow** `est:90m`
  - Why: Users need a real review-time decision surface, not hidden auto behavior; S03 must visibly separate import confidence from match confidence and expose safe merge choices.
  - Files: `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Surface candidate matches and selected merge action in the view model, add review UI cards/actions/copy for auto-merge, confirm-merge, and keep-separate paths, and ensure finalize blocking/attention messaging reflects persisted draft diagnostics.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
  - Done when: Review Draft exposes actionable match decisions with stable identifiers, ambiguous drafts cannot save silently, and the extended unit/UI tests pass.
- [x] **T04: Enrich saved-memory detail surfaces and close slice verification** `est:75m`
  - Why: S03 is not complete if merged history is only technically preserved; users and future agents must be able to see multiple sources, encounter continuity, and merge diagnostics after save.
  - Files: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, `scripts/verify-s01-live-continuity.sh`
  - Do: Update detail/timeline projection to show per-encounter source attribution and merged-source summaries, expose any saved merge outcome metadata needed for inspection, add/extend view-model proof, and rerun the hosted continuity regression to confirm S03 stays inside the supported boundary.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests && bash scripts/verify-s01-live-continuity.sh`
  - Done when: Saved people detail shows truthful merged encounter/source continuity, people projection tests pass, and the full slice verification list is green.

## Files Likely Touched

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift`
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
