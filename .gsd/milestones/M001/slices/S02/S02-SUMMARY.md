---
id: S02
parent: M001
milestone: M001
provides:
  - Durable local circles and lightweight events wired into saved contacts and encounters, with recent-people and circles organization surfaces in the iPhone app
requires:
  - slice: S01
    provides: Finalized local contact creation, persisted draft/source data, and the draft-first capture/finalize boundary
affects:
  - S03
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - AllMyCircles/Features/People/Views/CirclesHomeView.swift
  - AllMyCircles/Features/People/Views/CircleDetailView.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/App/UITestSeeder.swift
  - AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift
  - AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift
  - AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift
  - AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift
key_decisions:
  - Use a dedicated PeopleOrganizationViewModel boundary for recent people, circles, members, and detail snapshots instead of extending CaptureFlowViewModel into the long-term organization owner
  - Persist manual circle membership through one store mutation path (`setMembership`) and refresh a shared organization snapshot across People and Circles flows
  - Run the app in in-memory store mode for UI tests so seeded circles/history state hydrates deterministically in the launched app
patterns_established:
  - Relationship-memory organization reads through store-backed snapshots and summaries rather than view-local assembly
  - Person detail renders accumulated encounter timeline and circle memberships from a stable snapshot contract with deterministic accessibility identifiers
  - Fixture-backed capture tests can supply an explicit fixture directory instead of relying on bundle/resource lookup heuristics alone
observability_surfaces:
  - RelationshipMemoryStore fetchRecentContacts, fetchCircleSummaries, fetchMembers, fetchContact, recordEncounter, linkMostRecentEncounter, and setMembership
  - Stable UI identifiers for circles summary count, circle rows, member rows, recent person rows, encounter history rows, and membership values/toggles
  - UITestSeeder circlesAndHistory scenario and app launch configuration flags for deterministic seeded organization state
  - FixtureTextExtractionService fixture path resolution plus capture-flow tests that fail explicitly with fixtureMissing when assets are not reachable
  - Known open UI diagnostics: CaptureReviewFlowUITests still fail to observe the saved-person and recovered-draft anchors in the current app shell
 drill_down_paths:
  - .gsd/milestones/M001/slices/S02/tasks/T01-SUMMARY.md
  - .gsd/milestones/M001/slices/S02/tasks/T02-SUMMARY.md
  - .gsd/milestones/M001/slices/S02/tasks/T03-SUMMARY.md
  - .gsd/milestones/M001/slices/S02/tasks/T04-SUMMARY.md
 duration: 1 day
verification_result: partial
completed_at: 2026-03-11
---

# S02: Relationship memory model and circles

**Shipped the local relationship-memory organization layer with circles, events, recent people, and encounter history, but slice-close verification still carries two pre-existing CaptureReviewFlow UI failures outside the S02 organization flow.**

## What Happened

S02 turned the S01 saved-contact output into a real organization model. The local SwiftData schema now includes durable `Circle` and lightweight `Event` records alongside saved `Contact`, `Encounter`, and `SourceCapture` entities. `RelationshipMemoryStore` now persists circle membership, event linkage, additive encounter history, recent-contact ordering, circle summaries, and member queries without breaking the draft-first finalize boundary inherited from S01.

On top of that persistence layer, the app now has a dedicated `PeopleOrganizationViewModel` that owns recent-people summaries, circle summaries, member lists, and detail-ready snapshots. The app shell promotes Circles to a first-class tab alongside Capture and People. The People surface now focuses on recent people, the Circles surface provides list/detail/member flows, and person detail shows accumulated encounter history, linked event context, source context, and manual circle membership editing.

During closeout, I fixed the carried T03/T04 blocker in the UI seed path by making UI tests run against an in-memory store and seeding circles/history before the shared organization state is read. I also tightened the fixture-backed extraction tests so they resolve the repository fixture directory deterministically during unit tests instead of depending on bundle layout alone.

The slice behavior itself is now proven by targeted S02 persistence, organization, and UI tests. The remaining failures are not in the S02 circles/history flow: the full scheme still fails in `CaptureReviewFlowUITests` because the existing S01 UI test selectors for saved-person/recovered-draft rows do not match the current app behavior in those tests.

## Verification

Passed:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests` for the S02 UI target itself now runs the circles/history proof green; CaptureReviewFlow remains the blocker in full-suite verification
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests`

