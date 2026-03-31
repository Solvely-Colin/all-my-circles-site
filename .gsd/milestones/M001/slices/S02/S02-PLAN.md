# S02: Relationship memory model and circles

**Goal:** Turn the verified S01 saved-record flow into a real relationship-memory organization layer by adding durable circles and events, accumulated encounter history, and app navigation where circles and recent people are first-class destinations.
**Demo:** In the iPhone app, a finalized person can appear in a recent-people list, show multiple encounters and linked event context on detail, belong to visible circles, and be browsed through a dedicated Circles destination backed by real local persistence.

## Must-Haves

- Durable local `Circle` and lightweight `Event` entities exist in SwiftData and are wired into finalized `Contact`/`Encounter` records without breaking the S01 draft-finalize boundary.
- Finalized contacts accumulate encounter history over time, person detail shows that history plus source context, and the app exposes a stable recency ordering the next slice can reuse.
- Circles are a first-class navigation destination with real list/detail/member flows, manual membership editing, and stored smart-rule seed metadata for tags/interests/events.
- Slice verification proves both the relationship-memory contract and the user-visible circles/recent-people flows, including at least one diagnostic surface for persisted organization state.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — asserts additive SwiftData model wiring for `Circle`, `Event`, contact-circle membership, event-linked encounters, recency ordering, and persisted smart-rule seed metadata.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — asserts the organization/query surface used by People and Circles can load recent contacts, circle summaries, circle members, and detail-ready encounter history from the real store.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — exercises the app shell, Circles tab, recent people list, circle detail membership, and person detail multi-encounter/event visibility using stable accessibility identifiers.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`

## Observability / Diagnostics

- Runtime signals: persisted circle membership, event linkage, last-encounter timestamps, and smart-rule seed metadata on local models; stable empty-state and membership count UI identifiers for organization surfaces.
- Inspection surfaces: `RelationshipMemoryStore` fetch/query methods, organization-focused unit tests, People/Circles UI state, and person-detail accessibility identifiers for encounter/event history.
- Failure visibility: missing memberships, broken event links, empty recents/circles states, and stale history ordering become visible through deterministic test assertions and explicit UI count/detail surfaces.
- Redaction constraints: do not add raw secrets or external sync data; keep diagnostics limited to local relationship-memory metadata already visible in product surfaces.

## Integration Closure

- Upstream surfaces consumed: `RelationshipMemoryStore`, `CaptureFlowViewModel`, S01 finalized `Contact`/`Encounter`/`SourceCapture` entities, `RootView`, `PeopleHomeView`, and `PersonDetailView`.
- New wiring introduced in this slice: additive SwiftData schema for `Circle` and `Event`, finalized-data query/view-model boundary for recent people and circles, and app-shell navigation that elevates Circles alongside Capture and People.
- What remains before the milestone is truly usable end-to-end: contextual search quality and recent-people recall polish in S03; account-backed sync and web companion continuity in S04.

## Tasks

- [x] **T01: Add failing proof for circles, events, and organization flows** `est:45m`
  - Why: S02 needs executable stopping conditions before implementation, covering both persistence contracts and user-visible circles/history flows.
  - Files: `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`, `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`, `AllMyCirclesUITests/Support/UITestSupport.swift`
  - Do: Create new failing unit and UI tests that seed real local data and assert circle/event persistence, recent-people ordering, circle-member browsing, multi-encounter person detail visibility, and stable accessibility identifiers needed for S02 surfaces while preserving S01 anchors.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
  - Done when: The new S02-specific tests exist, compile, and fail for missing S02 behavior rather than missing files or malformed harness setup.
- [x] **T02: Expand the local model and store for circles, events, and recent-people queries** `est:1h`
  - Why: Circles and event context must become durable first-class entities before the UI can present them truthfully.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/Models/Contact.swift`, `AllMyCircles/Features/People/Models/Encounter.swift`, `AllMyCircles/Features/People/Models/Circle.swift`, `AllMyCircles/Features/People/Models/Event.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift`
  - Do: Add additive SwiftData models and relationships for circles and lightweight events, preserve `finalizeDraft` as the only draft-to-saved boundary, add store APIs for recent contacts/circle summaries/memberships/event lookup, and seed minimal smart-rule metadata plus recency helpers without introducing a heavy rule engine.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests`
  - Done when: The store persists circles/events/memberships locally, exposes deterministic recent/circle queries, and the S02 model/query tests pass.
- [x] **T03: Build recent people, circles navigation, and richer detail/history surfaces** `est:1h 15m`
  - Why: R005 is only met if circles feel primary in the app and saved contacts lead to richer relationship-memory flows instead of a flat list.
  - Files: `AllMyCircles/App/RootView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/People/Views/CircleDetailView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - Do: Introduce a dedicated organization view model or equivalent boundary for recent people and circles, update the tab shell to surface Circles top-level, render circle cards/list-detail flows and membership counts, and upgrade person detail to show multiple encounters, linked events, circle membership, and existing source context with stable identifiers.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
  - Done when: The app has real Capture/People/Circles navigation, recent people and circle flows are backed by store data, and person detail exposes accumulated history rather than only the first encounter.
- [x] **T04: Wire membership editing and finish full-slice verification** `est:45m`
  - Why: The slice is not complete until manual circle organization works end-to-end and the whole scheme passes with S01 still intact.
  - Files: `AllMyCircles/Features/People/Views/CircleDetailView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Do: Add real manual membership editing wired through the store, ensure circle/member counts and empty states update deterministically, preserve S01 recovery/detail anchors, and run the targeted plus full-scheme verification loop to confirm S02 behavior without regressing capture flows.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests` then `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`
  - Done when: Manual circle membership changes are reflected in the Circles and person-detail flows, S02 UI tests pass, and the full AllMyCircles suite is green.

## Files Likely Touched

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/People/Models/Contact.swift`
- `AllMyCircles/Features/People/Models/Encounter.swift`
- `AllMyCircles/Features/People/Models/Circle.swift`
- `AllMyCircles/Features/People/Models/Event.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/People/Views/CircleDetailView.swift`
- `AllMyCircles/App/RootView.swift`
- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
- `AllMyCirclesUITests/Support/UITestSupport.swift`
