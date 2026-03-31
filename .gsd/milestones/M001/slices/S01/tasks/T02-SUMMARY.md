---
id: T02
parent: S01
milestone: M001
provides:
  - SwiftData-backed draft/finalized relationship memory models plus a shared finalize validator and repository used by every capture path
key_files:
  - AllMyCircles/Features/Capture/Models/ContactDraft.swift
  - AllMyCircles/Features/Capture/Models/EncounterDraft.swift
  - AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift
  - AllMyCircles/Features/People/Models/Contact.swift
  - AllMyCircles/Features/People/Models/Encounter.swift
  - AllMyCircles/Features/People/Models/SourceCapture.swift
  - AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
key_decisions:
  - The shared save rule treats identity as full name, given+family name, organization, email, phone, or LinkedIn, and always requires at least one encounter-context field before finalization
patterns_established:
  - SwiftData models persist draft diagnostics directly on ContactDraft while finalization copies stable values into separate Contact, Encounter, and SourceCapture entities instead of mutating drafts in place
  - RelationshipMemoryStore owns create/update/recover/finalize flows and records validation failures on the draft before surfacing a typed finalizeBlocked error
observability_surfaces:
  - Persisted draft processing state, lastValidationFailureCodes, lastProcessingErrorCode, lastProcessingErrorMessage, and lastProcessingErrorAt exposed through RelationshipMemoryStore fetches and unit tests
duration: 26m
verification_result: passed
completed_at: 2026-03-11 11:56:00 EDT
blocker_discovered: false
---

# T02: Implement the local draft/finalized data model and shared validator

**Added the persistent draft/finalized SwiftData model layer, one shared finalize validator, and a repository that preserves draft diagnostics and finalizes into separate contact/encounter/source records.**

## What Happened

Implemented the local model boundary required by S01. Added SwiftData draft models for `ContactDraft`, `EncounterDraft`, and `SourceCaptureDraft` with capture entrypoint, processing state, timestamps, confidence, source asset metadata, and persisted failure/validation diagnostics. Added finalized `Contact`, `Encounter`, and `SourceCapture` models that preserve encounter context as its own entity and copy source-capture metadata forward during finalization.

Built `DraftFinalizeValidator` around one stable save rule: a draft must have some identifying information plus at least one encounter-context field. Failure reasons are emitted as stable enum codes and human-readable descriptions. Built `RelationshipMemoryStore` to create drafts, update diagnostic state, fetch unfinished drafts, and finalize valid drafts into stable records while marking blocked/finalized draft state in persistence.

Replaced the placeholder T01 tests in `DraftFinalizeValidatorTests` and `DraftPersistenceRecoveryTests` with executable assertions that prove the shared rule, scan-to-draft behavior, blocked finalize reasons, recovery of processing diagnostics, and finalization into separate `Contact`, `Encounter`, and `SourceCapture` entities.

## Verification

- `xcodegen generate` — passed after adding the new source files to the generated project tree.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/DraftFinalizeValidatorTests -only-testing:AllMyCirclesTests/DraftPersistenceRecoveryTests` — passed.
- Verified in the passing tests that:
  - incomplete drafts return stable failure reasons `missingIdentity` and `missingEncounterContext`
  - blocked finalization persists `processingState = .blocked` and `lastValidationFailureCodes`
  - scan-style draft creation writes only draft records and no finalized `Contact`
  - finalized output creates separate `Contact`, `Encounter`, and `SourceCapture` records while preserving source metadata
  - draft processing diagnostics (`lastProcessingErrorCode`, message, timestamp) remain inspectable after recovery fetches

## Diagnostics

Future agents can inspect this layer with:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/DraftFinalizeValidatorTests -only-testing:AllMyCirclesTests/DraftPersistenceRecoveryTests`
- `RelationshipMemoryStore.loadUnfinishedDrafts()` to inspect persisted draft status and diagnostics
- `RelationshipMemoryStore.fetchContacts()` after finalization to inspect separated finalized entities

Stable persisted failure surfaces added on `ContactDraft`:

- `processingState`
- `lastValidationFailureCodes`
- `lastProcessingErrorCode`
- `lastProcessingErrorMessage`
- `lastProcessingErrorAt`

## Deviations

none

## Known Issues

- `RelationshipMemoryStore` currently uses an in-memory SwiftData configuration for tests; real on-disk app container wiring is still needed when T03/T04 connect the runtime app flow.
- Slice-level tests outside validator/persistence (`CaptureFlowViewModelTests`, `CaptureReviewFlowUITests`, and full-scheme test pass) are still expected to fail until later tasks implement the capture pipeline and review UI.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — draft contact model with persisted processing/validation diagnostics and draft relationships
- `AllMyCircles/Features/Capture/Models/EncounterDraft.swift` — draft encounter context model used by the shared save rule and finalization path
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift` — draft source-capture model preserving asset and extraction metadata
- `AllMyCircles/Features/People/Models/Contact.swift` — finalized contact entity
- `AllMyCircles/Features/People/Models/Encounter.swift` — finalized encounter entity that stays separate from the contact record
- `AllMyCircles/Features/People/Models/SourceCapture.swift` — finalized source-capture entity carrying source metadata forward
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — shared save-rule logic and stable failure reasons
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — create/update/recover/finalize repository wiring over SwiftData
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — executable validator and scan-to-draft contract tests
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — executable draft recovery, diagnostics, and finalization persistence tests
