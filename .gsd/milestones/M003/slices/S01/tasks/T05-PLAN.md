---
estimated_steps: 4
estimated_files: 7
---

# T05: Render web workspace entitlement panels, blocked-create messaging, and close slice verification

**Slice:** S01 — Entitlement truth and over-limit access contract
**Milestone:** M003

## Description

Finish S01 by making the web workspace consume and render the same entitlement snapshot as iOS, preserving people/circles/search reads while showing plan usage and blocked-create or locked-upgrade states, then close the slice with the full verification script.

## Steps

1. Extend `web-companion/lib/data/people.ts` and `web-companion/src/support/renderPeopleSyncCompanion.ts` so server-rendered workspace helpers expose entitlement badge, usage, refresh diagnostics, and blocked-create/feature-gate metadata alongside people/circle/search data.
2. Update `web-companion/app/(app)/people/page.tsx` and `web-companion/app/(app)/circles/page.tsx` to render visible plan-status panels plus a disabled "Add contact" / upgrade control and over-limit messaging while keeping recent people, circles, and search results readable.
3. Make `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` and `web-companion/src/__tests__/people-entitlement-continuity.test.js` pass with explicit structured failure handling for missing or stale entitlement payloads.
4. Finish `scripts/verify-m003-s01-entitlement-contract.sh` by running the full mobile unit/UI and web suite list green, and treat that script as the slice closeout command.

## Must-Haves

- [ ] Web workspace routes visibly preserve browse/search access while over limit and render explicit plan/blocked-create state from the entitlement snapshot.
- [ ] The slice closes with one executable verification script that proves backend contract, store enforcement, iOS UI, and web rendering together.

## Verification

- `bash scripts/verify-m003-s01-entitlement-contract.sh`

## Observability Impact

- Signals added/changed: Web workspace pages gain a durable entitlement inspection surface with badge, usage, refresh metadata, and failure/blocked-create messaging.
- How a future agent inspects this: Run the workspace entitlement tests, inspect the render helper output, and use the slice verification script for one-command diagnosis.
- Failure state exposed: Missing entitlement payloads, stale snapshots, or hidden over-limit gating on web become explicit structured test failures instead of empty-state regressions.

## Inputs

- `T02` web companion snapshot contract, `T03` store enforcement, and `T04` iOS entitlement surface — the web UI must mirror the same normalized fields, blocked-create semantics, and diagnostics vocabulary.
- `web-companion/app/(app)/people/page.tsx` and `web-companion/src/support/renderPeopleSyncCompanion.ts` — existing request-scoped web workspace seams that S01 extends.

## Expected Output

- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, `web-companion/lib/data/people.ts`, `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`, `web-companion/src/__tests__/people-entitlement-continuity.test.js`, and `scripts/verify-m003-s01-entitlement-contract.sh` — finished web entitlement surfaces including a visible blocked-create control and the truthful slice closeout command.
