---
estimated_steps: 4
estimated_files: 5
---

# T01: Add failing proof and a named verifier for bulk circle edits, premium gating, and curated CSV export

**Slice:** S03 — Bulk edit, CSV export, and premium workspace actions
**Milestone:** M003

## Description

Define S03’s stopping condition before implementation by adding failing-first store and web tests that prove premium workspace actions must mutate explicit contact targets, export a curated CSV artifact, and surface coherent blocking reasons instead of remaining labels-only controls.

## Steps

1. Create `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` to codify explicit-ID circle membership bulk updates and curated export row mapping that excludes internal-only fields.
2. Create `web-companion/src/__tests__/people-live-workspace-actions.test.js` to assert live bulk/export actions reuse continuity auth, carry explicit target/query state, and fail with structured diagnostics when the live action seam is missing or invalid.
3. Create `web-companion/src/__tests__/people-workspace-actions.contract.tsx` and `web-companion/src/__tests__/people-workspace-export.contract.tsx` to lock loader/render action descriptors, selection semantics, result surfaces, CSV headers, filename behavior, and upgrade gating.
4. Add `scripts/verify-m003-s03-workspace-actions.sh` that runs the Swift and web phases, rejects zero-test false greens, and finishes with a runnable companion smoke for bulk action plus CSV download.

## Must-Haves

- [ ] The failing tests explicitly encode premium gating, explicit selection, and curated export behavior so S03 cannot pass with fake buttons or raw snapshot dumps.
- [ ] At least one Swift test and one web test assert a diagnosable failure-path signal, not just happy-path paid behavior.

## Verification

- The new tests and verifier script exist, execute in the current runners, and fail because S03 runtime behavior is still missing rather than because the harness is broken.
- `bash scripts/verify-m003-s03-workspace-actions.sh`

## Observability Impact

- Signals added/changed: Expected action reason codes, selection ids/counts, bulk result counts, and CSV export metadata become explicit testable signals before runtime changes start.
- How a future agent inspects this: Read the named Swift/web test files and run the slice verifier to see the intended S03 contract in one place.
- Failure state exposed: Premium lock drift, invalid target selection, and unsafe CSV field leakage fail deterministically in named tests instead of hiding behind inert UI.

## Inputs

- `.gsd/milestones/M003/slices/S03/S03-PLAN.md` — defines the slice goal, must-haves, proof level, and exact verification boundary this task must encode.
- `.gsd/milestones/M003/slices/S01/S01-SUMMARY.md` and `.gsd/milestones/M003/slices/S02/S02-SUMMARY.md` — establish the entitlement and all-contacts workspace seams S03 must extend rather than replace.

## Expected Output

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift`, `web-companion/src/__tests__/people-live-workspace-actions.test.js`, `web-companion/src/__tests__/people-workspace-actions.contract.tsx`, `web-companion/src/__tests__/people-workspace-export.contract.tsx`, and `scripts/verify-m003-s03-workspace-actions.sh` — failing-first executable proof for the complete S03 premium workspace action boundary.
