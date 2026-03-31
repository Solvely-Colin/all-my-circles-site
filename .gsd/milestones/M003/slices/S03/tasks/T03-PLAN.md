---
estimated_steps: 4
estimated_files: 8
---

# T03: Wire premium-gated multi-select circle membership actions into people and circles workspace routes

**Slice:** S03 — Bulk edit, CSV export, and premium workspace actions
**Milestone:** M003

## Description

Turn stable workspace row identity into a real premium bulk-edit workflow by adding explicit multi-select state, bulk circle membership controls, result notices, and runnable server action handling on the shipped people/circles workspace surfaces.

## Steps

1. Update `web-companion/app/(app)/people/page.tsx` / `.js` and `web-companion/app/(app)/circles/page.tsx` / `.js` to parse and render a separate explicit selection state while preserving `selectedPersonId` as the single-row detail/timeline focus.
2. Add bulk circle add/remove controls, premium-gated affordances, selection counts, and structured result or blocking panels with stable `data-testid` hooks on both workspace surfaces.
3. Update `web-companion/server.mjs` to accept the bulk action request, invoke the shared workspace action adapter, persist the query/selection context through the response, and return coherent upgrade or attention messaging instead of silent no-op behavior.
4. Update companion support/render helpers and shared styles so contract tests can inspect the new multi-select and bulk-result surfaces without depending on fragile visual structure.

## Must-Haves

- [ ] The first bulk workflow operates only on explicit stable row IDs and circle membership add/remove semantics — no generic field editing and no fake cross-page “select all filtered”.
- [ ] Free or stale users see stable blocking reasons and CTA copy on the same rendered action surface instead of disabled controls with no explanation.

## Verification

- The people/circles workspace action contract tests pass and the rendered workspace exposes selection and result hooks on the shared shell.
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-actions.contract.tsx"`

## Observability Impact

- Signals added/changed: Selection ids/counts, action operation (`add` or `remove`), selected circle id, updated/skipped counts, and blocking reason codes become visible in the rendered workspace output.
- How a future agent inspects this: Use the people/circles contract test, `renderPeopleSyncCompanion`, or the served `data-testid` hooks to see the exact action state rendered for a route.
- Failure state exposed: Invalid selection, locked premium action, or action execution failure surfaces as structured result panels rather than disappearing into unchanged HTML.

## Inputs

- `.gsd/milestones/M003/slices/S03/tasks/T02-PLAN.md` — provides the shared action/export payload this UI/server wiring must consume.
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, and `web-companion/server.mjs` — are the current S02 all-contacts workspace surfaces to extend.

## Expected Output

- Updated people/circles workspace page files, `server.mjs`, companion render helpers, and styles that expose a real premium bulk circle membership workflow on the shipped Node companion.
