---
id: T01
parent: S03
milestone: M003
provides:
  - Failing-first Swift and web proof for S03 workspace bulk-edit, premium gating, live-action, and curated CSV contracts plus a named verifier.
key_files:
  - AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift
  - web-companion/src/__tests__/people-live-workspace-actions.test.js
  - web-companion/src/__tests__/people-workspace-actions.contract.tsx
  - web-companion/src/__tests__/people-workspace-export.contract.tsx
  - scripts/verify-m003-s03-workspace-actions.sh
key_decisions:
  - Lock the missing shared workspace action/export seam by making tests fail on absent `workspace-actions.js`, absent loader action descriptors, and missing named store export helper instead of tolerating label-only UI.
patterns_established:
  - S03 proof starts red on named contract files plus one verifier, with explicit failure messages for missing live action seams, missing explicit selection state, and missing curated export helpers.
observability_surfaces:
  - scripts/verify-m003-s03-workspace-actions.sh
  - AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift
  - web-companion/src/__tests__/people-live-workspace-actions.test.js
  - web-companion/src/__tests__/people-workspace-actions.contract.tsx
  - web-companion/src/__tests__/people-workspace-export.contract.tsx
  - .gsd/artifacts/m003-s03-workspace-actions/
duration: 1h 05m
verification_result: passed
completed_at: 2026-03-16 11:15:30 EDT
blocker_discovered: false
---

# T01: Add failing proof and a named verifier for bulk circle edits, premium gating, and curated CSV export

**Added failing-first Swift/web proofs and a named S03 verifier that go red for the missing workspace action/export runtime instead of passing on inert premium labels.**

## What Happened

I created the five proof artifacts the slice plan called for.

On the Swift side, `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` now does three things: it proves the existing membership seam can mutate only explicit selected contact ids, it proves invalid explicit ids already fail with a diagnosable store error, and it fails deliberately on the missing named curated export helper with a message that points at the current raw continuity/source-capture proximity.

On the web side, `people-live-workspace-actions.test.js` now locks the live-action contract around continuity auth, explicit selected ids, carried query state, and structured unavailable/invalid-payload failures. `people-workspace-actions.contract.tsx` now locks the shared loader/render expectations for `workspaceSelection`, `workspaceActions`, and `workspaceActionResult` across people and circles surfaces. `people-workspace-export.contract.tsx` now locks the missing shared curated CSV mapper around stable headers, filename behavior, row/column metadata, and exclusion of internal sync/source fields.

I also added `scripts/verify-m003-s03-workspace-actions.sh` as the named slice verifier. It runs the new Swift phase plus the three named web phases, rejects zero-test false greens, and finishes with a runnable companion smoke that posts a bulk circle-membership action and requests `/people/export.csv`, saving smoke artifacts under `.gsd/artifacts/m003-s03-workspace-actions/`.

The verifier now goes red for the intended reasons:
- the Swift export test fails because `RelationshipMemoryStore.curatedWorkspaceCSVExport(selectedContactIDs:query:)` does not exist yet
- the live/export web tests fail because `web-companion/lib/data/workspace-actions.js` does not exist yet
- the action contract test fails because the loader/routes still expose no explicit selection or action/result surfaces
- the server smoke fails because the companion still routes those future action/export paths into the existing person-detail fallback instead of real bulk/export endpoints

## Verification

Ran the slice verifier:

- `bash scripts/verify-m003-s03-workspace-actions.sh`
  - `AllMyCirclesTests/RelationshipMemoryWorkspaceActionTests` executed 3 tests; 2 passed and 1 failed on the missing curated export helper contract, which is the intended red state for T01.
  - `web-companion/src/__tests__/people-live-workspace-actions.test.js` executed 6 tests; the 3 new S03 tests failed on missing `workspace-actions.js` while the pre-existing S02 live workspace tests still passed, proving the runner is healthy.
  - `web-companion/src/__tests__/people-workspace-actions.contract.tsx` executed 3 tests and failed on missing `workspaceSelection`, `workspaceActions`, and route `selection` state.
  - `web-companion/src/__tests__/people-workspace-export.contract.tsx` executed 2 tests and failed on missing `workspace-actions.js`.
  - the runnable smoke started the companion successfully, then failed on `/people/actions/bulk-circle-membership` and `/people/export.csv` because those routes do not exist yet.

Also exercised the shipped UI surface in-browser against a live local server:

- started `web-companion/server.mjs` on port `3320`
- loaded `http://127.0.0.1:3320/people?circle=Builders&selected=person-jordan`
- explicit browser assertions passed for URL load, `planPanel` visibility, `featureGatesPanel` visibility, no console errors, and no failed requests on the current read-only workspace shell

## Diagnostics

- Run `bash scripts/verify-m003-s03-workspace-actions.sh` for the authoritative red/green answer on S03’s proof surface.
- Read `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` for the explicit selected-id mutation baseline and the missing export-helper failure message.
- Read `web-companion/src/__tests__/people-live-workspace-actions.test.js` for the expected live auth headers, request shapes, and structured error codes.
- Read `web-companion/src/__tests__/people-workspace-actions.contract.tsx` for the exact missing loader/render keys and `data-testid` hooks.
- Read `web-companion/src/__tests__/people-workspace-export.contract.tsx` for the locked CSV headers, filename regex, and redaction expectations.
- Smoke artifacts land in `.gsd/artifacts/m003-s03-workspace-actions/`.

## Deviations

- The Swift export proof uses a named-missing-helper failure against `RelationshipMemoryStore.swift` source presence rather than a full behavioral export-row assertion, because T01’s contract had to stay runnable before the store grows the export API in T02.

## Known Issues

- `scripts/verify-m003-s03-workspace-actions.sh` currently hits the existing `/people/:id` fallback when it probes the future bulk/export routes, so the smoke red is a 500 “Person not found” until T03/T04 add real routes.
- `people-live-workspace-actions.test.js` and `people-workspace-export.contract.tsx` intentionally fail on the absent `web-companion/lib/data/workspace-actions.js` module until T02 creates it.

## Files Created/Modified

- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceActionTests.swift` — failing-first store proof for explicit-id circle membership behavior, invalid-target diagnostics, and the missing named curated export helper.
- `AllMyCircles.xcodeproj/project.pbxproj` — wired the new XCTest file into the `AllMyCirclesTests` target and Persistence group.
- `web-companion/src/__tests__/people-live-workspace-actions.test.js` — failing-first live action/export auth and structured-diagnostics contract.
- `web-companion/src/__tests__/people-workspace-actions.contract.tsx` — failing-first loader/render contract for action descriptors, explicit selection state, and result surfaces.
- `web-companion/src/__tests__/people-workspace-export.contract.tsx` — failing-first curated CSV header/filename/redaction contract.
- `scripts/verify-m003-s03-workspace-actions.sh` — named S03 verifier with zero-test guards and runnable bulk-action + CSV smoke output.