Still failing:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.testQuickAddReviewBlocksFinalizeUntilRequirementsPass`

Those failures are outside the S02 circles/history proof path and are currently blocking a full green scheme close.

## Requirements Advanced

- R004 — S02 now supplies the real recent-people and organization/query surfaces that S03 can reuse for broader contextual recall
- R005 — circles are now a first-class app destination with persisted membership, circle summaries, member flows, and detail visibility instead of hidden metadata

## Requirements Validated

- R005 — validated by passing persistence tests, passing organization view-model tests, and passing `CirclesAndHistoryUITests` over the real app shell and local store-backed circles/history flows

## New Requirements Surfaced

- none

## Requirements Invalidated or Re-scoped

- none

## Deviations

- UI tests now boot the app with an in-memory store in UI-test mode so seeded organization scenarios hydrate deterministically instead of relying on disk-backed seeding timing
- Fixture-backed capture unit tests now inject the fixture directory explicitly from test code because bundle/resource lookup was not reliable enough across xcodebuild test environments

## Known Limitations

- Full-scheme verification is not green because `CaptureReviewFlowUITests` still fail on existing saved-person and relaunch-recovery UI expectations
- Contact-circle membership is still represented through persisted contact-side circle IDs rather than a SwiftData many-to-many relationship because the direct relationship approach hit macro/circular-reference issues earlier in the slice
- Capture UI tests currently rely on older saved-person/recovery selectors that need reconciliation with the current People/recovery shell

## Follow-ups

- Reconcile `CaptureReviewFlowUITests` selectors and/or app-shell accessibility so the saved-person and recovered-draft anchors match the current post-S02 runtime behavior
- In S03, build recall/search behavior on top of `PeopleOrganizationViewModel` and the stable store query surfaces instead of bypassing them in views
- Revisit a stronger long-term membership persistence model if SwiftData relationship ergonomics improve or a join-model becomes worthwhile

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added circle/event persistence, recent-contact ordering, member queries, encounter recording/linkage, and explicit membership mutation
- `AllMyCircles/Features/People/Models/Contact.swift` — added persisted circle membership identifiers and recency helpers
- `AllMyCircles/Features/People/Models/Encounter.swift` — added lightweight event linkage on encounters
- `AllMyCircles/Features/People/Models/Circle.swift` — added durable circle entity with persisted smart-rule seed metadata
- `AllMyCircles/Features/People/Models/Event.swift` — added lightweight durable event entity
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — added organization snapshots, circle summaries, members, and detail-ready history state
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — changed People into a recent-people and recovery surface backed by organization state
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — added encounter timeline, linked event visibility, source context, and circle membership editing UI
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — added top-level circles list/detail navigation and summary diagnostics
- `AllMyCircles/Features/People/Views/CircleDetailView.swift` — added member list and live circle detail state from the shared organization model
- `AllMyCircles/App/RootView.swift` — promoted Circles to a top-level tab and shared one organization view model across People/Circles
- `AllMyCircles/App/AllMyCirclesApp.swift` — seeds UI-test scenarios before view-model creation and uses in-memory persistence for UI-test mode
- `AllMyCircles/App/UITestSeeder.swift` — seeds the deterministic circles/history scenario for UI verification
- `AllMyCircles/Features/Capture/Services/FixtureTextExtractionService.swift` — improved fixture path resolution for test/runtime environments
- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — proves circle/event persistence, membership, recents, and event linkage
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — proves recent people, circle summaries, members, and detail-ready history snapshots
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — now injects the repository fixture directory so fixture-backed extraction tests are deterministic
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — proves circles tab, circle detail, recent people, and person history with stable identifiers

## Forward Intelligence

### What the next slice should know
- The real reusable seam for S03 is `PeopleOrganizationViewModel` plus the store query methods behind it; extending recall on that boundary will be cheaper and less fragile than pushing more logic into views or `CaptureFlowViewModel`
- UI-test seeding only became reliable once the app used an in-memory store in UI-test mode and seeded before creating the capture view model
- Fixture-backed extraction is sensitive to where xcodebuild runs from; explicit fixture-directory injection in tests is more trustworthy than guessing bundle layout

### What's fragile
- `CaptureReviewFlowUITests` — they still assume selectors/flows that do not line up with the current app shell, so full-scheme verification remains red even though S02 organization proofs are green
- Contact-to-circle membership storage via `circleIDs` — it works for current slice needs, but it is a thinner persistence model than a true join relationship and deserves scrutiny if S03/S04 need richer membership semantics

### Authoritative diagnostics
- `RelationshipMemoryStore` query/mutation APIs — these are the most trustworthy source for persisted organization state because both tests and UI snapshots now flow through them
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — this is the authoritative UI contract for the shipped S02 circles/history behavior
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — this is the authoritative blocker for why full-scheme verification is still not green

### What assumptions changed
- The original assumption that disk-backed UI-test seeding would hydrate the launched app cleanly — in practice it was race-prone enough that in-memory UI-test persistence was the safer deterministic path
- The original assumption that fixture resources would be discoverable through bundles alone — in practice targeted xcodebuild test runs needed explicit repository-relative fixture resolution or direct test injection
