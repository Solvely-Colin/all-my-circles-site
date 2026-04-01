---
id: T03
parent: S04
milestone: M001
provides:
  - Real app-shell sync/account tab wiring with truthful mobile status and retry diagnostics
key_files:
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift
  - AllMyCircles/Features/Sync/Views/SyncStatusView.swift
  - AllMyCircles.xcodeproj/project.pbxproj
key_decisions:
  - Seeded sync runtime state is composed at app startup via the real session/coordinator/view-model boundary instead of adding a separate debug-only sync shell.
patterns_established:
  - Mobile sync surfaces are first-class tabs driven by durable store diagnostics plus service-layer session/coordinator state, with stable accessibility identifiers on every user-visible inspection row.
observability_surfaces:
  - Sync tab badges/rows (`syncStatusBadge`, `syncPendingCountLabel`, `syncLastSyncedLabel`, `syncFailurePhaseLabel`, `syncFailureCodeLabel`, `syncRetryButton`) and `SyncStatusViewModel.retrySync()` over `SyncCoordinator.resumeIfPossible()`
duration: 2h
verification_result: passed
completed_at: 2026-03-11T14:07:00-04:00
blocker_discovered: false
---

# T03: Ship the mobile account/sync surface and app composition wiring

**Added a real Sync tab to the mobile shell, wired it to the session/coordinator stack, and shipped retry-aware sync diagnostics with stable UI-test anchors.**

## What Happened

I extended `AllMyCirclesApp` to compose the new sync stack at startup: `AuthSessionClient`, `SyncCoordinator`, and `SyncStatusViewModel` now live alongside the existing capture flow and are passed into the real root shell. Seeded sync scenarios now set both persisted sync metadata and runtime session/coordinator state so UI tests exercise the shipped composition path instead of a fake debug entry.

I updated `RootView` to add a fourth `Sync` tab without disrupting Capture, People, or Circles. The tab icon now reflects the current sync state, and the root refresh tasks keep the sync status surface in step with local draft/contact mutations.

I expanded `SyncStatusViewModel` from a pure snapshot loader into a user-facing presentation model with account-mode copy, status summary text, formatted last-sync labels, failure summaries, and a real `retrySync()` action that routes through `SyncCoordinator.resumeIfPossible()` and then refreshes durable state.

I created `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` as the shipped account/sync surface. It exposes signed-out/local-only, healthy, syncing, and attention-needed states; shows pending count and last sync time; surfaces failure phase/code without raw payloads; and includes a retry/check-sync button with stable accessibility identifiers used by the UI test.

Because the new view was a new source file, I also added it to `AllMyCircles.xcodeproj/project.pbxproj` so the app target compiles it normally.

## Verification

Passed:
- `xcodebuild -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/AccountSyncStatusUITests test`
  - `SyncStatusViewModelTests` executed and passed.
  - `AccountSyncStatusUITests` executed and passed against the real Sync tab.

Manual runtime confidence:
- The UI test now opens the Sync tab from the real app shell and verifies local-only, healthy, and attention-needed seeded states by reading the visible labels/controls.

Slice-level status from this task:
- S04 mobile sync status unit/UI verification: pass
- Remaining S04 slice verification (other sync tests, web companion tests, integrated mobile→web proof): not run in this task

## Diagnostics

Future agents can inspect this work through the shipped Sync tab and these stable identifiers:
- `syncStatusBadge`
- `syncAccountModeLabel`
- `syncSummaryLabel`
- `syncPendingCountLabel`
- `syncLastSyncedLabel`
- `syncConnectedAccountLabel`
- `syncFailurePhaseLabel`
- `syncFailureCodeLabel`
- `syncFailureSummaryLabel`
- `syncRetryButton`

Runtime behavior remains grounded in existing durable surfaces from T02:
- `RelationshipMemoryStore.pendingSyncRecords()`
- `RelationshipMemoryStore.failedSyncRecords()`
- `RelationshipMemoryStore.latestSuccessfulSyncAt()`
- `SyncCoordinator.runState`
- `SyncStatusViewModel.status`

## Deviations

- The task plan named `PeopleOrganizationViewModel.swift` and `UITestSeeder.swift` as likely touch points, but the shipped UI work did not require changing them. Instead, the key composition change happened in `AllMyCirclesApp.swift`, plus a new `SyncStatusView.swift` file and the Xcode project wiring needed to compile it.

## Known Issues

- The older targeted selector form from the slice docs (`-only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`) still appears environment-sensitive; using the concrete test bundle/class selector (`-only-testing:AllMyCirclesUITests/AccountSyncStatusUITests`) executes the UI test correctly here.
- Existing non-S04 UI regressions remain elsewhere in the suite (`CaptureReviewFlowUITests`, one `ContextualRecallUITests` path) and were not addressed in this task.

## Files Created/Modified

- `AllMyCircles/App/AllMyCirclesApp.swift` — composed auth/session + sync services at startup and applied seeded runtime sync state for UI-test scenarios.
- `AllMyCircles/App/RootView.swift` — added the real Sync tab and shell-level refresh wiring for the sync status surface.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — added presentation helpers, formatted labels, and retry orchestration for the user-facing sync screen.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — new shipped sync/account screen with stable accessibility identifiers and retry affordance.
- `AllMyCircles.xcodeproj/project.pbxproj` — added `SyncStatusView.swift` to the app target and Sync feature group.
