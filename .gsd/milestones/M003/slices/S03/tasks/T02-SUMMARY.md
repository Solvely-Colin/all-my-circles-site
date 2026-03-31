---
id: T02
parent: S03
milestone: M003
provides:
  - One shared workspace action/export contract with premium action descriptors, explicit selection metadata, live action adapters, and curated CSV metadata on the authoritative workspace loader.
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift
  - web-companion/lib/data/workspace-actions.ts
  - web-companion/lib/data/workspace-actions.js
  - web-companion/lib/data/people.ts
  - web-companion/lib/data/people.js
  - web-companion/lib/data/live-people.ts
  - web-companion/lib/data/live-people.js
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/src/support/renderPeopleSyncCompanion.js
key_decisions:
  - Derive bulk/edit and export descriptors from S01 entitlement feature gates while surfacing entitlement attention as a separate shared blocker descriptor instead of route-local tier checks.
  - Generate curated CSV metadata and rows from explicit selected workspace rows plus detail data, excluding sync/source internals by construction rather than by post-filtering raw snapshots.
patterns_established:
  - S03 shared workspace payload now carries `workspaceSelection`, `workspaceActions`, `workspaceActionResult`, and `workspaceExport` from one loader seam, with `workspace-actions` owning seeded/live/export helpers.
observability_surfaces:
  - getCompanionWorkspaceData() output (`workspaceSelection`, `workspaceActions`, `workspaceActionResult`, `workspaceExport`)
  - web-companion/lib/data/workspace-actions.ts
  - RelationshipMemoryStore.applyBulkCircleMembership / curatedWorkspaceCSVExport
  - bash scripts/verify-m003-s03-workspace-actions.sh
  - .gsd/artifacts/m003-s03-workspace-actions/
duration: 2h 20m
verification_result: passed
completed_at: 2026-03-17 09:20:00 EDT
blocker_discovered: false
---

# T02: Extend the shared workspace loader with action descriptors and a curated export projection

**Shipped the shared S03 workspace action/export seam across the Swift store and web loader, including explicit selection state, premium action descriptors, live action adapters, and curated CSV metadata.**

## What Happened

I replaced the T01 placeholder boundary with real runtime behavior on both sides of the shared workspace seam.

On iOS/store authority, `RelationshipMemoryStore.swift` now exposes two named S03 helpers: `applyBulkCircleMembership(selectedContactIDs:circleID:operation:)` for explicit-ID add/remove semantics with updated/skipped counts, and `curatedWorkspaceCSVExport(selectedContactIDs:query:)` for stable curated CSV output built from the filtered workspace plus contact detail data. The old Swift proof was upgraded from source-presence assertions to behavioral coverage that now proves bulk updates stay explicit-id scoped, invalid ids fail before unrelated mutation, and curated export headers/rows exclude internal source/sync fields.

On the web side, I added `web-companion/lib/data/workspace-actions.ts` / `.js` as the shared S03 contract module. It now owns:
- explicit selection normalization/current-scope filtering
- premium action descriptors with stable reason codes and upgrade labels
- separate entitlement-attention blocking descriptor
- seeded bulk circle-membership mutation helper
- live bulk/export adapters that reuse continuity auth and return structured diagnostics
- curated CSV row mapping, CSV generation, filenameing, and export metadata

I then extended `people.ts` / `.js` so `getCompanionWorkspaceData()` returns `workspaceSelection`, `workspaceActions`, `workspaceActionResult`, and `workspaceExport` from the same request-scoped workspace payload used for S01/S02 truth. Seeded workspace projection now carries explicit selection semantics, and live workspace normalization preserves selection/action/export metadata instead of dropping it on the floor.

Finally, `live-people.ts` / `.js` now preserves the richer workspace row shape plus selection/action/export subcontracts and exports `resolveContinuityAuth()` so live action/export behavior reuses the same continuity-auth seam as live reads. `renderPeopleSyncCompanion.ts` / `.js` now exposes the new workspace action/export payload directly for cheap contract inspection.

I did **not** finish the route/server HTML wiring in this task. The shared contract is green, but the people/circles route `selection` passthrough plus shipped HTML `workspaceSelectionPanel` / `workspaceActionsPanel` / `workspaceActionResult` hooks remain for T03/T04, which is why the full slice verifier is still partially red.

