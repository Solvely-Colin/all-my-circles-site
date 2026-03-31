---
estimated_steps: 5
estimated_files: 6
---

# T01: Create the iPhone app skeleton and executable verification harness

**Slice:** S01 — iPhone capture and offline draft loop
**Milestone:** M001

## Description

Create the greenfield iPhone project, app/test targets, and first failing verification harness so S01 execution can proceed with a real runtime and an unambiguous definition of done.

## Steps

1. Scaffold the iPhone SwiftUI project with XcodeGen, app target, unit-test target, and UI-test target sized for local-first SwiftData work.
2. Add the base app entry, root view shell, test support utilities, and simulator scheme configuration needed for CLI build/test execution.
3. Create `DraftFinalizeValidatorTests`, `DraftPersistenceRecoveryTests`, `CaptureFlowViewModelTests`, and `CaptureReviewFlowUITests` with explicit assertions matching the slice verification contract.
4. Add fixture placeholders and launch arguments/test hooks so later scan-flow UI tests can run deterministically in simulator.
5. Run generation plus tests, confirm the suite fails only because S01 behavior is not implemented yet, and capture that as the starting point.

## Must-Haves

- [ ] A real iPhone app project exists locally with executable app, unit-test, and UI-test targets.
- [ ] The named S01 verification files exist and fail for expected missing-feature reasons instead of project/setup errors.
- [ ] CLI generation and simulator test commands are documented by the working target/scheme setup.

## Verification

- `xcodegen generate`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`

## Observability Impact

- Signals added/changed: test-visible launch arguments and fixture mode switches for deterministic capture-flow inspection.
- How a future agent inspects this: run the slice test command and read targeted failures from the named test files.
- Failure state exposed: setup/build misconfiguration is separated from feature failures because the project boots and the tests reach intentional assertions.

## Inputs

- `.gsd/milestones/M001/slices/S01/S01-PLAN.md` — slice verification contract and task sequencing.
- Preloaded S01 research summary — confirms greenfield SwiftUI + SwiftData direction and draft-first architecture.

## Expected Output

- `project.yml` — generated project definition for the iPhone app and test targets.
- `AllMyCirclesTests/CaptureDomain/DraftFinalizeValidatorTests.swift` — failing contract tests for finalize validation.
- `AllMyCirclesTests/Persistence/DraftPersistenceRecoveryTests.swift` — failing persistence/recovery tests.
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — failing capture pipeline tests.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — failing real-flow UI tests.
