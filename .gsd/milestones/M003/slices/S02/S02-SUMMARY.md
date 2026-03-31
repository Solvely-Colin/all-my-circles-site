---
id: S02
parent: M003
milestone: M003
provides:
  - Truthful all-contacts workspace query/read-model spanning sync payloads, backend projections, shared web loader, and runnable people/circles timeline views
requires:
  - slice: S01
    provides: Authoritative entitlement snapshot, blocked-create diagnostics, and request-scoped plan-status surfaces reused by the workspace loader
affects:
  - S03
  - S04
  - S05
key_files:
  - backend/schema/sync-schema.sql
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/Sync/Services/SyncModels.swift
  - AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift
  - web-companion/lib/data/live-people.ts
  - web-companion/lib/data/people.ts
  - web-companion/server.mjs
  - scripts/verify-m003-s02-workspace.sh
key_decisions:
  - Keep `getCompanionWorkspaceData()` as the sole request-scoped authority for plan state, workspace query results, pagination, and selected-person timeline/context.
  - Carry workspace-grade memberships, encounter context, and source-capture references on the synced contact contract and require continuity-token auth for live web reads.
  - Resolve selected workspace person state against the full filtered dataset, not just the current page rows.
  - Close web proof on the exported `server.mjs` HTML surface plus a local server smoke over stable hooks.
patterns_established:
  - The all-contacts workspace contract is store-owned first, then projected through one shared web loader and reused by people/circles pages.
  - Live workspace reads reject incomplete payloads with structured diagnostics instead of falling back to `recentPeople`.
  - Route params `q`, `circle`, `event`, `sort`, `page`, and `selected` flow into one shared workspace projection across people and circles.
observability_surfaces:
  - `RelationshipMemoryStore.fetchWorkspace(query:)`
  - `backend/schema/sync-schema.sql` views `workspace_contact_projection` and `workspace_contact_timeline_projection`
  - `getCompanionWorkspaceData()` output: `workspaceRows`, `querySummary`, `pagination`, `emptyState`, `selectedPersonTimeline`, `selectedPersonContinuity`
  - people/circles runtime `data-testid` hooks plus `bash scripts/verify-m003-s02-workspace.sh`
drill_down_paths:
  - .gsd/milestones/M003/slices/S02/tasks/T01-SUMMARY.md
  - .gsd/milestones/M003/slices/S02/tasks/T02-SUMMARY.md
  - .gsd/milestones/M003/slices/S02/tasks/T03-SUMMARY.md
  - .gsd/milestones/M003/slices/S02/tasks/T04-SUMMARY.md
  - .gsd/milestones/M003/slices/S02/tasks/T05-SUMMARY.md
duration: 9h 20m
verification_result: passed
completed_at: 2026-03-15T18:15:51-04:00
---

# S02: All-contacts workspace search, organization, and timeline

**Shipped a truthful all-contacts workspace across sync, backend, shared loader, and runnable people/circles pages so the web companion can search, filter, paginate, organize, and inspect selected-person timeline context without falling back to `recentPeople` or `Bearer userId` auth.**

## What Happened

S02 started by locking the slice boundary in executable proof instead of UI-only intent. The slice added failing-first persistence, sync-contract, and web contract tests plus a named verifier so the work could not close while the app still filtered `recentPeople`, authenticated live reads with `Bearer userId`, or hid selected-person timeline state behind route-local helpers.

From there, the slice first stabilized the baseline. Existing merge artifacts across the iOS/web workspace seams, project wiring, and targeted test path were removed so the new proof could execute against one coherent S01-aligned shell. That cleanup also included wiring the new XCTest files into the project and making the slice verifier reject zero-test false greens reliably.

Once the baseline was trustworthy, the runtime truth moved deeper before the UI moved wider. The sync contract and hosted client were widened so synced contacts carry workspace-grade organization fields, notes/interests, circle membership, encounter/event context, and source-capture references. The backend schema gained additive workspace projection views, and the live web adapter switched to the continuity session seam while rejecting incomplete workspace payloads with structured diagnostics instead of silently falling back.

With live truth in place, the slice deepened the authoritative store and loader seams. `RelationshipMemoryStore.fetchWorkspace(query:)` now owns search, circle/event filters, sorting, pagination, empty-state diagnostics, stable row identity, and selected-person timeline/continuity projection across the filtered dataset. The web companion’s `getCompanionWorkspaceData()` projects that same workspace truth alongside S01 `planPanel`, `blockedCreate`, and `featureGates` from one request-scoped snapshot.

Finally, the people and circles routes were rebuilt around that shared workspace projection. URL query state now flows through both routes, the runnable Node companion renders workspace rows plus organization summaries and selected-person timeline/context panels with stable hooks, and the closeout proof exercises the exported `server.mjs` HTML surface plus a real local server smoke. During final closeout, the verifier smoke was also hardened to choose an available port so an already-running local server cannot mask a failed launch as a false green.

## Verification

Slice-level verification passed:

