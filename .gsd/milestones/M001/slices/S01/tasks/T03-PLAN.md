---
estimated_steps: 5
estimated_files: 7
---

# T03: Wire card, badge, and quick-add entrypoints through one draft pipeline

**Slice:** S01 — iPhone capture and offline draft loop
**Milestone:** M001

## Description

Implement the real capture entrypoints and route them through one draft pipeline that persists source assets first, runs extraction asynchronously, and keeps quick add on the same finalization path.

## Steps

1. Add the capture home surface with entrypoints for `businessCard`, `eventBadge`, and `quickAdd`.
2. Implement source-asset persistence that stores scan asset references immediately before extraction begins.
3. Add a replaceable text-extraction service boundary plus fixture-backed simulator implementation for card/badge OCR proposals and confidence summaries.
4. Implement the capture flow view model that creates drafts, updates OCR proposals, tracks processing/error state, and reuses the shared validator for readiness.
5. Connect quick add and scan import views to the same draft repository path, then run targeted capture-flow tests.

## Must-Haves

- [ ] All three entrypoints create local drafts through the same repository and validator path.
- [ ] Card and badge flows persist source asset references before extraction and never write directly to finalized contacts.
- [ ] Capture processing state and last failure are inspectable in deterministic tests.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests`
- Review passing assertions that cover entrypoint-specific draft creation, processing state transitions, and fixture extraction output.

## Observability Impact

- Signals added/changed: capture pipeline phase transitions (`draftCreated`, `ocrStarted`, `ocrCompleted`, `validationBlocked`) and per-draft processing status.
- How a future agent inspects this: capture view model state, repository state, and deterministic fixture-backed tests.
- Failure state exposed: extraction errors and blocked validation reasons are attached to the draft and survive beyond the immediate UI event.

## Inputs

- `.gsd/milestones/M001/slices/S01/tasks/T02-PLAN.md` — shared model/store/validator boundary to consume.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — draft persistence API used by the capture pipeline.

## Expected Output

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — shared orchestration for all entrypoints.
- `AllMyCircles/Features/Capture/Services/SourceAssetStore.swift` — source asset persistence boundary.
- `AllMyCircles/Features/Capture/Services/TextExtractionService.swift` — OCR service protocol/live boundary.
- `AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift` — deterministic simulator/test extraction implementation.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — user-facing capture entrypoints.
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — quick-add flow on the shared draft path.
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — scan import/review handoff view.
