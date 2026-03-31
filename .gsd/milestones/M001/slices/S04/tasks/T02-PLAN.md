---
estimated_steps: 5
estimated_files: 8
---

# T02: Add local sync metadata, auth/session boundary, and sync diagnostics in the iPhone app

**Slice:** S04 — Account-backed sync and web companion integration
**Milestone:** M001

## Description

Implement the core mobile sync foundation without breaking local-first behavior. This task adds additive sync metadata to finalized entities, store inspection/mutation APIs, and a dedicated auth/session plus sync coordinator boundary that can upload assets, upsert records, resume on reconnect, and persist diagnosable failure state.

## Steps

1. Extend finalized syncable models or companion sync records with stable remote IDs, sync state, timestamps, retry counts, and redacted failure summaries while leaving drafts untouched.
2. Add `RelationshipMemoryStore` APIs for fetching pending, failed, and synced entities plus writing sync transitions in a durable, testable way.
3. Introduce auth/session and backend client protocols so the app can sign in later and sync without pushing networking into SwiftUI views.
4. Implement the sync coordinator rules for asset upload sequencing, record upsert, reconnect/resume, and durable failure-state recording.
5. Run the targeted sync unit tests and refine the implementation until the store/coordinator/state-derivation contract passes.

## Must-Haves

- [ ] Finalized records gain durable sync metadata; drafts remain local-only for M001.
- [ ] Asset upload and relational record sync are tracked as separate phases with visible failure state.
- [ ] The sync boundary is service-layer code, not embedded in SwiftUI views.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests`
- Inspect passing assertions for reconnect/resume, asset-upload ordering, and failure metadata persistence.

## Observability Impact

- Signals added/changed: Per-record sync state, last attempted sync, last successful sync, retry count, asset upload phase, and stable failure code/message fields.
- How a future agent inspects this: `RelationshipMemoryStore` sync query APIs and sync test fixtures expose pending, failed, and healthy states without opening SwiftData internals.
- Failure state exposed: Recoverable sync failures become durable model/store state instead of transient console noise.

## Inputs

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — current local truth boundary that S04 must extend rather than bypass.
- `AllMyCircles/Features/People/Models/*.swift` — finalized entity models that need additive sync metadata.
- S04 research recommendation — sync finalized records only, keep drafts local-only, and separate asset upload from record upsert.

## Expected Output

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — sync metadata/query/mutation support.
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift` — dedicated orchestration boundary.
- `AllMyCircles/Features/Sync/Services/AuthSessionClient.swift` and related backend client protocols — mobile session/backend seam.
- Finalized entity models updated with additive sync metadata or references to companion sync records.
