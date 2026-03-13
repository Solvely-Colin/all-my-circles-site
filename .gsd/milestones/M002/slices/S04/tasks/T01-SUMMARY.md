---
id: T01
parent: S04
milestone: M002
provides:
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
  - An explicit S04 proof boundary tied to executing hosted continuity, imported-source review, person-detail projection, and existing web continuity seams
key_files:
  - .gsd/milestones/M002/slices/S04/S04-PLAN.md
  - AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift
  - web-companion/src/__tests__/people-sync-continuity.contract.tsx
key_decisions:
  - S04 verification must stay anchored to existing executing proof surfaces and must explicitly document the web test-runner mapping plus the still-open relaunch/selector caveat.
patterns_established:
  - Bento refresh work may add only lightweight semantic guards that preserve stable identifiers and truthful runtime seams.
observability_surfaces:
  - bash scripts/verify-s01-live-continuity.sh
  - AllMyCirclesUITests/AdditionalIngestionSourcesUITests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift
  - web-companion/src/__tests__/people-sync-continuity.contract.tsx
  - web-companion/src/__tests__/people-live-continuity.test.js
duration: ~45m
verification_result: passed
completed_at: 2026-03-11T20:07:00-04:00
blocker_discovered: false
---

# T01: Lock the assembled proof boundary and Bento system contract

**Locked S04 to real executing continuity/review/detail proof surfaces and added only low-cost semantic guards for the upcoming Bento refresh.**

## What Happened

I started from the S01-S03 summaries and S04 research/plan to confirm the truthful proof boundary S04 can rely on before any visual restyling starts. That review confirmed four real seams: the hosted continuity script from S01, the imported-source UI regression surface from S02, the person-detail projection surface from S03, and the existing web continuity tests run through the web companion’s node test runner.

I then tightened the existing proof surfaces with lightweight assertions only. In `AdditionalIngestionSourcesUITests`, I added guards that the review screen still exposes the imported-source guidance hook and a real finalize button element before asserting that save stays blocked. In `PeopleOrganizationViewModelTests`, I added a detail projection check that merged source-capture summaries still surface explicit diagnostics slots. In the web contract test, I added a low-cost assertion that the person detail contract continues to expose source-capture kind data. These are semantic contract guards, not a new harness.

I updated `S04-PLAN.md` to make the proof boundary explicit: which executing surfaces count, which identifiers/semantics must remain stable through the Bento refresh, how the web runner truthfully maps the `.integration.tsx` contract path to the real `.test.js` implementation, and that the known relaunch regression plus `Executed 0 tests` selector quirk remain open caveats that S04 must keep stating plainly.

## Verification

