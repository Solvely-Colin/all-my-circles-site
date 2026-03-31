# S03: Contextual recall and recent-people experience

**Goal:** Deliver local-first contextual recall in the iPhone app so saved relationship-memory records can be found by recency and contextual dimensions instead of only browsed as a static recent list.
**Demo:** In the People tab, a user can browse recent people, enter a recall query, optionally narrow with contextual filters, open a real person detail from the results, and see deterministic match reasons backed by stored contacts, encounters, circles, and events.

## Must-Haves

- Store-backed contextual recall/query contract over the S03 dimensions promised by the roadmap: event, location, notes, interests, circles, tags, company, and recent encounter activity.
- Recent-people experience remains first-class in the People tab while adding recall without hiding the recovery row from S01.
- Recall results and person-detail navigation reuse the existing organization/detail seams instead of inventing view-local filtering.
- The slice defines a deterministic result-ordering and match-reason contract that can be asserted in tests.
- Stable diagnostics exist so a future agent can inspect what matched, why it matched, and why a query returned empty results.
- Verification proves recall behavior on real stored data through persistence, view-model, and UI tests.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: no

## Verification

- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift` — proves the store-backed recall query contract over company, circle, event, location, notes, tags/interests metadata, and recent-encounter ordering, including empty-result and match-reason diagnostics.
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift` — proves recall state orchestration for recent people, active query/filter state, result sections, and detail-ready snapshots built from the real store.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — proves the seeded People-tab recall flow in the running app: recent list visibility, contextual search/filtering, empty-state diagnostics, result rows, and navigation into person detail.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests`

## Observability / Diagnostics

- Runtime signals: typed recall query value objects plus deterministic match metadata on each result snapshot identifying matched dimensions and recency contribution.
- Inspection surfaces: `RelationshipMemoryStore` recall fetch APIs, recall-oriented view-model state, seeded UI identifiers for query input/filter chips/results/empty state, and the seeded UI-test scenario in `UITestSeeder`.
- Failure visibility: empty-state reason text for no-match queries, per-result match reasons in the view-model/store contract, and deterministic ordering so ranking regressions localize in tests.
- Redaction constraints: diagnostics must stay local, avoid raw source-asset payloads, and expose only user-visible relationship-memory fields already persisted in contacts/encounters/circles/events.

## Integration Closure

- Upstream surfaces consumed: `RelationshipMemoryStore`, `PeopleOrganizationViewModel`, `PeopleHomeView`, `PersonDetailView`, `UITestSeeder`, `AppLaunchConfiguration`, and the existing SwiftData contact/encounter/circle/event models.
- New wiring introduced in this slice: a store-backed recall query boundary, a recall-oriented People view-model layer composed into the existing People tab, and seeded recall UI contracts that route result selection into the existing person-detail surface.
- What remains before the milestone is truly usable end-to-end: S04 still must connect the same relationship-memory records to account-backed sync and a meaningful web companion; full milestone usability also still depends on resolving the pre-existing capture UITest regressions outside S03 scope.

## Tasks

- [x] **T01: Add failing recall contract tests and seeded recall scenario** `est:1h`
  - Why: S03 needs executable proof before implementation, and the slice boundary is the recall contract spanning persistence, view-model orchestration, and seeded UI behavior.
  - Files: `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift`, `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
  - Do: Create failing persistence, view-model, and UI tests that assert the S03 demo outcome; add a deterministic UI-test seed scenario with recall-rich contacts/circles/events/notes/tag-interest metadata; keep the tests targeted to S03 and avoid changing runtime behavior yet.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests`
  - Done when: The new S03 test targets exist, encode the required recall assertions, and fail for missing recall implementation rather than fixture/setup mistakes.
- [x] **T02: Implement store-backed contextual recall and match diagnostics** `est:1h`
  - Why: The slice’s core capability is a deterministic local recall contract over persisted relationship-memory data, and it must live at the store boundary instead of inside SwiftUI views.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/Models/Contact.swift`, `AllMyCircles/Features/People/Models/Encounter.swift`, `AllMyCircles/Features/People/Models/Circle.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift`
  - Do: Add typed recall query/result models, additive persisted fields needed for interests/tags if they are missing, deterministic ranking/match-reason generation, and store methods that return recall-ready contact snapshots while preserving recent-order semantics and diagnostic visibility.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests`
  - Done when: The persistence and view-model tests pass with real store data and every roadmap recall dimension maps to an implemented store query path or persisted field used by the tests.
- [x] **T03: Ship the People-tab recall experience on the real app shell** `est:1h`
  - Why: S03 is not complete until users can actually browse recent people and perform contextual recall in the running app using reusable list/detail surfaces.
  - Files: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Do: Wire the recall-oriented view-model state into the existing People tab, preserve the recovery row and recent-people entrypoint, add stable identifiers for query/filter/results/empty state, and route result selection into the existing person-detail surface without duplicating detail rendering.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesTests/PeopleRecallViewModelTests -only-testing:AllMyCirclesTests/RelationshipMemoryRecallPersistenceTests`
  - Done when: The seeded UI flow passes end-to-end, the People tab shows recent people plus contextual recall, empty/no-match behavior is inspectable, and result selection opens the real detail view.
- [x] **T04: Close S03 verification and reconcile slice artifacts/state** `est:45m`
  - Why: The slice needs an honest closeout with targeted green verification, artifact updates, and any planning/requirements state advanced by the completed work.
  - Files: `.gsd/milestones/M001/slices/S03/S03-SUMMARY.md`, `.gsd/STATE.md`, `.gsd/PROJECT.md`, `.gsd/REQUIREMENTS.md`, `.gsd/DECISIONS.md`
  - Do: Run the targeted S03 test command, record proof/results/limitations truthfully in the slice summary, update project and state files to reflect shipped recall behavior, and append any execution-time decisions that materially changed the architecture or proof strategy.
  - Verify: Targeted S03 verification is green and the updated artifacts accurately describe the shipped behavior and any remaining blockers outside S03.
  - Done when: Slice artifacts are updated from real passing verification, requirement status changes are explicit, and a future agent can continue from the written state without re-discovering S03 intent.

## Files Likely Touched

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Models/Contact.swift`
- `AllMyCircles/Features/People/Models/Encounter.swift`
- `AllMyCircles/App/UITestSeeder.swift`
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
- `AllMyCirclesTests/Persistence/RelationshipMemoryRecallPersistenceTests.swift`
- `AllMyCirclesTests/People/PeopleRecallViewModelTests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `.gsd/milestones/M001/slices/S03/S03-SUMMARY.md`