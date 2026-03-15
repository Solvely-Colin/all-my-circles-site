---
estimated_steps: 4
estimated_files: 6
---

# T01: Add failing proof and a named verifier for all-contacts workspace query, live auth, and timeline state

**Slice:** S02 — All-contacts workspace search, organization, and timeline
**Milestone:** M003

## Description

Define S02’s stopping condition before implementation by adding failing-first persistence, sync-contract, and web-render tests that prove the workspace must operate on all synchronized contacts, authenticate through the continuity seam, and expose selected-person timeline context instead of a recent-only shell.

## Steps

1. Create `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` to codify all-contacts workspace query behavior across search text, circle/event filters, sort order, pagination metadata, stable row identity, and selected-person timeline projection.
2. Create `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` to assert the hosted workspace sync contract carries organization, notes, interest tags, memberships, encounter/event context, and source-capture references with structured failure diagnostics.
3. Create web tests `web-companion/src/__tests__/people-live-workspace.test.js`, `web-companion/src/__tests__/people-workspace-query.contract.tsx`, and `web-companion/src/__tests__/people-workspace-timeline.contract.tsx` that lock continuity-token auth, rejection of incomplete all-contacts payloads, request-scoped loader state, and rendered workspace/timeline surfaces.
4. Add `scripts/verify-m003-s02-workspace.sh` that runs the direct Swift/web test phases, rejects zero-test false greens, and serves as the slice closeout command.

## Must-Haves

- [ ] The failing tests explicitly encode all-contacts query semantics and continuity-token live-auth behavior so S02 cannot pass with `recentPeople` filtering or `Bearer userId` fallback.
- [ ] At least one Swift test and one web test assert a diagnosable failure-path signal, not just happy-path list rendering.

## Verification

- The new tests and verifier script exist, execute in the current runners, and fail because S02 runtime behavior is still missing rather than because of missing files or harness errors.
- `bash scripts/verify-m003-s02-workspace.sh`

## Observability Impact

- Signals added/changed: Expected workspace query metadata, selected-row identity, and live auth/payload error codes become explicit testable signals before runtime changes start.
- How a future agent inspects this: Read the named Swift/web test files and run the slice verifier to see the intended S02 contract in one place.
- Failure state exposed: Recent-only fallback, incomplete workspace payloads, or hidden selected-row/timeline logic fail deterministically in named tests instead of degrading into ambiguous UI regressions.

## Inputs

- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — defines the slice goal, must-haves, proof level, and exact verification boundary this task must encode.
- Existing S01 patterns in `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift`, `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift`, and `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` — provide the established failing-first and contract-test shape to extend.

## Expected Output

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift`, `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`, `web-companion/src/__tests__/people-live-workspace.test.js`, `web-companion/src/__tests__/people-workspace-query.contract.tsx`, `web-companion/src/__tests__/people-workspace-timeline.contract.tsx`, and `scripts/verify-m003-s02-workspace.sh` — failing-first executable proof for the complete S02 boundary.
