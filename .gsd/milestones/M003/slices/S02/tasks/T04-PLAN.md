---
estimated_steps: 4
estimated_files: 7
---

# T04: Extend the shared web loader with all-contacts query, pagination, and selected-person timeline projection

**Slice:** S02 — All-contacts workspace search, organization, and timeline
**Milestone:** M003

## Description

Deepen the shared workspace loader established in S01 so one request-scoped projection now returns all-contacts rows, query state, filters, pagination, and selected-person timeline detail alongside the existing plan/sync diagnostics.

## Steps

1. Add a canonical workspace query/result shape in `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` covering query text, circle/event filters, sort, page metadata, stable row ids, empty-state diagnostics, and selected-person timeline projection.
2. Extend `web-companion/lib/data/people.ts` and `web-companion/lib/data/people.js` so `getCompanionWorkspaceData()` accepts and returns that all-contacts workspace state while preserving the existing S01 `planPanel`, `blockedCreate`, and `featureGates` from the same request-scoped snapshot.
3. Update `web-companion/src/support/renderPeopleSyncCompanion.ts` and `web-companion/src/support/renderPeopleSyncCompanion.js` to expose the richer workspace query state and selected-person timeline data to page-level render contracts.
4. Make the new persistence and loader contract tests pass, proving the authoritative loader now returns truthful all-contacts workspace state rather than `recentPeople` plus ad hoc helpers.

## Must-Haves

- [ ] One request-scoped loader remains authoritative for plan status, sync state, all-contacts rows, and selected-person timeline projection; no route-local duplicate fetch logic is introduced.
- [ ] The loader exposes stable query/pagination/selection diagnostics so future slices can reuse the row-selection contract for bulk edit, export, and follow-up context.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-query.contract.tsx"`

## Observability Impact

- Signals added/changed: Workspace query summary, applied filters, page metadata, selected row id, and empty-state diagnostics become explicit loader outputs.
- How a future agent inspects this: Query the store-level workspace result, inspect `getCompanionWorkspaceData()` output, or run the new loader contract test.
- Failure state exposed: Empty/filter mismatch and selected-row drift become inspectable structured state instead of route-specific UI inference.

## Inputs

- `T03` widened sync/live workspace contract — supplies the truthful all-contacts data this loader will project.
- `web-companion/lib/data/people.ts` from S01 — the established request-scoped composition seam that S02 must extend instead of bypassing.

## Expected Output

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/people.js`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/src/support/renderPeopleSyncCompanion.js`, `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`, and `web-companion/src/__tests__/people-workspace-query.contract.tsx` — the authoritative all-contacts workspace loader and its supporting store/query contract.
