---
estimated_steps: 3
estimated_files: 6
---

# T02: Resolve conflicted workspace seams so the new proof runs against one baseline

**Slice:** S02 — All-contacts workspace search, organization, and timeline
**Milestone:** M003

## Description

Remove the existing merge-conflict fragility from the workspace area so S02 failures reflect missing all-contacts behavior rather than parser/compiler breakage across the iOS and web seams this slice must extend.

## Steps

1. Reconcile merge markers in `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, and `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` while preserving the shipped S01 entitlement and people/detail behavior.
2. Reconcile `web-companion/src/support/renderPeopleSyncCompanion.ts` and `web-companion/src/support/renderPeopleSyncCompanion.js` so the TS-authored and runnable JS mirrors describe the same current workspace shell before S02 deepens them.
3. Re-run the new verifier to confirm the codebase is conflict-free and any remaining failures are true S02 contract gaps rather than syntax, import, or merge-artifact errors.

## Must-Haves

- [ ] All merge markers are removed from the touched iOS and web workspace seams without dropping S01 plan/status or detail rendering behavior.
- [ ] The JS and TS render-helper mirrors stay aligned so Node runtime behavior and authored test surfaces do not drift immediately after conflict cleanup.

## Verification

- `bash -lc "! rg -n '<<<<<<<|>>>>>>>|=======' AllMyCircles web-companion"`
- `bash scripts/verify-m003-s02-workspace.sh`

## Observability Impact

- Signals added/changed: None new; this task restores trustworthy parsing and keeps existing inspection hooks stable.
- How a future agent inspects this: Run the merge-marker grep and the slice verifier to confirm failures now localize to real S02 behavior.
- Failure state exposed: Parser/compiler failures caused by merge artifacts are eliminated, making later contract failures attributable to the correct seam.

## Inputs

- `T01` failing tests and verifier — define the post-cleanup baseline the code must reach before deeper runtime changes begin.
- The conflict scan captured during S02 research — identifies the exact workspace-area files where merge artifacts currently distort implementation and debugging.

## Expected Output

- `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`, `web-companion/src/support/renderPeopleSyncCompanion.ts`, and `web-companion/src/support/renderPeopleSyncCompanion.js` — conflict-free baseline runtime seams for the rest of S02.
