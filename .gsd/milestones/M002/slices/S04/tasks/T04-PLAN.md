---
estimated_steps: 5
estimated_files: 8
---

# T04: Refresh the companion web routes and shell to match the Bento system

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

Bring the web companion up to the same product quality level as the refreshed mobile flows. This task adds the warm Bento shell at the root layout and reworks the people overview, person detail, and circles pages into premium list/detail/status compositions while staying on the existing live/seed continuity seam.

## Steps

1. Wire the new Bento shell into the App Router root layout and ensure global CSS is loaded exactly once from `app/layout.tsx`.
2. Refresh the people overview route with a premium sync panel, recent people list, and search/results sections using the new Bento primitives.
3. Refresh the person detail route with a stronger identity hero, circle chips, merged-history/source continuity cards, and clearer timeline grouping from the existing read-model contract.
4. Refresh the circles route with the same shell, hierarchy, and status treatment so it reads as the same product surface.
5. Run the existing web continuity tests, live-continuity command, and lint to confirm the companion still reads from the established data seam and remains executable.

## Must-Haves

- [ ] The web companion uses the shared Bento token hierarchy and warm shell rather than page-local styling hacks.
- [ ] All refreshed web routes stay on `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` through the existing session/read-model seams; no page bypasses those contracts.

## Verification

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
- `cd web-companion && npm run lint`

## Observability Impact

- Signals added/changed: None new; web pages continue surfacing existing sync recency and live continuity errors from the established data seam.
- How a future agent inspects this: Review the root layout/global CSS plus the refreshed route components, then rerun the named continuity tests and live-continuity command.
- Failure state exposed: Structured live-continuity web error codes and visible sync panel state remain the primary diagnostics for companion failures.

## Inputs

- `web-companion/app/layout.tsx` — required App Router root for global CSS and shared shell composition.
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — existing data seam that must remain authoritative.
- `web-companion/app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx` — current skeletal pages to recompose.
- T02 Bento web primitives and globals — shared visual system foundation.

## Expected Output

- `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx` — root Bento shell and reusable presentation layer.
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` — refreshed real companion routes that still sit on the established continuity seam.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.integration.tsx` — passing after the route refresh, with any necessary low-cost semantic assertions updated.
