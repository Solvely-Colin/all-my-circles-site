---
id: T01
parent: S02
milestone: M003
provides:
  - Failing-first S02 persistence, sync-contract, and web workspace proofs plus a slice verifier that rejects zero-test false greens.
key_files:
  - AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift
  - AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift
  - web-companion/src/__tests__/people-live-workspace.test.js
  - web-companion/src/__tests__/people-workspace-query.contract.tsx
  - web-companion/src/__tests__/people-workspace-timeline.contract.tsx
  - scripts/verify-m003-s02-workspace.sh
key_decisions:
  - Encoded the S02 contract against existing store/loader/page seams so failures land on missing all-contacts, continuity-auth, and selected-timeline behavior rather than missing test harness files.
patterns_established:
  - The slice verifier runs named Swift and node:test phases individually and fails zero-test false greens explicitly.
observability_surfaces:
  - Named contract tests, structured failure assertions (`sync.live.invalid_payload`, continuity-auth headers, no recentPeople fallback), and `bash scripts/verify-m003-s02-workspace.sh`.
duration: 1h
verification_result: failed
completed_at: 2026-03-14T23:48:00-04:00
blocker_discovered: false
---

# T01: Add failing proof and a named verifier for all-contacts workspace query, live auth, and timeline state

**Added failing-first S02 persistence/sync/web contract tests and a zero-test-guarded verifier; the web proofs now fail on the intended missing workspace behavior, while the Swift phases are still blocked by pre-existing project merge conflicts that T02 is already scoped to repair.**

## What Happened

I created the six planned proof artifacts for S02:

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`
- `web-companion/src/__tests__/people-live-workspace.test.js`
- `web-companion/src/__tests__/people-workspace-query.contract.tsx`
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`
- `scripts/verify-m003-s02-workspace.sh`

The new Swift proof encodes the all-contacts workspace boundary in three ways:
- query/search/filter/sort behavior must operate across the synchronized relationship-memory set,
- selected-person timeline/detail must resolve beyond the current recent-only top-20 shell,
- empty-state diagnostics must stay structured and must not suggest a `recentPeople` fallback.

The new sync-contract proof encodes that hosted workspace sync must carry workspace-grade contact context — organization, notes, interest tags, circle membership, encounter/event context, and source-capture references — and that invalid hosted payloads must surface a structured failure code/message instead of collapsing to a transport-level HTTP summary.

The new web proofs encode both must-haves from the task plan:
- all-contacts query semantics are locked so S02 cannot pass with `recentPeople` filtering,
- live reads are locked to the continuity auth seam so S02 cannot pass with `Bearer userId` fallback.

They also include diagnosable failure-path assertions, not just happy-path rendering checks:
- incomplete live workspace payloads must reject with a structured invalid-payload error,
- filter-scoped empty states must expose explicit diagnostics,
- Swift empty-state diagnostics must not suggest `recentPeople` as a silent fallback.

The verifier script runs the two Swift phases and three web phases individually, prints each phase log, and rejects zero-test false greens for both XCTest and `node:test` output.

## Verification

Commands run:

- `cd web-companion && node scripts/run-tests.mjs people-live-workspace.test.js`
- `cd web-companion && node scripts/run-tests.mjs people-workspace-query.contract.tsx`
- `cd web-companion && node scripts/run-tests.mjs people-workspace-timeline.contract.tsx`
- `bash scripts/verify-m003-s02-workspace.sh`

Observed results:

- `people-live-workspace.test.js` ran 3 tests and failed for the intended missing S02 behavior:
  - auth still sends `Bearer user-live-123` instead of the continuity bearer token,
  - incomplete all-contacts payloads are still accepted instead of rejected,
  - live search still collapses to the `recentPeople` subset.
- `people-workspace-query.contract.tsx` ran 2 tests and failed for the intended missing S02 loader behavior:
  - `getCompanionWorkspaceData()` does not yet expose `workspaceRows`, query summary, pagination, or selected-row identity,
  - empty-state diagnostics are still missing.
- `people-workspace-timeline.contract.tsx` ran 3 tests with 1 pass / 2 fails:
  - the detail seam still exposes a person timeline fixture,
  - the people and circles workspace renders do not yet expose all-contacts workspace rows or selected-person timeline projection.
- `bash scripts/verify-m003-s02-workspace.sh` failed overall, as expected for T01.

Swift verification is still blocked earlier than the new assertions because the existing repo state contains unresolved merge conflicts in `AllMyCircles.xcodeproj/project.pbxproj`, so `xcodebuild` cannot open the project yet. That blocker is pre-existing and aligns with planned task T02.

## Diagnostics

Future agents can inspect this task by:

- reading the five new contract-test files for the intended S02 boundary,
- running `bash scripts/verify-m003-s02-workspace.sh` for the named phase breakdown,
- using the failure messages in the web tests to see exactly which S02 behaviors are still absent:
  - continuity-token auth headers,
  - rejection of incomplete all-contacts payloads,
  - request-scoped all-contacts workspace rows/query metadata,
  - selected-person timeline/context projection.

## Deviations

None.

## Known Issues

- `xcodebuild` cannot execute any XCTest phase yet because `AllMyCircles.xcodeproj/project.pbxproj` is already conflict-damaged in the current branch state.
- Several shipped web runtime files still contain merge markers outside the new tests (`web-companion/server.mjs`, `web-companion/src/support/renderPeopleSyncCompanion.{js,ts}`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/globals.css`), which is why browser/runtime verification remains deferred to T02.
- I did not repair those merge conflicts in T01 because the slice plan explicitly assigns that baseline-repair work to T02.

## Files Created/Modified

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` — failing-first all-contacts workspace projection proof over store/view-model seams.
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — failing-first hosted workspace sync contract and structured failure-diagnostic proof.
- `web-companion/src/__tests__/people-live-workspace.test.js` — failing-first live continuity auth/payload/search contract proof.
- `web-companion/src/__tests__/people-workspace-query.contract.tsx` — failing-first request-scoped loader shape proof for rows/query/pagination/empty-state/selection.
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` — failing-first people/circles timeline/selection render contract proof with preserved S01 plan diagnostics.
- `scripts/verify-m003-s02-workspace.sh` — slice verifier with named phases and zero-test guards.
- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — marked T01 complete.
- `.gsd/milestones/M003/slices/S02/tasks/T01-SUMMARY.md` — recorded execution, verification, diagnostics, and remaining blockers.
