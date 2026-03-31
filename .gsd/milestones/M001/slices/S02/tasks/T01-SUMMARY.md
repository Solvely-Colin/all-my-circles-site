---
id: T01
parent: S02
milestone: M001
provides:
  - Failing proof coverage for S02 circles, events, recent-people, and history contracts
key_files:
  - AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift
  - AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift
  - AllMyCirclesUITests/Support/UITestSupport.swift
  - AllMyCircles.xcodeproj/project.pbxproj
key_decisions:
  - Added S02 proof tests directly to the Xcode project so targeted xcodebuild runs compile the new contract surface instead of silently skipping it
patterns_established:
  - Use failing test names and stable accessibility identifiers as the slice contract for new organization/history surfaces before implementing runtime behavior
observability_surfaces:
  - Targeted xcodebuild failures for missing Circle/Event models, RelationshipMemoryStore query APIs, PeopleOrganizationViewModel, and Circles/history UI identifiers
duration: 1h
verification_result: passed
completed_at: 2026-03-11T12:36:00-04:00
blocker_discovered: false
---

# T01: Add failing proof for circles, events, and organization flows

**Added executable failing proofs for S02 persistence, organization queries, and circles/history UI flows.**

## What Happened

Created the three S02 proof files and updated UI test support to carry a seed-scenario launch argument for future fixture seeding. The new tests define the slice contract for:

- durable `Circle` and `Event` models
- persisted contact-circle membership and encounter-event linkage
- recent-contact ordering and circle-member queries from `RelationshipMemoryStore`
- a new `PeopleOrganizationViewModel` orchestration surface
- stable Circles/recent-people/person-history accessibility identifiers in UI tests

The first verification run incorrectly passed because the new test files were not yet included in `AllMyCircles.xcodeproj`. I verified that, added the new files/groups/build-phase entries to the project, and reran the targeted slice command. The rerun failed for the expected S02 gaps: missing `Circle`/`Event` types, missing store APIs such as `fetchRecentContacts`, `fetchMembers`, `addContact`, and `linkMostRecentEncounter`, and missing `PeopleOrganizationViewModel`.

I also ran the full scheme verification command required by the slice plan. It still fails on pre-existing S01 fixture/recovery issues (`fixtureMissing("sample-card")`, `fixtureMissing("sample-badge")`, and the existing recovery UI test), which are outside this task. The new S02 proofs are now in place and wired into the project so future agents can drive implementation from explicit failures instead of missing test coverage.

## Verification

- Ran targeted slice verification:
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
- Confirmed targeted verification fails for missing S02 behavior, including:
  - `Cannot find 'Circle' in scope`
  - `Cannot find 'Event' in scope`
  - `RelationshipMemoryStore` missing `addContact`, `linkMostRecentEncounter`, `fetchCircles`, `fetchContact`, `fetchRecentContacts`, `fetchMembers`, `recordEncounter`
  - `Cannot find 'PeopleOrganizationViewModel' in scope`
- Ran slice-level full-scheme verification:
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`
- Full scheme still fails on existing unrelated issues:
  - `CaptureFlowViewModelTests` fixture lookups for `sample-card` / `sample-badge`
  - existing `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`

## Diagnostics

To inspect this task later:

1. Run the targeted S02 xcodebuild command above.
2. Read the compile failures from:
   - `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift`
   - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
3. Read the UI contract in:
   - `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
4. Confirm the tests are wired into the project via:
   - `AllMyCircles.xcodeproj/project.pbxproj`

The failing symbol names localize exactly what S02 implementation work remains.

## Deviations

None.

## Known Issues

- Full-scheme verification is not green because of pre-existing fixture and recovery-test failures unrelated to S02 proof creation.
- The new UI proof was added and project-wired, but it cannot execute until the missing S02 unit-test compile errors are implemented.

## Files Created/Modified

- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — failing persistence contract for circles, events, memberships, recents, and smart-rule seed metadata
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — failing orchestration/query contract for recent people, circle summaries, members, and detail-ready encounter history
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — failing UI proof for Circles navigation, recent people, circle detail membership, and person history anchors
- `AllMyCirclesUITests/Support/UITestSupport.swift` — added seed-scenario launch argument support for future deterministic S02 app seeding
- `AllMyCircles.xcodeproj/project.pbxproj` — added the new S02 test files to test targets so targeted xcodebuild runs include them
