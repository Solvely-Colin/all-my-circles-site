---
estimated_steps: 4
estimated_files: 7
---

# T03: Replace seeded web continuity reads with a live adapter path

**Slice:** S01 — Live backend continuity and proof hardening
**Milestone:** M002

## Description

Teach the web companion to read from the real continuity backend through its existing session and people-data seams while preserving the seed adapter for deterministic tests. This closes the current gap where the web surface cannot reflect real synced truth.

## Steps

1. Add a live people-data adapter behind `web-companion/lib/data/people.ts` with environment-based selection between seed and live sources.
2. Extend the web session boundary so authenticated live reads can obtain the backend user context without breaking seed-mode tests.
3. Keep page contracts stable while routing people list and detail reads through the new live adapter path.
4. Update and run the seeded contract test plus new live continuity integration test so both deterministic and real-runtime behavior are covered.

## Must-Haves

- [ ] Web people list/detail routes can read from the live continuity backend through the existing shared data boundary.
- [ ] Live auth or continuity failures surface structured errors instead of silently falling back to empty seeded-looking states.

## Verification

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run lint`

## Observability Impact

- Signals added/changed: Structured live-read auth/continuity errors and explicit environment-selection behavior in the data layer.
- How a future agent inspects this: Web integration tests and page-level error states sourced from `lib/data/people.ts` and `lib/auth/session.ts`.
- Failure state exposed: Backend/session mismatches are visible as explicit integration-test or route-layer errors instead of false empty-state continuity.

## Inputs

- `web-companion/lib/data/people.ts` — current seeded continuity boundary that must remain compatible.
- `web-companion/src/__tests__/people-live-continuity.integration.tsx` — failing live-proof target from T01.

## Expected Output

- `web-companion/lib/data/live-people.ts` and updated `web-companion/lib/data/people.ts` — runtime-selectable live-read path.
- Updated web tests and session wiring — truthful continuity proof for both seed and live modes.
