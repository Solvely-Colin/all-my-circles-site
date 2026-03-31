# S03: Contextual recall and recent-people experience — UAT

**Milestone:** M001
**Written:** 2026-03-11

## UAT Type

- UAT mode: artifact-driven
- Why this mode is sufficient: S03 closeout is constrained by a targeted UI-test selector that still executes 0 UI tests in this environment, so the most honest acceptance artifact is a proof-backed review of the shipped store/view-model contract, seeded recall shell, and visible diagnostics rather than pretending a fully exercised UI automation run occurred.

## Preconditions

- The repository is on the S03 slice branch with the shipped recall code present.
- The seeded recall scenario exists in `AllMyCircles/App/UITestSeeder.swift` as `contextualRecall`.
- The targeted S03 verification command has been run successfully in the current environment.
- Tester can inspect the People-tab accessibility identifiers and recall surfaces in code/tests if needed.

## Smoke Test

Run the targeted S03 verification command and confirm that the persistence and view-model recall suites execute and pass while the current UI-test selector caveat is still reported honestly:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests`

## Test Cases

### 1. Store-backed recall covers the promised contextual dimensions

1. Run `RelationshipMemoryRecallPersistenceTests` through the targeted S03 verification command.
2. Confirm the executed tests assert matching/filtering across company, circles, events, location, notes, interests/tags, and recent encounter ordering.
3. **Expected:** The suite passes and the recall contract is proven at the store boundary with deterministic match metadata and no-match diagnostics.

### 2. People-tab orchestration keeps recent people, activates recall, and exposes detail-ready results

1. Run `PeopleRecallViewModelTests` through the targeted S03 verification command.
2. Inspect the test names and assertions to confirm they cover recent-people state, active recall query/filter state, result section switching, empty-state diagnostics, and detail-ready result snapshots.
3. **Expected:** The suite passes and proves the People tab is consuming recall through `PeopleOrganizationViewModel` rather than ad hoc view-local filtering.

### 3. Recall UI shell is inspectable even though targeted UI automation is caveated

1. Inspect `AllMyCircles/Features/People/Views/PeopleHomeView.swift` and `AllMyCirclesUITests/People/ContextualRecallUITests.swift`.
2. Confirm the People tab exposes stable identifiers for query input, filters, result rows, result reasons, empty-state diagnostics, recent people header, recovery row, and person detail.
3. **Expected:** The runtime UI shell and seeded test flow are clearly wired for recall inspection, even though the current xcodebuild selector still does not execute the UI cases.

## Edge Cases

### Empty recall result with inspectable failure state

1. Review the no-match assertions in `PeopleRecallViewModelTests` and `RelationshipMemoryRecallPersistenceTests`.
2. **Expected:** Empty results expose deterministic diagnostics and empty-state messaging rather than silently falling back to a misleading recent-people list.

### Result ordering regression risk

1. Review the ranking assertions in `RelationshipMemoryRecallPersistenceTests`.
2. **Expected:** Result order is tied to deterministic stored-data logic so recency and contextual ranking regressions localize in tests rather than being hidden inside the view.

## Failure Signals

- `RelationshipMemoryRecallPersistenceTests` or `PeopleRecallViewModelTests` fail or stop executing.
- Recall dimensions disappear from the store contract or stop producing deterministic match reasons.
- The People tab loses stable identifiers like `peopleRecallQueryField`, `peopleRecallResultRow_*`, or `peopleRecallEmptyTitle`.
- A green xcodebuild result is presented as full UI proof even though `AllMyCirclesUITests.xctest` still reports 0 executed tests.

## Requirements Proved By This UAT

- R004 — proves the validated S03 proof boundary: store-backed contextual recall across the promised dimensions, deterministic recall orchestration in the People tab, and visible empty-state/match diagnostics.

## Not Proven By This UAT

- Fully executed end-to-end recall UI automation in the current environment, because the targeted UI-test selector still executes 0 tests.
- M001 full-scheme simulator health, because existing capture UITest failures outside S03 still block that broader proof.
- S04 concerns such as account-backed sync, web companion continuity, or sync failure visibility.

## Notes for Tester

Treat this UAT as an honest acceptance record of what S03 actually proved, not as a substitute for later runtime/UI verification once the selector issue is fixed. If milestone-close confidence depends on exercised recall UI automation, reconcile the targeted UI-test selector/environment first and rerun acceptance with real executed UI cases.