## Verification

Targeted task verification passed:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceActionTests`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-live-workspace-actions.test.js"`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-export.contract.tsx"`

Additional slice-level checks run for truthfulness:
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-actions.contract.tsx"`
  - passed 2/3 tests
  - remaining red test is the route/server HTML hook phase (`route.selection` and shipped selection/action panels), which belongs to the next route-wiring task
- `bash scripts/verify-m003-s03-workspace-actions.sh`
  - Swift phase passed
  - live action/export contract phase passed
  - curated export contract phase passed
  - remained red on the same route/server HTML hook phase and the runnable companion bulk/export smoke, because `/people/actions/bulk-circle-membership` and `/people/export.csv` are not wired yet

Runtime/browser smoke passed:
- started `web-companion/server.mjs` on port `3320`
- loaded `http://127.0.0.1:3320/people?circle=Builders&selected=person-jordan`
- explicit browser assertions passed for URL load, people-workspace headline visibility, `planPanel` visibility, `featureGatesPanel` visibility, no console errors, and no failed requests

Observability signal check passed:
- inspected `getCompanionWorkspaceData()` directly and confirmed the shared payload now includes:
  - `workspaceSelection.mode/selectedIds/selectedCount`
  - `workspaceActions.bulkEdit/exportCsv` plus stable messages/reason codes
  - `workspaceActionResult.updatedCount/skippedCount/circleId/operation`
  - `workspaceExport.filename/headers/rowCount/columnCount/selectedCount/selectionMode`

## Diagnostics

- Read `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` for the authoritative `applyBulkCircleMembership` and `curatedWorkspaceCSVExport` seams.
- Read `web-companion/lib/data/workspace-actions.ts` for the shared web action/export contract, live adapters, and CSV mapper.
- Inspect `getCompanionWorkspaceData()` output to confirm `workspaceSelection`, `workspaceActions`, `workspaceActionResult`, and `workspaceExport` surfaces.
- Run `bash scripts/verify-m003-s03-workspace-actions.sh` for the current slice-level red/green boundary.
- Slice smoke headers/artifacts continue landing in `.gsd/artifacts/m003-s03-workspace-actions/`.

## Deviations

- None.

## Known Issues

- `web-companion/src/__tests__/people-workspace-actions.contract.tsx` still has 1 red test because people/circles route state does not yet pass through `selection` or render the new shipped HTML hooks; that route/server work is still pending in T03.
- `bash scripts/verify-m003-s03-workspace-actions.sh` remains red on the runnable companion smoke because `/people/actions/bulk-circle-membership` and `/people/export.csv` are not implemented yet; that is expected to close in T03/T04.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added explicit bulk circle-membership and curated CSV export helpers plus CSV utility support.
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` — upgraded the S03 Swift proof from placeholder source checks to real bulk/export behavior assertions.
- `web-companion/lib/data/workspace-actions.ts` — new shared TypeScript action/export contract for selection normalization, premium gating, live adapters, seeded mutation, and CSV mapping.
- `web-companion/lib/data/workspace-actions.js` — JavaScript runtime twin of the shared action/export contract.
- `web-companion/lib/data/people.ts` — extended the authoritative workspace loader to return action descriptors, selection metadata, action result state, and export metadata.
- `web-companion/lib/data/people.js` — JavaScript runtime twin of the workspace loader changes.
- `web-companion/lib/data/live-people.ts` — preserved live workspace selection/action/export payloads and exported continuity-auth reuse.
- `web-companion/lib/data/live-people.js` — JavaScript runtime twin of the live normalization/auth changes.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — exposed the new shared workspace action/export fields for cheap contract inspection.
- `web-companion/src/support/renderPeopleSyncCompanion.js` — JavaScript runtime twin of the render-support changes.
- `.gsd/DECISIONS.md` — recorded the action-gating/attention-shape decision for downstream S03 work.
- `.gsd/STATE.md` — advanced the global state pointer to T03.
- `.gsd/milestones/M003/slices/S03/S03-PLAN.md` — marked T02 complete.
