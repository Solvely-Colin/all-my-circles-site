---
id: T05
parent: S02
milestone: M003
provides:
  - Runnable people/circles all-contacts workspace views with route-visible query state, selected-person timeline context, and a local server closeout proof
key_files:
  - web-companion/app/(app)/people/page.js
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/circles/page.js
  - web-companion/app/(app)/circles/page.tsx
  - web-companion/server.mjs
  - web-companion/app/globals.css
  - web-companion/src/__tests__/people-workspace-timeline.contract.tsx
  - scripts/verify-m003-s02-workspace.sh
key_decisions:
  - Export the runnable `server.mjs` render path and close S02 with route-level HTML assertions plus a local server smoke over stable workspace `data-testid` hooks
patterns_established:
  - People and circles route wrappers normalize `q`, `circle`, `event`, `sort`, `page`, and `selected` into the shared request-scoped workspace loader instead of maintaining route-local query logic
  - The runnable Node companion exports page document renderers for contract tests, while the slice verifier smoke-checks the served HTML to catch recent-only regressions in the shipped runtime path
observability_surfaces:
  - Rendered people/circles `data-testid` hooks for workspace query summary, rows, pagination, selected-person panel, timeline entries, continuity sources, plan panel, blocked-create panel, and circle summaries
  - bash scripts/verify-m003-s02-workspace.sh
  - exported server render helpers in web-companion/server.mjs
  - local browser verification on the runnable Node companion
duration: 2h
verification_result: passed
completed_at: 2026-03-15 17:52:48 EDT
blocker_discovered: false
---

# T05: Render people and circles all-contacts workspace views and close slice verification

**Shipped real people/circles all-contacts workspace pages that wire URL query state into the shared loader, render organization/pagination/timeline UI with stable hooks, and close S02 on the runnable Node companion path.**

## What Happened

I updated the people and circles route wrappers in both JS and TSX so they now accept the full S02 workspace query contract (`q`, `circle`, `event`, `sort`, `page`, `selected`) and forward it directly into `getCompanionWorkspaceData()` instead of hardcoding recent-only query behavior.

On the visible page/runtime side, I rebuilt the served people and circles workspace surfaces around the all-contacts projection: query controls, route-visible filter summary, workspace organization metrics, paginated workspace rows, selected-person timeline/context panels, circle summaries, and the preserved S01 `planPanel` / `blockedCreate` / feature-gate surfaces. The runnable Node server now exports its HTML document renderers, serves a clean `204` for `/favicon.ico`, and uses the same stable `data-testid` hooks that the render contract and local smoke inspect.

I also strengthened `people-workspace-timeline.contract.tsx` so it no longer stops at helper-returned data. It now proves the runnable HTML exposes real all-contacts query state, selected-person timeline/context hooks, and preserved plan/blocked-create surfaces for both people and circles.

Finally, I finished the slice verifier with a local companion smoke phase that boots the real server, requests filtered people/circles pages, and checks the served HTML for the workspace query, row, selection, timeline, and entitlement hooks. That closes S02 on the shipped web runtime instead of only on helper-level contracts.

## Verification

Passed slice verification:
- `bash scripts/verify-m003-s02-workspace.sh`
  - `RelationshipMemoryWorkspaceProjectionTests` passed
  - `WorkspaceSyncContractTests` passed
  - `people-live-workspace.test.js` passed
  - `people-workspace-query.contract.tsx` passed
  - `people-workspace-timeline.contract.tsx` passed
  - local server smoke passed

Passed focused web render proof:
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-timeline.contract.tsx"`

Passed runnable browser verification on the served Node companion:
- started `web-companion/server.mjs` on `http://127.0.0.1:3005`
- browser assertions passed for `/people?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan`
- browser assertions passed for `/circles?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan`
- browser diagnostics after the final runtime fix reported no console errors and no failed network requests

## Diagnostics

Future agents can inspect this work by:
- running `bash scripts/verify-m003-s02-workspace.sh`
- importing `renderPeopleDocument()` / `renderCirclesDocument()` from `web-companion/server.mjs` to inspect the runnable HTML surface directly
- opening the local companion routes and checking these stable hooks:
  - `workspaceQuerySummary`
  - `workspaceRows` / `workspaceRow-*`
  - `workspacePagination`
  - `selectedPersonPanel`
  - `selectedPersonTimelineEntry-*`
  - `selectedPersonSourceCapture-*`
  - `workspaceCircleSummary-*`
  - `planPanel`
  - `blockedCreatePanel`
- using the browser on the served companion routes to confirm the selected-person timeline/context panel stays attached to the filtered all-contacts workspace

## Deviations

None.

## Known Issues

None.

## Files Created/Modified

- `web-companion/app/(app)/people/page.js` — normalized full workspace route params and forwarded them into the shared all-contacts loader for the runnable JS path.
- `web-companion/app/(app)/people/page.tsx` — updated the people page to render route-driven all-contacts query controls, workspace rows, pagination, organization summaries, and selected-person timeline/context UI.
- `web-companion/app/(app)/circles/page.js` — normalized the same workspace route params for the circles JS runtime path.
- `web-companion/app/(app)/circles/page.tsx` — updated the circles page to render route-driven all-contacts organization/workspace/timeline surfaces on the shared loader.
- `web-companion/server.mjs` — exported runnable document renderers, rewired people/circles HTML around the workspace projection, added stable test hooks, and fixed `/favicon.ico` to avoid runtime diagnostics noise.
- `web-companion/app/globals.css` — added styling for the new workspace controls, summaries, row selection states, pagination, and selected-person timeline/context panels.
- `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` — expanded the render contract to assert runnable HTML hooks and route-level workspace/timeline behavior for people and circles.
- `scripts/verify-m003-s02-workspace.sh` — added the local server smoke phase so S02 closes on the served Node companion path.
- `.gsd/DECISIONS.md` — recorded the runnable-web closeout proof boundary for S02.
- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — marked T05 complete.
- `.gsd/STATE.md` — marked S02 complete and set the next action to pick up the next M003 unit.
