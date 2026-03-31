---
id: T03
parent: S01
milestone: M002
provides:
  - Runtime-selectable web people reads that use either deterministic seeds or a structured live continuity adapter path
key_files:
  - web-companion/lib/data/live-people.ts
  - web-companion/lib/data/people.ts
  - web-companion/lib/auth/session.ts
  - web-companion/src/__tests__/people-live-continuity.test.js
  - web-companion/scripts/run-tests.mjs
key_decisions:
  - Route `live-continuity` (and optional `AMC_WEB_CONTINUITY_RUNTIME=live`) through a dedicated live people adapter while keeping existing seed snapshots for deterministic contract tests
patterns_established:
  - Web continuity failures must surface stable structured live-read errors like `sync.live.config_missing` and `sync.live.continuity_unavailable` instead of falling back to seeded-looking empty states
observability_surfaces:
  - web-companion/lib/data/live-people.ts structured error codes/statuses, web continuity tests, scripts/verify-s01-live-continuity.sh web and smoke phases
duration: 90m
verification_result: passed
completed_at: 2026-03-11T18:15:00-04:00
blocker_discovered: false
---

# T03: Replace seeded web continuity reads with a live adapter path

**Added a live web people adapter behind the existing data/session seams and converted the failing web continuity proof into passing structured live-path tests.**

## What Happened

Added `web-companion/lib/data/live-people.ts` as the live continuity adapter for people reads. It supports runtime injection for tests, an HTTP-backed hosted path for real runtime use, payload validation, and stable structured errors for missing auth, missing config, failed fetches, invalid payloads, and continuity unavailability.

Updated `web-companion/lib/data/people.ts` so the existing list/detail/search/sync-panel APIs now select between deterministic seed snapshots and the live adapter path. The seed-backed contract remains unchanged for the existing continuity proof, while `live-continuity` and optional `AMC_WEB_CONTINUITY_RUNTIME=live` now route through the live path instead of crashing on an unknown seed. Search behavior for live snapshots is derived from the returned people detail data so page contracts stay stable without requiring seeded search fixtures.

Extended `web-companion/lib/auth/session.ts` so the web session seam can carry continuity-specific identity/token context without breaking existing seed-mode callers. Also updated the JS runtime mirrors used by the Node test harness so the repo’s current direct ESM test execution keeps matching the shipped TS source.

Converted the failing-first live web proof in `src/__tests__/people-live-continuity.test.js` into passing assertions that verify both happy-path live reads and structured failure-path behavior. Also fixed the local test runner so the plan’s `.contract.tsx` and `.integration.tsx` verification command resolves to the repo’s actual `.test.js` files instead of failing with a file lookup error.

## Verification

- Ran `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
  - Passed after updating `web-companion/scripts/run-tests.mjs` to translate the plan’s contract/integration filenames into the repo’s executable `.test.js` files.
- Ran `bash scripts/verify-s01-live-continuity.sh`
  - Web live continuity integration phase passed.
  - Live continuity smoke flow passed.
  - Mobile live backend contract phase still fails with the pre-existing simulator launch issue: `Simulator device failed to launch com.allmycircles.ios` / `Application failed preflight checks`.
- Ran `cd web-companion && npm run lint`
  - Failed because `web-companion/package.json` does not define a `lint` script yet.

## Diagnostics

Future agents can inspect this work through:

- `web-companion/lib/data/live-people.ts` for structured live-read error codes:
  - `sync.live.auth_missing`
  - `sync.live.config_missing`
  - `sync.live.fetch_failed`
  - `sync.live.invalid_payload`
  - `sync.live.continuity_unavailable`
- `web-companion/lib/data/people.ts` for the explicit runtime-selection rule between seed and live continuity modes.
- `web-companion/src/__tests__/people-live-continuity.test.js` for executable proof of both hosted-path success and failure behavior.
- `bash scripts/verify-s01-live-continuity.sh` for the highest-signal slice-level check; web phases are now green and the remaining red phase is mobile simulator launch.

## Deviations

- The web test runner needed a small compatibility fix so the task plan’s verification command using `.contract.tsx` and `.integration.tsx` names maps to the repo’s actual executable `.test.js` files.

## Known Issues

- `cd web-companion && npm run lint` is still unavailable because the package has no `lint` script.
- Slice-level verification remains partially red because the mobile phase still hits the existing simulator launch blocker `Application failed preflight checks`.
- The live web adapter currently expects a hosted endpoint that returns the existing companion snapshot shape for the S01-supported people/circles continuity surface; broader live schema coverage remains for later slice work.

## Files Created/Modified

- `web-companion/lib/data/live-people.ts` — added the structured live continuity adapter, HTTP runtime path, and stable live-read error types.
- `web-companion/lib/data/live-people.js` — added the JS runtime mirror so Node-based tests can execute the new live adapter path.
- `web-companion/lib/data/people.ts` — routed shared people reads through seed or live continuity selection while preserving existing seed contracts.
- `web-companion/lib/data/people.js` — updated the JS runtime mirror to match the new live/seed selection logic.
- `web-companion/lib/auth/session.ts` — extended the web session seam with continuity-specific identity/token fields while keeping current auth behavior.
- `web-companion/lib/auth/session.js` — updated the JS runtime mirror for the session seam used by tests.
- `web-companion/src/__tests__/people-live-continuity.test.js` — replaced failing-first expectations with passing live-path success and structured error assertions.
- `web-companion/scripts/run-tests.mjs` — taught the local test runner to resolve planned contract/integration filenames to the repo’s actual executable test files.
- `.gsd/milestones/M002/slices/S01/S01-PLAN.md` — marked T03 complete.
- `.gsd/DECISIONS.md` — recorded the web live continuity runtime-selection decision for downstream work.