- `bash scripts/verify-m003-s02-workspace.sh`
  - `AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests`
  - `AllMyCirclesTests/WorkspaceSyncContractTests`
  - `web-companion/src/__tests__/people-live-workspace.test.js`
  - `web-companion/src/__tests__/people-workspace-query.contract.tsx`
  - `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`
  - local server smoke over the runnable Node companion

Observability/diagnostic surfaces were also confirmed live:

- served `people` and `circles` pages exposed `workspaceQuerySummary`, `workspaceRows`, `workspacePagination`, `selectedPersonPanel`, selected timeline/source hooks, `workspaceCircleSummary-*`, `planPanel`, and `blockedCreatePanel`
- browser assertions passed on the runnable server for both `/people?...selected=person-jordan` and `/circles?...selected=person-jordan`
- browser diagnostics reported no console errors and no failed network requests on those served routes

## Requirements Advanced

- R022 — The web companion now runs on a truthful all-contacts workspace with synchronized search/filter/sort/pagination, organization summaries, and selected-person timeline/context visibility from one shared loader; S03 still closes premium bulk edit and curated export.

## Requirements Validated

- None — R022 remains active until S03 proves the bulk-edit and export portions of the desktop workspace contract.

## New Requirements Surfaced

- None.

## Requirements Invalidated or Re-scoped

- None.

## Deviations

- T02 required additional baseline repair outside the original runtime-file list so the proof could execute truthfully: Xcode project test wiring, a duplicated store helper cleanup, UI-test merge cleanup, and explicit simulator bootstrap in the verifier.
- Slice closeout also hardened `scripts/verify-m003-s02-workspace.sh` to pick an available smoke-test port after a real port collision showed that the old fixed-port smoke could false-green against an already-running local server.

## Known Limitations

- Premium bulk edit and curated CSV export still land in S03 on top of the new stable workspace row-selection contract.
- Relationship-linked reminders and inbox workflows still land in S04, although this slice now provides the person/timeline context they will reuse.

## Follow-ups

- Reuse `workspaceRows` stable identities, `querySummary`, and shared feature-gate messaging for premium bulk edit and curated CSV export in S03.
- Reuse selected-person timeline/continuity projection and route-level workspace filtering for reminder inbox contact context in S04.

## Files Created/Modified

- `backend/schema/sync-schema.sql` — added additive workspace projection views for synchronized contact rows and timeline inspection.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — introduced the canonical store-owned workspace query/result contract and selected-person timeline/continuity projection.
- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — widened the synced contact contract with workspace-grade membership, encounter, and source context.
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` — sent the richer hosted workspace payload and preserved structured backend failure diagnostics.
- `web-companion/lib/data/live-people.ts` — required continuity auth and normalized/validated the live workspace payload instead of searching `recentPeople`.
- `web-companion/lib/data/people.ts` — extended the shared request-scoped loader with workspace rows, query metadata, pagination, empty-state diagnostics, and selected-person projection.
- `web-companion/server.mjs` — exported runnable document renderers and served the people/circles workspace HTML surface with stable hooks.
- `web-companion/app/(app)/people/page.tsx` — rendered the route-driven all-contacts people workspace surface on the shared loader.
- `web-companion/app/(app)/circles/page.tsx` — rendered the route-driven all-contacts circles workspace surface on the shared loader.
- `scripts/verify-m003-s02-workspace.sh` — runs the slice’s named Swift/web phases, rejects zero-test false greens, and now chooses an available local smoke-test port.

## Forward Intelligence

### What the next slice should know
- `workspaceRows`, `selectedPersonId`, `selectedPersonTimeline`, and `selectedPersonContinuity` now come from one shared loader contract for both people and circles; S03 should extend that contract for actions rather than inventing a second selection model.

### What's fragile
- `web-companion` still mirrors authored TS and runnable JS files across loader/render/page seams — any S03 changes need to keep both copies aligned or the shipped Node surface will drift from the authored contract.
- `scripts/verify-m003-s02-workspace.sh` depends on a healthy simulator boot plus Node startup — if it goes red, inspect the named phase output first instead of assuming the failure is in the last web smoke step.

### Authoritative diagnostics
- `bash scripts/verify-m003-s02-workspace.sh` — it exercises the exact Swift and web contract phases plus the runnable server smoke used to close the slice.
- `RelationshipMemoryStore.fetchWorkspace(query:)` and `getCompanionWorkspaceData()` — these are now the authoritative query/selection/timeline seams for downstream workspace work.
- `backend/schema/sync-schema.sql` views `workspace_contact_projection` and `workspace_contact_timeline_projection` — these are the clearest inspection surfaces when live synchronized workspace data looks thin or wrong.

### What assumptions changed
- The initial assumption was that a fixed-port local server smoke was sufficient for slice closeout; in practice, the verifier needed dynamic smoke-port selection so an unrelated running server could not hide a failed launch.
- The initial temptation was to treat selected-person state as page-local UI state; the shipped contract instead resolves selection against the full filtered dataset so downstream bulk/export/follow-up flows can reuse one stable identity model.
