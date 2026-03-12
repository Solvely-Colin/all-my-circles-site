---
id: T01
parent: S04
milestone: M002
provides:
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
