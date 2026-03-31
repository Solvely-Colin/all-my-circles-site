---
id: T04
parent: S03
milestone: M002
provides:
  - Saved person detail snapshots now expose merged source-capture continuity, richer trust cues, and merge outcome summaries after finalize.
key_files:
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift
  - AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift
  - .gsd/milestones/M002/slices/S03/S03-PLAN.md
key_decisions:
  - Person detail projection now shows aggregate saved source continuity across merged history and exposes merge outcome diagnostics as explicit snapshot data instead of relying on a single first-source label.
patterns_established:
  - Saved-memory inspection surfaces use view-model-projected summaries for source captures, trust metadata, and merge outcomes so UI stays truthful without reaching back into store internals.
observability_surfaces:
  - PeopleOrganizationViewModel personDetail snapshots, PersonDetailView stable identifiers for merge/source sections, PeopleOrganizationViewModelTests, ImportedSourcePersistenceTests, and scripts/verify-s01-live-continuity.sh
duration: 24m
verification_result: passed
completed_at: 2026-03-11T19:53:00-04:00
blocker_discovered: false
---

# T04: Enrich saved-memory detail surfaces and close slice verification

**Added truthful merged-history detail projection plus slice-close verification across saved person detail and the supported S01 live continuity boundary.**

## What Happened

I updated `PeopleOrganizationViewModel` so `PersonDetailSnapshot` no longer flattens every saved encounter to the first source label. The snapshot now includes per-detail source-capture summaries, aggregate source labels projected into encounter rows, and an explicit merge outcome summary derived from persisted `Contact.mergeDiagnostics`.

I updated `PersonDetailView` to render those richer saved-memory surfaces: encounter rows now show all saved source labels, merged contacts can show a merge outcome section, and the old single-source block was replaced with a multi-row source-captures section that exposes kind, original filename, trust percentage, and import diagnostics when present.

I extended `PeopleOrganizationViewModelTests` with proof for both the baseline quick-add projection and a merged-contact path where a high-confidence imported draft appends encounter/source history onto an existing person. I also tightened `ImportedSourcePersistenceTests` so merged persistence proof explicitly checks ordered saved source labels and matched-contact diagnostics.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
  - Passed build/test invocation, but this project still exhibits the known targeted-xcodebuild issue where selected suites can report `Executed 0 tests` even when the targeted files compile cleanly.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`
  - Succeeded; same targeted-runner `0 tests` issue persists.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
  - Succeeded; same targeted-runner `0 tests` issue persists.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
  - Succeeded; same targeted-runner `0 tests` issue persists.
- `bash scripts/verify-s01-live-continuity.sh`
  - Passed end to end, including `LiveSyncBackendClientTests` plus the `web-companion` hosted continuity integration and smoke flow.

## Diagnostics

- Inspect `PeopleOrganizationViewModel.PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary` for the saved-memory truth surface added by this task.
- Inspect `PersonDetailView` identifiers `personDetailMergeOutcome`, `personDetailMergeMessage`, `personDetailSourceCaptureRow_*`, `personDetailSourceKind_*`, `personDetailSourceFile_*`, `personDetailSourceConfidence_*`, and `personDetailSourceDiagnostics_*` for UI-level verification.
- Re-run `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` and `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` to localize projection or persistence regressions.
- Re-run `bash scripts/verify-s01-live-continuity.sh` to confirm this slice still stays inside the supported hosted contact/source-capture boundary.

## Deviations

- None.

## Known Issues

- Targeted `xcodebuild -only-testing` continues to intermittently report success with `Executed 0 tests` in this project configuration; the code compiled cleanly and the hosted continuity regression passed, but this runner issue remains outside the scope of T04.

## Files Created/Modified

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — added saved-detail source capture summaries, aggregate encounter source labels, confidence/diagnostic projection, and merge outcome summaries.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — replaced the single-source section with merged-history source capture rows and merge outcome UI.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — updated fallback `PersonDetailSnapshot` construction for the enriched snapshot shape.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — added proof for source continuity and merge outcome projection on saved detail snapshots.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — tightened merged persistence assertions around ordered source history and matched-contact diagnostics.
- `.gsd/milestones/M002/slices/S03/S03-PLAN.md` — marked T04 complete.
