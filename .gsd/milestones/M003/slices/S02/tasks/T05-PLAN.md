---
estimated_steps: 4
estimated_files: 8
---

# T05: Render people and circles all-contacts workspace views and close slice verification

**Slice:** S02 — All-contacts workspace search, organization, and timeline
**Milestone:** M003

## Description

Finish S02 by wiring the runnable web companion routes to the shared all-contacts loader, rendering search/filter/pagination plus selected-person timeline state in the real people and circles pages, and closing the slice with the full verifier.

## Steps

1. Update `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.js`, and `web-companion/app/(app)/circles/page.tsx` to accept workspace query params (`q`, `circle`, `event`, `sort`, `page`, `selected`) and pass them into the shared loader.
2. Extend `web-companion/server.mjs` and `web-companion/app/globals.css` to render the all-contacts workspace rows, organization summaries, filter state, pagination controls, and selected-person timeline/context panel with stable test hooks while preserving S01 plan and blocked-create surfaces.
3. Make `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` pass by proving the rendered people/circles workspace now exposes real all-contacts and timeline behavior, not just recent cards.
4. Finish `scripts/verify-m003-s02-workspace.sh` with a local server smoke so the slice closes on the runnable web runtime, not only helper-level contracts.

## Must-Haves

- [ ] The shipped people and circles routes visibly expose all-contacts search/organization/pagination state plus a selected-person timeline/context view using the shared workspace loader.
- [ ] The final verifier proves the runnable Node companion path, not only unit/helper contracts, while keeping S01 plan-status and blocked-create behavior coherent.

## Verification

- `bash scripts/verify-m003-s02-workspace.sh`

## Observability Impact

- Signals added/changed: Rendered workspace pages gain stable query/timeline test hooks and route-visible filter/pagination state.
- How a future agent inspects this: Use the page render contract tests, the local server smoke in the slice verifier, and the stable workspace `data-testid` hooks.
- Failure state exposed: Route-level wiring bugs, missing selected-person state, or regressions back to recent-only rendering become visible in server-render tests and verifier output.

## Inputs

- `T04` authoritative workspace loader — provides the all-contacts query and selected-person data the pages must render.
- Existing `web-companion/server.mjs` and page wrappers — the runnable Node seams this task must wire instead of creating alternate route implementations.

## Expected Output

- `web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.js`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/server.mjs`, `web-companion/app/globals.css`, `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`, and `scripts/verify-m003-s02-workspace.sh` — finished all-contacts web workspace routes and the truthful slice closeout command.
