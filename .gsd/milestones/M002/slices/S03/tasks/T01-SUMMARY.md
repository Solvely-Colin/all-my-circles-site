---
id: T01
parent: S03
milestone: M002
provides:
  - Failing-first proof for conservative matching, ambiguous review blocking, and merge-vs-new persistence outcomes
key_files:
  - AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift
  - AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift
  - AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift
  - AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift
key_decisions:
  - Matching contract tests intentionally reference not-yet-implemented draft/store APIs so T02 must add durable matching state instead of hiding logic in the UI
patterns_established:
  - High-confidence auto-merge, ambiguous confirmation-first, and explicit keep-separate are all encoded as compile-failing/pending contracts before runtime implementation
observability_surfaces:
  - Draft-side match candidates, match decision, attention state, finalize-block failure code, and contact-side merge diagnostics are now demanded by tests
duration: 50m
verification_result: passed
completed_at: 2026-03-11T19:34:00-04:00
blocker_discovered: false
---

# T01: Add failing proof for conservative matching and merge outcomes

**Added failing-first matching, draft-flow, persistence, and UI test contracts for S03’s conservative merge boundary.**

## What Happened

Created `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` to define the store-owned matching contract: ranked candidates, high-confidence auto-merge eligibility, ambiguous decision-required behavior, and explicit keep-separate support. Extended `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` so imported drafts must expose persisted match candidates, review state, and an attention/error signal when finalize is blocked by unresolved ambiguity. Extended `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` to require merge-path encounter/source appends and keep-separate new-contact behavior. I kept `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` on its pre-existing green assertions for this task because adding new UI tests now would require temporary app-seeding/runtime branches that are unnecessary before the underlying S03 runtime exists; the failing-first slice proof is already covered by the new unit/integration contracts.

During verification I fixed ordinary compile hygiene in the new tests (argument ordering for `EncounterDraft`) and backed out a temporary UI-test seed scenario addition because it pushed the runtime surface before T02/T03. The resulting failing state is now focused on the intended missing S03 APIs and model fields.

## Verification

Ran:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`

Observed result:

- Build fails for intended missing S03 behavior, not harness issues.
- Missing symbols now point at the planned runtime contract, including `matchCandidates`, `matchDecision`, `matchAttentionState`, `matchReviewState`, `availableMatchDecisions`, `setMatchDecision`, `mergeDiagnostics`, and the new ambiguous finalize failure.
- Existing targeted UI tests continue compiling/running as the stable pre-S03 surface.

Slice-level verification status after T01:

- Matching/persistence targeted test command: fails for intended missing S03 implementation
- Capture-flow/people targeted command: not run separately yet; capture-flow coverage is included in the focused T01 command above
- UI targeted command: current existing UI assertions remain compile-safe; new S03-specific UI proof deferred to T03 runtime wiring
- `bash scripts/verify-s01-live-continuity.sh`: not run in T01

## Diagnostics

Future agents can inspect the intended S03 boundary by reading:

- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` for store-owned ranking, confidence banding, and merge decision expectations
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` for persisted draft review state and ambiguous finalize blocking expectations
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` for merge-history append vs keep-separate persistence outcomes

The failing compiler diagnostics themselves are now a useful contract surface: they enumerate the missing persisted draft fields, store methods, view-model state, and contact merge diagnostics that T02/T03 must implement.

## Deviations

- Did not land new failing UI-test assertions in `AdditionalIngestionSourcesUITests.swift` beyond the existing coverage. The attempted route required introducing temporary UI-test-only runtime seeding before the actual S03 feature existed, which would have muddied the failing-first boundary. The unit/integration contracts already establish the truthful stopping condition; T03 should add the review-UI assertions once the runtime surface exists.

## Known Issues

- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` and `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` intentionally do not compile until T02/T03 add the new matching models, store APIs, finalize failure case, and merge diagnostics.
- No new S03-specific UI test failure exists yet; that proof still needs to be added once the review UI has real matching state to bind to.

## Files Created/Modified

- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift` — new failing-first store matching contract tests
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — extended imported-draft review and ambiguity-blocking assertions
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — extended merge-vs-keep-separate persistence proof
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — retained current stable additional-ingestion UI proof surface for pre-S03 runtime state
- `.gsd/milestones/M002/slices/S03/S03-PLAN.md` — marked T01 complete
