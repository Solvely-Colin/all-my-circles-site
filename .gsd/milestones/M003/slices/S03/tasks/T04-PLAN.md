---
estimated_steps: 4
estimated_files: 7
---

# T04: Ship the curated CSV download route and close slice verification on the runnable companion

**Slice:** S03 — Bulk edit, CSV export, and premium workspace actions
**Milestone:** M003

## Description

Finish the desktop workflow by adding a downloadable curated CSV route, surfacing export affordances on the workspace pages, and closing the slice with one verifier that exercises both bulk edit and artifact download against the runnable Node companion.

## Steps

1. Update `web-companion/server.mjs` with the CSV download route, explicit selection/query handling, content-disposition/content-type headers, and artifact-friendly response behavior tied to the shared export adapter.
2. Update `web-companion/app/(app)/people/page.tsx` / `.js` and `web-companion/app/(app)/circles/page.tsx` / `.js` to render export CTAs and status messaging that stay coherent with the shared premium action contract.
3. Finish `web-companion/src/__tests__/people-workspace-export.contract.tsx` so it asserts curated headers, expected row content, filename semantics, and exclusion of internal sync/source fields on the rendered/downloadable export path.
4. Finish `scripts/verify-m003-s03-workspace-actions.sh` with local server smoke that applies a bulk action, downloads a CSV artifact, inspects its headers/body, and fails loudly if the runnable server path drifts from the contract tests.

## Must-Haves

- [ ] The runnable companion returns a real CSV artifact with stable headers and curated relationship fields from the shared export mapper.
- [ ] Slice closeout uses one named verifier that proves both premium action UX and server-level artifact download, not isolated helpers only.

## Verification

- The full slice verifier passes, including a runnable server bulk-action phase and a checked CSV artifact.
- `bash scripts/verify-m003-s03-workspace-actions.sh`

## Observability Impact

- Signals added/changed: Export filename, row count, column count, and artifact validation results become explicit verifier-visible signals.
- How a future agent inspects this: Rerun the named verifier and inspect the saved CSV artifact plus server output to localize whether the break is in mapping, headers, or route wiring.
- Failure state exposed: Header drift, empty or over-broad exports, and server route regressions become concrete artifact or smoke-test failures rather than vague user reports.

## Inputs

- `.gsd/milestones/M003/slices/S03/tasks/T03-PLAN.md` — provides the bulk action UI/server route context that export must compose with on the same workspace shell.
- `web-companion/server.mjs` and `web-companion/src/__tests__/people-workspace-export.contract.tsx` — are the current runtime and proof seams to finish for slice closeout.

## Expected Output

- Updated workspace page files, `server.mjs`, `people-workspace-export.contract.tsx`, and `scripts/verify-m003-s03-workspace-actions.sh` that together prove a real curated CSV export path on the shipped companion.
