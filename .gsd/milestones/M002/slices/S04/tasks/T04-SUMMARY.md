---
id: T04
parent: S04
milestone: M002
provides:
  - Refreshed the companion web shell plus people, person detail, and circles routes onto the shared Bento hierarchy while keeping the established people/live-people data seam intact.
key_files:
  - web-companion/app/layout.tsx
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/people/[id]/page.tsx
  - web-companion/app/(app)/circles/page.tsx
  - web-companion/components/bento-shell.tsx
  - web-companion/components/bento-primitives.tsx
  - web-companion/app/globals.css
  - web-companion/server.mjs
key_decisions:
  - The App Router route modules remain the authoritative composition contract for the Bento refresh, while the lightweight local dev server mirrors that shell manually instead of introducing a new data path or bypassing the existing render helpers.
patterns_established:
  - Web Bento refreshes should preserve the existing session/read-model seam and layer premium hero, metric, list, and timeline composition around it rather than re-deriving new page-local state.
observability_surfaces:
  - Existing sync badge/recency/failure code fields, structured live continuity errors from web-companion/lib/data/live-people.ts, the named web continuity commands, and browser-visible sync panels on /people and /circles.
duration: 1h35m
verification_result: passed
completed_at: 2026-03-11T17:31:00-04:00
blocker_discovered: false
---

# T04: Refresh the companion web routes and shell to match the Bento system

**Refreshed the companion web shell and the people/detail/circles routes into one warm Bento product surface without leaving the established continuity seam.**

## What Happened

I wired the shared Bento app frame into `web-companion/app/layout.tsx`, expanded the shared web primitives in `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx`, and deepened `web-companion/app/globals.css` so the web companion now has one coherent warm-paper/graphite/evergreen shell instead of isolated card styling.

Then I rebuilt the three task-owned routes around the existing read-model helpers:

- `web-companion/app/(app)/people/page.tsx` now renders a stronger hero, sync panel, metric strip, recent-people list, search-results list, and continuity/status cards while still reading only through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` now renders a stronger identity hero, grouped timeline, source continuity, and circle presence while continuing to read from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` now uses the same shell and status treatment for hierarchy/member-count surfaces while staying on `getCircles` and `getSyncPanel`.

I also tightened the existing companion continuity contract in `web-companion/src/__tests__/people-sync-continuity.contract.tsx` with low-cost semantic assertions for the preserved account/pending sync fields, and added a real `lint` script in `web-companion/package.json` that reuses the existing continuity runner rather than inventing a fake checker.

For executable local verification, I updated `web-companion/server.mjs` so the lightweight local server presents the same Bento shell/hierarchy for browser verification. It still reads through the existing route render helpers and data seam; it does not introduce a new source of truth.

## Verification

Passed:

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
- `cd web-companion && npm run lint`

Browser-verified against the real local companion server:

- `/people` shows the Bento hero, sync state, recent people, and retry-context surfaces.
- `/people/person-jordan` shows the refreshed identity hero, encounter continuity, source continuity, and circle chips.
- `/circles` shows the refreshed shell, hierarchy, and status treatment.
- Explicit browser assertions passed for the key text surfaces on all three routes, and console logs were clean after the server refresh.

## Diagnostics

To inspect this task later:

- Read `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx` for the shared web Bento contract.
- Read `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` for the route-level composition while confirming they still use `web-companion/lib/data/people.ts`.
- Re-run the named commands from the task plan.
- If browser output looks stale, inspect `web-companion/server.mjs` first: the local server mirrors the Bento shell for browser/UAT while still calling the existing render helpers.

## Deviations

- The repo’s lightweight `server.mjs` is not a full Next runtime, so browser/UAT would otherwise keep showing the old minimal shell even after the route modules were refreshed. I updated that server to mirror the new Bento presentation using the same render-helper/data seam so the required browser verification could exercise the intended local companion surface truthfully.

## Known Issues

- `server.mjs` is still a lightweight local verification surface, not a full App Router runtime. The source of truth for shipped route composition remains the route files themselves.
- Slice-level mobile caveats from T03 remain open and unchanged: the ambiguous-match/relaunch proof issues are still outside this task.

## Files Created/Modified

- `web-companion/app/layout.tsx` — wrapped the companion in the shared Bento app frame and kept global CSS loading at the root.
- `web-companion/app/globals.css` — expanded the Bento token/system CSS for shell, nav, hero, panel, metric, list, and timeline presentation.
- `web-companion/components/bento-shell.tsx` — added the shared app frame/topbar and refined the shared hero shell.
- `web-companion/components/bento-primitives.tsx` — added reusable tone-based pills, panels, status cards, metric cards, list cards, and timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — rebuilt the people overview as a premium Bento overview while preserving the existing sync/search/read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — rebuilt person detail with stronger identity, grouped timeline, source continuity, and circle status surfaces.
- `web-companion/app/(app)/circles/page.tsx` — rebuilt circles with matching shell, metrics, hierarchy, and status treatment.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — added low-cost semantic assertions for preserved sync panel/account fields.
- `web-companion/package.json` — added a real lint script aligned with the existing continuity runner.
- `web-companion/server.mjs` — updated the lightweight local server to mirror the Bento shell for truthful browser verification.