Passed:
- `bash scripts/verify-s01-live-continuity.sh`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests/testCaptureHomeShowsAdditionalImportEntrypointsAndEmailSignatureReviewFlowBlocksSaveWithoutEncounter -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`

Observed caveat during the plan-specified targeted mobile command:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
  - `PeopleOrganizationViewModelTests` reported `Executed 0 tests`
  - `AdditionalIngestionSourcesUITests` executed 4 tests and failed on the pre-existing `testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` relaunch/seed path, which confirms the selector/relaunch caveat remains real and must stay documented

## Diagnostics

Future agents should inspect S04 proof strength with:
- `bash scripts/verify-s01-live-continuity.sh` for the highest-signal hosted continuity baseline
- `xcodebuild` on `AdditionalIngestionSourcesUITests` for real imported-source review semantics, while checking whether tests actually executed
- `xcodebuild` on `PeopleOrganizationViewModelTests` for saved-detail projection semantics, again checking for `Executed 0 tests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx` for the web continuity contract; the runner maps the `.integration.tsx` name to the real `people-live-continuity.test.js` surface

## Deviations

The task plan named a web `.integration.tsx` test file that does not physically exist in the repo. I did not invent a fake replacement file; instead, I preserved the existing truthful runner behavior and documented in the slice plan that the command is mapped by `web-companion/scripts/run-tests.mjs` to the real `people-live-continuity.test.js` surface.

## Known Issues

- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains an open milestone caveat from S01.
- The broader targeted mobile verification command still demonstrates the generated-project selector quirk (`Executed 0 tests`) and also surfaces the existing ambiguous-match UI regression path when the full `AdditionalIngestionSourcesUITests` class is run.
- Because of that, S04 must continue treating the hosted continuity script and explicitly executed targeted tests as the honest baseline rather than claiming selector-only confidence.

## Files Created/Modified

- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — added the explicit S04 proof boundary, preserved-hooks contract, and honest selector/relaunch caveat language; marked T01 done.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — added lightweight imported-source guidance/finalize-button semantic guards for the review surface.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — added a low-cost assertion that projected source-capture diagnostics remain present in the saved-detail contract.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — added a low-cost source-capture kind assertion to protect person-detail shell semantics through the Bento refresh.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
  - Failing-first mobile and web proof surfaces for the S04 premium refresh plus two truthful M002 verification scripts that reject false-green UI execution
key_files:
  - AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift
  - AllMyCirclesUITests/People/ContextualRecallUITests.swift
  - AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift
  - web-companion/src/__tests__/people-sync-continuity.test.js
  - web-companion/src/__tests__/people-live-continuity.test.js
  - scripts/verify-m002-mobile-surfaces.sh
  - scripts/verify-m002-assembled.sh
key_decisions:
  - Use direct UI suite selectors for M002 mobile proof because they execute real tests in this repo, unlike the previously caveated subgroup selector shapes.
  - Treat `Executed 0 tests` as a hard verification failure in the new M002 wrappers instead of allowing raw xcodebuild output to pass through unqualified.
patterns_established:
  - Final-assembly proof should fail on missing premium-state hooks and preserved trust surfaces, not only on lower-level continuity regressions.
  - Phase-oriented shell wrappers are the authoritative inspection surface for milestone-close proof because they name the failing phase and preserve executed-test evidence.
observability_surfaces:
  - bash scripts/verify-m002-mobile-surfaces.sh
  - bash scripts/verify-m002-assembled.sh
  - Xcode UI suite summaries with executed-test counts
  - node test failures for missing `screen.shell` and `detailPanels` contract fields
duration: 55m
verification_result: passed
completed_at: 2026-03-12T18:27:56Z
blocker_discovered: false
---

# T01: Add failing assembled-proof coverage and truthful verification scripts

**Added honest failing-first mobile/web proof coverage for S04 and wrapped it in named M002 verification scripts that reject zero-executed UI runs.**

## What Happened

This task turned the final-slice demo into executable proof before any Bento styling work started.

On mobile, I extended the existing capture, recall, and sync UI suites so they now demand the new S04 premium hierarchy hooks that do not exist yet: review hero/trust/finalize surfaces, recall hero surface, person-detail hero surface, and sync hero/attention surfaces. Those assertions were added on top of real existing flows rather than synthetic placeholders, so the suite still exercises capture/review navigation, recall navigation, and sync attention state while failing honestly on the missing S04 UI layer.

On web, I extended the continuity tests to require a richer companion contract: `screen.shell`, section metadata, and detail-panel structure for identity, timeline, and continuity. Those fields are intentionally absent today, which gives S04 a real failing contract for the upcoming web-shell work instead of a vague styling TODO.

I also added two new verification entrypoints. `scripts/verify-m002-mobile-surfaces.sh` runs the real mobile UI suite selectors one phase at a time and explicitly fails on `Executed 0 tests` or on missing executed-test summaries. `scripts/verify-m002-assembled.sh` composes the mobile proof wrapper, the web companion proof, and the existing S01 continuity script into one named milestone-close path.

The useful discovery from execution is that direct suite selectors like `-only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests` do execute real UI tests in this repo. The previously caveated subgroup selector shapes are still the unreliable ones. That lets the new wrapper script use a truthful command contract today instead of waiting for a broader project-file cleanup.

## Verification

Ran:

- `bash scripts/verify-m002-mobile-surfaces.sh`
- `bash scripts/verify-m002-assembled.sh`

Observed results:

- `scripts/verify-m002-mobile-surfaces.sh` exists, executes the three intended UI suite phases, and fails honestly with real test execution:
  - capture review and relaunch proof → executed 2 tests, failed on missing `draftReviewHeroCard`
  - people recall and detail proof → executed 2 tests, failed on missing `peopleRecallHeroCard`
  - sync status attention proof → executed 1 test, failed on missing `syncStatusHeroCard`
- The mobile wrapper did not report any `Executed 0 tests` false-green path during these direct suite runs.
- `scripts/verify-m002-assembled.sh` exists, names each phase, and fails for the right reasons:
  - mobile premium surface proof fails through the mobile wrapper above
  - web companion shell and continuity proof fails on missing `screen.shell.productName` / richer shell contract
  - hosted continuity regression phase is still invoked, but currently also fails because the web continuity tests now encode the richer S04 shell/detail contract

That is the intended T01 end state: the scripts exist, the proof surfaces are real, and they fail because S04 work is missing — not because the wrapper scripts are broken or because Xcode returned a false-green 0-test success.

## Diagnostics

- Run `bash scripts/verify-m002-mobile-surfaces.sh` to see the named mobile phase that is currently missing its S04 hook.
- Run `bash scripts/verify-m002-assembled.sh` to see whether the current blocker is mobile premium surfaces, web shell/detail structure, or the hosted continuity regression path.
- The fastest ground-truth for selector reliability is now the direct suite shape used in the wrapper scripts, not the older subgroup-style `-only-testing` arguments.

## Deviations

- Extending the existing web continuity tests means `scripts/verify-s01-live-continuity.sh` now fails on the richer S04 shell/detail expectations, not only on lower-level continuity behavior. That is acceptable for T01’s failing-first proof goal, but it narrows the old script’s role and should be reconsidered during later S04 proof-hardening if a cleaner separation becomes worthwhile.

## Known Issues

- The underlying relaunch recovery gap from S01 is still present and now sits behind the new premium-surface assertions in the capture suite.
- The new web contract currently fails with missing `screen.shell` / `detailPanels` structure because the companion shell has not been implemented yet.
- `scripts/verify-s01-live-continuity.sh` is no longer a pure hosted-continuity regression surface after these test extensions; it now also reflects missing S04 web-shell work.

## Files Created/Modified

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — added S04 review/detail premium-surface assertions on top of the real capture and relaunch flows
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — added recall/detail premium-surface assertions to the real people navigation flows
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — added sync hero/attention premium-surface assertions to the seeded sync states
- `web-companion/src/__tests__/people-sync-continuity.test.js` — extended executable continuity proof to require the future shell/section/detail contract
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — mirrored the richer continuity contract for the source contract file
- `web-companion/src/__tests__/people-live-continuity.test.js` — extended live continuity proof to require the future shell/detail continuity structure
- `scripts/verify-m002-mobile-surfaces.sh` — new truthful mobile proof wrapper with executed-test validation and named phases
- `scripts/verify-m002-assembled.sh` — new milestone-close orchestrator for mobile, web, and hosted continuity phases
- `.gsd/DECISIONS.md` — recorded the direct-suite selector decision for truthful UI proof
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
