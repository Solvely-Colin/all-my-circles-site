---
id: T03
parent: S02
milestone: M003
provides:
  - Truthful hosted workspace sync payloads plus continuity-authenticated live workspace reads for the all-contacts contract.
key_files:
  - AllMyCircles/Features/Sync/Services/SyncModels.swift
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift
  - backend/schema/sync-schema.sql
  - web-companion/lib/data/live-people.ts
  - web-companion/lib/data/live-people.js
key_decisions:
  - Carried workspace-grade memberships, encounter context, and source-capture references on the contact sync contract and backend contact row instead of inventing a separate web-only live model.
patterns_established:
  - Live workspace auth now requires the continuity session seam (`continuityUserId` + `continuityBearerToken`) and surfaces structured auth/config/invalid-payload failures.
  - Hosted contact upserts publish workspace-supporting nested context arrays so mobile sync and web live reads share one relationship-memory vocabulary.
observability_surfaces:
  - backend/schema/sync-schema.sql workspace_contact_projection and workspace_contact_timeline_projection
  - Structured hosted failure codes/messages preserved by LiveSyncBackendClient
  - web-companion live workspace auth/payload assertions in people-live-workspace.test.js
duration: 2h
verification_result: passed
completed_at: 2026-03-15 12:41:44 EDT
blocker_discovered: false
---

# T03: Widen the sync/backend workspace contract and live auth beyond recent-only snapshots

**Shipped a workspace-grade hosted sync contract and continuity-token-authenticated live workspace reader so the live path no longer depends on blank contact shells or `Bearer userId` fallback.**

## What Happened

I widened the canonical sync contract in `SyncModels.swift` so a contact payload now carries real contact identity fields plus circle memberships, encounter/event context, and source-capture references. In `RelationshipMemoryStore.swift`, I changed the store-owned payload builder to derive that richer contract from authoritative relationship-memory data: contact organization/notes/interest tags, saved circle memberships, sorted encounter timeline context, and resolved source-capture remote IDs.

I then updated `LiveSyncBackendClient.swift` so hosted `/contacts` upserts send those real fields and nested workspace arrays instead of blank strings/empty lists. I also changed hosted HTTP failure handling to decode structured `{ code, message }` bodies before falling back to redacted transport summaries, which makes the new workspace invalid-payload failures first-class diagnostics.

On the backend contract side, I added additive contact workspace JSON columns and two inspection views in `backend/schema/sync-schema.sql`: `workspace_contact_projection` for workspace rows/search context and `workspace_contact_timeline_projection` for encounter timeline inspection.

On the web live path, I updated `web-companion/lib/data/live-people.ts` and `.js` to require the continuity auth seam, validate that live payloads include an all-contacts workspace projection, normalize that workspace shape, and search across workspace rows instead of `recentPeople`. I also kept the live workspace normalizer permissive enough to accept the current timeline fixture without requiring query metadata yet, so remaining slice failures stay localized to the later loader/render tasks rather than failing early on payload parsing.

## Verification

Task-level verification passed:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/WorkspaceSyncContractTests`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace.test.js"`

Slice-level verification was also run to record current status:

- ✅ `AllMyCirclesTests/WorkspaceSyncContractTests`
- ✅ `web-companion/src/__tests__/people-live-workspace.test.js`
- ❌ `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests` — still blocked by the known free-tier entitlement-limit fixture issue that T04 is expected to address at the store/query layer.
- ❌ `web-companion/src/__tests__/people-workspace-query.contract.tsx` — loader still does not expose `workspaceRows`, query summary, pagination, or empty-state projection.
- ❌ `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` — selected-person detail seam now passes again, but people/circles workspace renders still do not project `workspaceRows` / selected timeline state.
- ❌ `bash scripts/verify-m003-s02-workspace.sh` — red only on the known remaining T04/T05 gaps above.

## Diagnostics

Future agents can inspect this task by:

- reading `AllMyCircles/Features/Sync/Services/SyncModels.swift` for the widened contact-owned workspace payload,
- reading `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` for the hosted request shape and structured failure decoding,
- reading `backend/schema/sync-schema.sql` for `workspace_contact_projection` and `workspace_contact_timeline_projection`,
- running `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/WorkspaceSyncContractTests`,
- running `bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace.test.js"`,
- running `bash scripts/verify-m003-s02-workspace.sh` to see the remaining loader/render gaps.

## Deviations

None.

## Known Issues

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests` is still red because the current over-limit fixture path trips the free-tier entitlement gate before T04’s all-contacts workspace query work lands.
- `web-companion/src/__tests__/people-workspace-query.contract.tsx` is still red because `getCompanionWorkspaceData()` has not yet been extended to return `workspaceRows`, query metadata, pagination, selected identity, or filter-scoped empty-state diagnostics.
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` still fails at the people/circles workspace render layer because page/render helpers do not yet project the shared all-contacts workspace/timeline state.

## Files Created/Modified

- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — widened the canonical sync payload with membership, encounter, and source-capture workspace context.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — derived the richer hosted payload from relationship-memory data and resolved source-capture remote IDs into the workspace contract.
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` — sent the richer hosted contact payload and preserved structured backend failure codes/messages.
- `backend/schema/sync-schema.sql` — added additive contact workspace JSON columns plus row/timeline projection views.
- `web-companion/lib/data/live-people.ts` — switched live auth to continuity credentials, validated/normalized workspace payloads, and searched all workspace rows instead of `recentPeople`.
- `web-companion/lib/data/live-people.js` — kept the runnable JS live adapter aligned with the authored TS contract.
- `.gsd/DECISIONS.md` — recorded the hosted workspace-context carrier/auth boundary for downstream tasks.
- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — marked T03 complete.
- `.gsd/STATE.md` — advanced the next action to T04 and recorded the remaining slice reds.
