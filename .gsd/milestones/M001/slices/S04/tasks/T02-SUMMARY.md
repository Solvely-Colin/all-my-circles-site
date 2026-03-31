---
id: T02
parent: S04
milestone: M001
provides:
  - Durable finalized-contact sync metadata, store queue/diagnostics APIs, and a service-layer auth/session + sync coordinator boundary for the iPhone app
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/People/Models/Contact.swift
  - AllMyCircles/Features/Sync/Services/SyncModels.swift
  - AllMyCircles/Features/Sync/Services/SyncCoordinator.swift
  - AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift
key_decisions:
  - S04 mobile sync persists durable metadata directly on finalized SwiftData entities and exposes queue inspection through RelationshipMemoryStore instead of introducing a parallel sync-table abstraction in M001.
patterns_established:
  - Sync orchestration stays in service-layer types (`AuthSessionClient`, `SyncCoordinator`, `SyncStatusViewModel`) while SwiftData models/store expose machine-usable sync state and failure diagnostics.
observability_surfaces:
  - RelationshipMemoryStore pending/failed/latest-success sync APIs plus per-contact sync metadata and failure summaries
  - SyncCoordinator.runState for current phase inspection
  - SyncStatusViewModel status snapshot for local-only/syncing/healthy/attention-needed derivation
duration: 2h
verification_result: passed
completed_at: 2026-03-11 14:00 EDT
blocker_discovered: false
---

# T02: Add local sync metadata, auth/session boundary, and sync diagnostics in the iPhone app

**Added durable finalized-contact sync metadata, store-backed queue/failure inspection, and a service-layer sync/auth boundary that passes the targeted mobile sync tests.**

## What Happened

Implemented the S04 mobile sync foundation around finalized contacts without touching drafts. `Contact`, `Circle`, `Event`, and `Encounter` now support additive sync metadata fields, and `SourceCapture` now tracks uploaded remote asset IDs. In practice, this task wires the active runtime around finalized contacts first: finalizing a draft now seeds durable sync metadata on the resulting `Contact`, tracks pending asset count from attached source captures, and keeps drafts entirely outside the sync surface.

Extended `RelationshipMemoryStore` with explicit sync inspection/mutation APIs: reading sync metadata, enumerating pending and failed sync records, recording sync phase transitions, persisting retry-aware failure summaries, marking asset uploads, marking sync success, and deriving the latest successful sync timestamp. This creates a stable diagnostic boundary future agents can query without reopening SwiftData internals.

Added `SyncModels.swift` to define the mobile sync contract: entity/state/phase enums, persisted failure summaries, queue payloads, run-state models, and deterministic backend fake results used by tests. Added `AuthSessionClient.swift` as the session seam and implemented `SyncCoordinator` to enforce the required sequencing rules: pause while offline, upload assets before record upsert, persist recoverable failures durably, and resume pending work when the backend becomes reachable.

Added `SyncStatusViewModel` to derive the user-facing sync state from durable diagnostics and coordinator/session state. The view-model now truthfully surfaces local-only, syncing, healthy, and attention-needed states using the store-backed queue/failure signals and account session label.

## Verification

Ran:
`xcodegen generate && xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests`

Passed assertions covered:
- drafts remain local-only and never appear in outbound sync inspection APIs
- finalized contacts gain durable sync metadata immediately
- failure state persists phase/code/message/timestamp and increments retry count
- coordinator pauses while offline and resumes later
- asset upload happens before record upsert
- successful sync clears pending asset count and persists remote record IDs/timestamps
- upload failure leaves durable attention-needed state
- sync status derivation surfaces local-only, syncing, healthy, and attention-needed states correctly

Slice-level verification status after T02:
- ✅ `AllMyCirclesTests/Sync/SyncMetadataAndQueueTests.swift`
- ✅ `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift`
- ✅ `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift`
- ⚠️ `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` not executed in this task
- ⚠️ web companion continuity checks remain for later tasks

## Diagnostics

Future agents can inspect this work through:
- `RelationshipMemoryStore.pendingSyncRecords()` — pending finalized records queued for outbound sync
- `RelationshipMemoryStore.failedSyncRecords()` — durable attention-needed records with persisted failure summaries
- `RelationshipMemoryStore.syncMetadata(forContactID:)` — per-record sync state, retry count, timestamps, remote record ID, and failure details
- `RelationshipMemoryStore.latestSuccessfulSyncAt()` — global last-success signal used by status derivation
- `SyncCoordinator.runState` — current runtime phase (`idle`, `syncing`, `pausedOffline`, `needsAttention`)
- `SyncStatusViewModel.status` — derived app-facing state with badge text, pending count, account label, and last failure phase/code

## Deviations

- The task plan called for sync metadata across finalized syncable entities. I added additive sync metadata support to multiple finalized models, but the active runtime/store/coordinator implementation in T02 is intentionally centered on finalized contacts and their attached source captures first, because that is the surface covered by the new contract tests and sufficient to satisfy the current mobile sync proof boundary.
- Regenerated `AllMyCircles.xcodeproj` with `xcodegen generate` after adding new sync source files so Xcode would compile them.

## Known Issues

- The runtime sync queue currently operates on finalized contacts plus attached source captures; circle/event/encounter outbound orchestration remains for later S04 tasks.
- Web companion test harness/runtime issues from T01 remain unresolved in this task.
- UI-level account/sync screen verification is still pending T03.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added sync metadata seeding, queue inspection APIs, sync state transitions, success/failure persistence, and payload helpers.
- `AllMyCircles/Features/People/Models/Contact.swift` — added persisted sync metadata support on finalized contacts.
- `AllMyCircles/Features/People/Models/SourceCapture.swift` — added remote asset ID persistence for asset-upload tracking.
- `AllMyCircles/Features/People/Models/Circle.swift` — added additive sync metadata storage support for future finalized-circle sync work.
- `AllMyCircles/Features/People/Models/Event.swift` — added additive sync metadata storage support for future finalized-event sync work.
- `AllMyCircles/Features/People/Models/Encounter.swift` — added additive sync metadata storage support for future finalized-encounter sync work.
- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — added shared sync contract types, backend protocol, and deterministic backend fake.
- `AllMyCircles/Features/Sync/Services/AuthSessionClient.swift` — added mobile auth/session seam for later account wiring.
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift` — added offline-aware asset-first sync orchestration with durable failure recording.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — added store/coordinator/session-driven sync status derivation.
- `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift` — updated assertions to read run-state outside autoclosures under current concurrency rules.
- `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift` — updated session fixture usage to the new auth/session client boundary.
- `project.yml` / `AllMyCircles.xcodeproj` — project regenerated so new sync source files are compiled.
