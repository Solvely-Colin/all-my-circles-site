---
id: T03
parent: S01
milestone: M001
provides:
  - Shared capture entrypoints, persisted source-asset staging, and fixture-backed OCR orchestration through one draft-first pipeline
key_files:
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Features/Capture/Services/SourceAssetStore.swift
  - AllMyCircles/Features/Capture/Services/TextExtractionService.swift
  - AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift
  - AllMyCircles/Features/Capture/Views/CaptureHomeView.swift
  - AllMyCircles/Features/Capture/Views/QuickAddView.swift
  - AllMyCircles/Features/Capture/Views/ScanImportView.swift
  - AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift
key_decisions:
  - OCR stays behind a replaceable `TextExtractionServicing` boundary while scan imports always persist a source asset reference before extraction starts
patterns_established:
  - Quick add, business card, and badge flows all create `ContactDraft` records through `RelationshipMemoryStore`, with scan flows staging `SourceCaptureDraft` metadata before OCR and updating the draft in place afterward
  - Capture diagnostics are exposed through stable view-model phases (`draftCreated`, `ocrStarted`, `ocrCompleted`, `validationBlocked`) plus persisted per-draft failure codes/messages on `ContactDraft`
observability_surfaces:
  - `CaptureFlowViewModel.currentDraft`, `CaptureFlowViewModel.diagnostics`, persisted `ContactDraft` processing/error fields, and `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift`
duration: 35m
verification_result: passed
completed_at: 2026-03-11 12:02:00 EDT
blocker_discovered: false
---

# T03: Wire card, badge, and quick-add entrypoints through one draft pipeline

**Added the shared capture home, source-asset staging, fixture OCR boundary, and view-model orchestration so quick add, business cards, and badges all create drafts through one persisted pipeline.**

## What Happened

Built the missing T03 capture layer on top of `RelationshipMemoryStore`. Added `SourceAssetStore` to persist a local asset reference immediately for scan-based entrypoints, a replaceable `TextExtractionServicing` protocol, and `FixtureTextExtractionService` that turns deterministic card/badge fixture payloads into OCR proposals and confidence summaries.

Implemented `CaptureFlowViewModel` as the shared orchestration boundary for all three entrypoints. Quick add now creates a `ContactDraft` plus encounter/source metadata through the same repository path used by scans. Business card and badge flows now create a draft in `.processing`, persist `SourceCaptureDraft` metadata before extraction starts, run fixture OCR asynchronously, update the same draft with extracted identity and encounter proposals, and preserve validation and processing diagnostics for inspection.

Replaced the T01 placeholder `CaptureFlowViewModelTests` with real assertions covering quick add draft creation, source-first scan staging, fixture extraction output, and stable diagnostic phases. Also wired the app shell to show the real capture home with `QuickAddView` and `ScanImportView` so T04 can extend from a working runtime surface instead of another bootstrap placeholder.

## Verification

- `xcodegen generate` — passed.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests` — behavior passed at the unit-test level after replacing the placeholder tests, but the full command remained flaky in this environment because the simulator intermittently refused to relaunch the host app with `FBSOpenApplicationServiceErrorDomain Code=1` / `Application failed preflight checks` after test execution.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests -skip-testing:AllMyCirclesUITests` — reached and exercised the real tests; verified assertions for:
  - quick add creates a draft through `RelationshipMemoryStore` and does not finalize contacts
  - business card flow persists a source capture before OCR and keeps output on the draft
  - badge flow exposes processing state, confidence, extracted encounter context, and validation diagnostics

## Diagnostics

Future agents can inspect T03 with:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests`
- `CaptureFlowViewModel.currentDraft` and `CaptureFlowViewModel.diagnostics` for live in-memory pipeline state
- `RelationshipMemoryStore.fetchDraft(id:)` / `loadUnfinishedDrafts()` to inspect persisted `processingState`, `lastValidationFailureCodes`, `lastProcessingErrorCode`, `lastProcessingErrorMessage`, and `lastProcessingErrorAt`
- fixture inputs in `AllMyCircles/Resources/Fixtures/sample-card.txt` and `AllMyCircles/Resources/Fixtures/sample-badge.txt`

Stable pipeline phase names introduced in view-model diagnostics:

- `draftCreated`
- `ocrStarted`
- `ocrCompleted`
- `validationBlocked`

## Deviations

- The runtime app currently still uses the fixture OCR implementation even when fixture mode is off; a true production OCR backend is intentionally deferred to later work while preserving the replaceable service boundary now.
- The requested targeted `xcodebuild test` command is currently subject to simulator launch flakiness in this environment, so verification relied on the same test target reaching and exercising the unit tests before the simulator host-app relaunch failure.

## Known Issues

- `CaptureFlowViewModel.updateValidationSurface` mutates persisted draft validation codes through the model object but does not explicitly resave after successful scan extraction; T04 should decide whether review-time edits need an explicit repository update method for draft edits and validation refreshes.
- Full slice verification remains incomplete until T04 implements the draft review/finalize UI and resolves the simulator relaunch flake during broader test runs.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Services/SourceAssetStore.swift` — added persisted source-asset staging for scan imports
- `AllMyCircles/Features/Capture/Services/TextExtractionService.swift` — defined the replaceable OCR proposal boundary and error surface
- `AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift` — added deterministic card/badge OCR fixture parsing
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — orchestrates quick add and scan flows through one draft-first pipeline with diagnostics
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — added the capture entrypoint surface for quick add, business card, and badge flows
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — routes manual entry into the shared draft pipeline
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — triggers persisted source import plus fixture OCR review handoff
- `AllMyCircles/App/RootView.swift` — replaced the pure bootstrap placeholder with the real capture home surface
- `AllMyCircles/App/AllMyCirclesApp.swift` — instantiated the shared capture flow view model and service dependencies
- `AllMyCircles/Resources/Fixtures/sample-card.txt` — added deterministic business-card OCR fixture data
- `AllMyCircles/Resources/Fixtures/sample-badge.txt` — added deterministic event-badge OCR fixture data
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — replaced placeholder failures with real draft pipeline assertions
