---
estimated_steps: 4
estimated_files: 7
---

# T03: Widen the sync/backend workspace contract and live auth beyond recent-only snapshots

**Slice:** S02 — All-contacts workspace search, organization, and timeline
**Milestone:** M003

## Description

Make the live workspace path truthful by expanding the synchronized/backend contract to carry workspace-grade relationship context and by switching live web auth to the continuity session seam instead of `Bearer userId`.

## Steps

1. Extend `AllMyCircles/Features/Sync/Services/SyncModels.swift` and `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` so contact-owned sync payloads include the organization, notes, interest tags, memberships, encounter/event context, and source-capture references needed for workspace rows and timelines.
2. Update `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` to send the richer hosted payload shape rather than blank contact detail fields, keeping failure codes structured and redacted.
3. Add additive workspace-oriented projections in `backend/schema/sync-schema.sql` and teach `web-companion/lib/data/live-people.ts` / `web-companion/lib/data/live-people.js` to decode that richer all-contacts payload while authenticating with `continuityUserId` and `continuityBearerToken`.
4. Make the new sync-contract and live-workspace tests pass so the live path proves it no longer depends on recent-only data or mismatched auth headers.

## Must-Haves

- [ ] The live workspace payload carries enough relationship context to support all-contacts organization and selected-person timeline views without inventing a second web-only model.
- [ ] Live web requests use the continuity auth seam and preserve structured auth/config/invalid-payload failures instead of falling back to `Bearer userId` or empty results.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/WorkspaceSyncContractTests`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace.test.js"`

## Observability Impact

- Signals added/changed: Hosted workspace payload shape, continuity-auth headers, and structured live workspace failure codes become first-class inspection surfaces.
- How a future agent inspects this: Read the sync payload types, backend workspace projection SQL, and live workspace tests to confirm what data and auth the live path now requires.
- Failure state exposed: Incomplete workspace payloads, missing continuity auth, or transport failures remain structured contract failures instead of silent recent-only fallback.

## Inputs

- `T02` conflict-free runtime seams — required before widening payload/auth logic so errors localize to the new contract rather than old merge damage.
- `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` and the S02 failing sync/web tests from `T01` — establish the current hosted contract shape and the new workspace-grade behavior this task must satisfy.

## Expected Output

- `backend/schema/sync-schema.sql`, `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/data/live-people.js`, and `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — a truthful workspace-grade live contract with continuity-token auth.
