---
id: T04
parent: S01
milestone: M001
provides:
  - Real draft review/edit UI, saved-people list/detail surfaces, and relaunch-aware local store wiring for the offline capture loop
key_files:
  - AllMyCircles/Features/Capture/Views/DraftReviewView.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift
key_decisions:
  - Root runtime now uses a disk-backed SwiftData store under Application Support so unfinished drafts and finalized people survive relaunch, while launch args can reset the store for deterministic tests
patterns_established:
  - CaptureHome/QuickAdd/Scan flows feed a single current draft, DraftReviewView edits the persisted draft in place, and PeopleHomeView doubles as both recovery entrypoint and finalized-record proof surface
observability_surfaces:
  - Review status card bound to processing state and validation failures, persisted unfinished drafts visible in People tab, UI test identifiers on review/recovery/detail screens
duration: 44m
verification_result: partial
completed_at: 2026-03-11T12:16:00-04:00
blocker_discovered: false
---

# T04: Build the real draft review and finalize experience with recovery diagnostics

**Added the real draft review UI, recovery/saved-person surfaces, and disk-backed relaunch persistence, but verification is still partial because the scan recovery UI test remains red.**

## What Happened

Implemented the missing end-user surfaces for S01:

- Added `DraftReviewView` with editable identity and encounter fields, confidence display, processing state/status messaging, blocked-save explanations, diagnostics, and finalize CTA.
- Added reusable `ConfidenceFieldRow` and `ValidationStatusCard` components.
- Expanded `CaptureFlowViewModel` to refresh persisted state, edit drafts in place, finalize into contacts, expose saved contacts, and resume unfinished drafts on app launch.
- Added `PeopleHomeView` and `PersonDetailView` so finalized local records and preserved encounter context are visible in the running app.
- Switched `RootView` to a capture/people tab runtime and wired the app store to a disk-backed SwiftData configuration with reset-on-launch support for tests.
- Replaced the placeholder UI tests with real quick-add/finalize and scan/relaunch recovery flows.

I also started addressing a duplicate-draft issue by adding `RelationshipMemoryStore.deleteDraft(id:)`, but did not finish the view-model cleanup and rerun cycle before the recovery interrupt.

## Verification

Passed:
- `xcodegen generate`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`
  - quick-add review/finalize path passed during one run

Failed / incomplete:
- The targeted UI test suite still fails overall because `testFixtureScanReviewRecoversDraftStateAfterRelaunch` could not reliably detect the pushed review screen after scan import.
- A later rerun also exposed duplicate saved-person rows in the quick-add UI test, indicating draft cleanup/state isolation still needs one more pass.
- Full suite not rerun to green.
- Manual simulator smoke check not completed/documented.

## Diagnostics

Inspect the current T04 surfaces with:
- Review UI: launch app, create a quick-add draft, and open `Review Draft`
- Recovery UI: launch with fixture scan draft, relaunch without reset, then open People tab and look for `recoveredDraftRow`
- Persisted state: `CaptureFlowViewModel.refreshState()`, `RelationshipMemoryStore.loadUnfinishedDrafts()`, `RelationshipMemoryStore.fetchContacts()`
- Verification command in progress: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`

Stable UI identifiers added/used:
- `draftFullNameField`
- `draftEventField`
- `draftFinalizeButton`
- `draftReviewProcessingState`
- `draftReviewOverallConfidence`
- `recoveredDraftRow`
- `personDetailEvent`

## Deviations

- Used a disk-backed Application Support SwiftData store for runtime persistence instead of the earlier implicit default container location so relaunch recovery could be deterministic and resettable from launch arguments.

## Known Issues

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift::testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still failing; the scan-import path appears not to expose the expected review screen reliably to XCTest.
- Duplicate saved-contact rows appeared in a later quick-add UI test rerun. `RelationshipMemoryStore.deleteDraft(id:)` is now in place, but `CaptureFlowViewModel` still needs the cleanup path completed and reverified.
- Full slice verification and manual simulator smoke check remain incomplete.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — real draft review/edit/finalize screen
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — reusable confidence-aware editable field row
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — blocked-save and processing-status explanation card
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — draft refresh/edit/finalize/recovery orchestration and saved-contact exposure
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — review entrypoint from capture home
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — create-draft then navigate into review flow
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — scan import now routes toward review flow
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recovery row plus minimal saved-people list
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — finalized person detail with encounter/source context
- `AllMyCircles/App/RootView.swift` — tab runtime composition for capture and people flows
- `AllMyCircles/App/AllMyCirclesApp.swift` — disk-backed/resettable store initialization
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — disk store path/reset support plus draft deletion helper
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — real quick-add and scan recovery UI tests
- `AllMyCirclesUITests/Support/UITestSupport.swift` — configurable reset/no-reset launch helper
