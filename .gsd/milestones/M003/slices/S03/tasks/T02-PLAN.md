---
estimated_steps: 4
estimated_files: 9
---

# T02: Extend the shared workspace loader with action descriptors and a curated export projection

**Slice:** S03 — Bulk edit, CSV export, and premium workspace actions
**Milestone:** M003

## Description

Add the shared action/export contract that S03 needs by extending the authoritative workspace seams with premium action descriptors, explicit selection semantics, seeded/live action adapters, and a curated CSV projection rather than route-local heuristics.

## Steps

1. Extend `RelationshipMemoryStore.swift` with the authoritative bulk circle membership helper and curated workspace export projection used to define safe field selection and explicit target semantics at the data boundary.
2. Add `web-companion/lib/data/workspace-actions.ts` / `.js` to hold workspace action types, blocking reasons, explicit selection handling, seeded state mutation, live action/export adapter hooks, and CSV mapping helpers.
3. Update `web-companion/lib/data/people.ts` / `.js` so `getCompanionWorkspaceData()` returns action descriptors, selection metadata, and export state from the same request-scoped workspace snapshot used for S01 plan truth and S02 query/timeline truth.
4. Update `web-companion/lib/data/live-people.ts` / `.js` and `web-companion/src/support/renderPeopleSyncCompanion.ts` / `.js` so live action/export behavior reuses continuity auth, carries explicit target/query state, and renders the new action contract for cheap contract testing.

## Must-Haves

- [ ] One shared workspace action/export contract exists and derives premium gating from S01 entitlement truth instead of route-local tier checks.
- [ ] The curated CSV mapper explicitly excludes internal sync/source fields while still producing relationship-useful columns from real workspace/detail data.

## Verification

- Targeted store, live-action, and export contract tests pass against the new shared boundary.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceActionTests && bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace-actions.test.js && node scripts/run-tests.mjs people-workspace-export.contract.tsx"`

## Observability Impact

- Signals added/changed: Action descriptors, selection semantics, live action error codes, and CSV metadata become part of the shared workspace payload.
- How a future agent inspects this: Inspect `RelationshipMemoryStore` helpers, `workspace-actions.ts`, and `getCompanionWorkspaceData()` output or rerun the targeted contract tests.
- Failure state exposed: Missing live action support, unsafe export fields, or action gating drift now fail with stable reason codes and assertions instead of surfacing as ambiguous server/UI behavior.

## Inputs

- `.gsd/milestones/M003/slices/S03/S03-PLAN.md` — defines the shared action/export boundary this task must establish.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `web-companion/lib/data/people.ts`, and `web-companion/lib/data/live-people.ts` — are the current authoritative workspace seams from S01/S02 that this task extends.

## Expected Output

- `RelationshipMemoryStore.swift`, `web-companion/lib/data/workspace-actions.ts`, `web-companion/lib/data/workspace-actions.js`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/people.js`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/data/live-people.js`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, and `web-companion/src/support/renderPeopleSyncCompanion.js` — one shared premium workspace action/export contract that downstream UI and server routes can consume directly.
