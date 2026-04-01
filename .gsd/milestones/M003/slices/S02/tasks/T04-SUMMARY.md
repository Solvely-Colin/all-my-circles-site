---
id: T04
parent: S02
milestone: M003
provides:
  - Authoritative store and web loader workspace projections with all-contacts rows, query/pagination diagnostics, and selected-person timeline continuity
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift
  - web-companion/lib/data/people.ts
  - web-companion/lib/data/people.js
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/src/support/renderPeopleSyncCompanion.js
key_decisions:
  - Selected workspace person state resolves against the full filtered dataset, not only the current page rows
patterns_established:
  - The shared web loader remains the single request-scoped authority for plan state, sync state, workspace rows, query diagnostics, and selected-person projection
  - Store-level workspace pagination and selection diagnostics are explicit contract outputs rather than inferred from recent-only lists
observability_surfaces:
  - RelationshipMemoryStore.fetchWorkspace(query:)
  - getCompanionWorkspaceData() workspaceRows/querySummary/pagination/emptyState/selectedPerson* output
  - bash scripts/verify-m003-s02-workspace.sh
  - localhost people/circles browser smoke on port 3000
duration: 2h
verification_result: passed
completed_at: 2026-03-15 14:08:38 EDT
blocker_discovered: false
---

# T04: Extend the shared web loader with all-contacts query, pagination, and selected-person timeline projection

**Shipped a canonical store/query workspace projection and extended the shared web loader/render seam to return all-contacts rows, query diagnostics, pagination, and selected-person timeline continuity from one authoritative request-scoped snapshot.**

## What Happened

I added a canonical workspace query/result model in `RelationshipMemoryStore.swift` and exposed `fetchWorkspace(query:)` so the persistence layer now returns explicit row ids, applied filters, sort/page metadata, empty-state diagnostics, and selected-person timeline/continuity data instead of forcing callers to infer state from recent-only lists.

I also retired the old empty-state bias toward `recentPeople` by switching recall diagnostics to an adjust-filters fallback, while keeping the older recall contract intact for existing Swift consumers.

On the web side, I extended `getCompanionWorkspaceData()` in both `people.ts` and `people.js` to accept workspace query inputs (`query`, `circle`, `event`, `sort`, `page`, `pageSize`, `selected`) and return the new authoritative workspace projection alongside the existing S01 `planPanel`, `blockedCreate`, and `featureGates`. Live runtime requests reuse the normalized hosted `workspace` payload from T03; seeded/runtime fixtures derive the same shape locally from `peopleById` so both paths share one loader contract.

Finally, I updated the render helper mirrors to forward `workspaceRows`, `querySummary`, `pagination`, `emptyState`, `selectedPersonId`, `selectedPersonTimeline`, and `selectedPersonContinuity`, and I rewrote the Swift proof to target the new store-level workspace projection directly with a paid entitlement fixture plus an explicit keep-separate finalize decision so the tests measure workspace behavior rather than unrelated entitlement or duplicate-review gates.

## Verification

Passed targeted task verification:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests`
- `bash -lc "cd web-companion && node scripts/run-tests.mjs people-workspace-query.contract.tsx"`

Passed broader slice verification as well:
- `bash scripts/verify-m003-s02-workspace.sh`
  - `RelationshipMemoryWorkspaceProjectionTests` passed
  - `WorkspaceSyncContractTests` passed
  - `people-live-workspace.test.js` passed
  - `people-workspace-query.contract.tsx` passed
  - `people-workspace-timeline.contract.tsx` passed

Runtime/browser smoke:
- Reused the local companion on `http://127.0.0.1:3000`
- Browser assertions passed for `/people?q=climate` and `/circles`
- Confirmed no console errors and no failed network requests on the runnable local pages

Syntax check:
- `node --check web-companion/lib/data/people.js`
- `node --check web-companion/src/support/renderPeopleSyncCompanion.js`

## Diagnostics

Future agents can inspect this work by:
- calling `RelationshipMemoryStore.fetchWorkspace(query:)` for store-level query/page/selection truth
- inspecting `getCompanionWorkspaceData()` output for `workspaceRows`, `querySummary`, `pagination`, `emptyState`, `selectedPersonId`, `selectedPersonTimeline`, and `selectedPersonContinuity`
- running `bash scripts/verify-m003-s02-workspace.sh`
- opening the local companion routes on `http://127.0.0.1:3000/people` and `/circles`

## Deviations

None.

## Known Issues

None.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added the canonical workspace query/result contract, explicit pagination/empty-state diagnostics, and selected-person timeline/continuity projection helpers.
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` — rewrote the persistence proof around `fetchWorkspace(query:)`, using a paid fixture and explicit keep-separate decisions to isolate workspace semantics.
- `web-companion/lib/data/people.ts` — extended the authoritative loader types and runtime projection to return workspace rows/query/pagination/selection state while preserving S01 plan/sync surfaces.
- `web-companion/lib/data/people.js` — mirrored the runnable JS loader changes so shipped runtime behavior matches the TS-authored contract.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — forwarded the richer workspace projection through the render helper and widened person lookup to include workspace rows.
- `web-companion/src/support/renderPeopleSyncCompanion.js` — mirrored the runnable JS render-helper changes.
- `.gsd/DECISIONS.md` — recorded the full-filtered-dataset selection decision for downstream slices.
- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — marked T04 complete.
