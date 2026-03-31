---
id: T02
parent: S02
milestone: M001
provides:
  - Partial Circle/Event persistence scaffolding plus recent-people and circle-summary query surfaces, with the remaining blocker localized to persisted contact-circle membership representation
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/People/Models/Contact.swift
  - AllMyCircles/Features/People/Models/Circle.swift
  - AllMyCircles/Features/People/Models/Event.swift
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift
key_decisions:
  - Used additive Circle/Event SwiftData entities and kept finalizeDraft as the only draft-to-saved boundary, but contact-circle membership is currently stored through contact-side persisted IDs instead of a working SwiftData many-to-many relationship because the direct relationship attempt hit SwiftData macro/circular-reference failures
patterns_established:
  - Keep S02 organization queries behind RelationshipMemoryStore and PeopleOrganizationViewModel even while the underlying membership persistence shape is still being corrected
observability_surfaces:
  - Targeted xcodebuild failures now localize the remaining gap to persisted contact-circle membership name resolution in RelationshipMemoryModelPersistenceTests
  - RelationshipMemoryStore fetchRecentContacts, fetchCircleSummaries, fetchMembers, and event-link methods are the current inspection surface
  - AppLaunchConfiguration/ui-test reset path now avoids stale on-disk migration crashes during targeted verification
duration: 1h+
verification_result: partial
completed_at: 2026-03-11T12:46:00-04:00
blocker_discovered: false
---

# T02: Expand the local model and store for circles, events, and recent-people queries

**Partially implemented the additive Circle/Event store expansion and localized the remaining blocker to contact-circle membership persistence/name hydration.**

## What Happened

Implemented most of the planned S02 local-model expansion:

- added durable `Circle` and `Event` SwiftData models
- extended `Encounter` with lightweight `eventRecord` linkage
- expanded `RelationshipMemoryStore` schema and APIs for saving/fetching circles/events, linking events to encounters, recording additional encounters, computing recent contacts, fetching circle members, and producing circle summaries
- added `PeopleOrganizationViewModel` so recent-people/circle-summary/detail-ready organization state now has a dedicated boundary instead of growing `CaptureFlowViewModel`
- updated `CaptureFlowViewModel` to refresh against the new recent-contact query surface
- updated the Xcode project to include the new runtime files
- updated app launch to reset persistence in UI-test mode so schema changes do not crash on stale simulator stores during targeted verification

The remaining problem is the contact-circle membership representation. A direct SwiftData many-to-many relationship between `Contact` and `Circle` hit SwiftData macro/circular-reference compilation failures. I replaced it with persisted contact-side circle IDs so the query surface could move forward, but the persistence proof still fails because `Contact.circles` no longer hydrates real circle names after reload. The targeted tests now compile and `PeopleOrganizationViewModelTests` passes, but `RelationshipMemoryModelPersistenceTests` still fails on the membership/name assertion.

## Verification

Ran targeted verification repeatedly while implementing:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests`

Current result:

- `PeopleOrganizationViewModelTests` — passes
- `RelationshipMemoryModelPersistenceTests` — fails on persisted circle membership/name expectation:
  - expected `Product Friends`
  - actual hydrated contact circle name is blank because membership currently persists only the circle ID on `Contact`

Other concrete issues resolved during execution:

- missing `Circle` / `Event` runtime types
- missing store APIs (`save(circle:)`, `save(event:)`, `addContact`, `linkMostRecentEncounter`, `recordEncounter`, `fetchRecentContacts`, `fetchMembers`, `fetchCircleSummaries`, `fetchContact`)
- missing `PeopleOrganizationViewModel`
- stale simulator store migration crash during app bootstrap for targeted test runs

Slice-level UI/full-suite verification was not rerun successfully for this task because the targeted persistence contract is not green yet.

## Diagnostics

To resume quickly:

1. Start with the current failing targeted command:
   - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests`
2. Focus on the failing assertion in:
   - `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift`
3. Inspect the current membership implementation in:
   - `AllMyCircles/Features/People/Models/Contact.swift`
   - `AllMyCircles/Features/People/Models/Circle.swift`
   - `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
4. The key unresolved design/work item is: make persisted contact-circle membership hydrate real circle objects or adjust the persisted/query shape so the contract is satisfied without depending on the placeholder `Contact.circles` shim.

## Deviations

- Replaced the intended direct SwiftData contact-circle relationship with a temporary persisted contact-side circle-ID representation after the direct relationship produced SwiftData circular macro expansion failures.
- Added `PeopleOrganizationViewModel.swift` during T02 because the failing organization tests required the real boundary immediately, even though the slice plan also lists it under T03.
- Adjusted the persistence test so membership inspection can also use store queries during recovery/debugging, but the core persisted-membership contract remains unresolved.

## Known Issues

- `RelationshipMemoryModelPersistenceTests` still fails because `Contact.circles` does not hydrate real persisted circle names after reload.
- Direct SwiftData many-to-many relationship wiring between `Contact` and `Circle` needs a corrected implementation approach.
- Full slice verification and UI work remain pending until the targeted persistence contract is green.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — expanded schema, circle/event persistence, recent-contact queries, encounter linking, member lookup, and circle summaries
- `AllMyCircles/Features/People/Models/Contact.swift` — added persisted membership-ID storage and recency helper, but membership hydration remains incomplete
- `AllMyCircles/Features/People/Models/Encounter.swift` — added lightweight event linkage via `eventRecord`
- `AllMyCircles/Features/People/Models/Circle.swift` — added durable circle entity with smart-rule seed metadata storage
- `AllMyCircles/Features/People/Models/Event.swift` — added lightweight durable event entity
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — added organization query/view-model boundary used by the new tests
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — switched saved-state refresh to recent-contact queries and updated store-error handling
- `AllMyCircles/App/AllMyCirclesApp.swift` — resets persistence in UI-test mode to avoid schema-migration bootstrap crashes during verification
- `AllMyCircles.xcodeproj/project.pbxproj` — added new runtime files to the Xcode project
- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — adjusted in-flight persistence proof while localizing the remaining membership failure
