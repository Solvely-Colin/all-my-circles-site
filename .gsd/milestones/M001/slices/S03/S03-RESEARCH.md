# M001/S03 — Research

**Date:** 2026-03-11

## Summary

S03 owns **R004 — Contextual recall and search** and directly supports **R005 — circles as a primary organizing layer** plus **R007 — meaningful web companion for M001**. The existing codebase already has the right local seams for this slice: `RelationshipMemoryStore` owns persisted contacts/encounters/circles/events and exposes deterministic query methods, while `PeopleOrganizationViewModel` already hydrates recent people, circle summaries, and detail snapshots for the People/Circles tabs. S03 should extend those seams rather than invent a second search subsystem in views or inside `CaptureFlowViewModel`.

The main product gap is not raw data modeling anymore — S02 already persists the contextual dimensions S03 needs. The gap is **recall orchestration and presentation**: there is no search/query contract over event, location, notes, interests, circles, tags, company, or recency yet; recent people is just a static list of the latest contacts; and the app still carries pre-existing UI-test instability in `CaptureReviewFlowUITests`. The slice should therefore focus on a store-backed search contract, one recall-oriented view-model boundary built on top of `PeopleOrganizationViewModel`/`RelationshipMemoryStore`, and explicit verification that search results are correct on real stored data.

## Recommendation

Implement S03 as a **store-backed contextual recall layer** with three pieces:

1. **A typed recall query contract** at the persistence boundary, centered on the dimensions promised in S03/S04 handoff: event, location, notes, interests, circles, tags, company, and recent encounters.
2. **A dedicated recall-oriented view-model surface** that composes recent people, active search state, filters/facets, and result snapshots from the store rather than building ad hoc filtering in SwiftUI views.
3. **Reusable list/detail UI surfaces** that keep result rows and detail navigation aligned with People/Circles today and reusable by the later web companion in S04.

Do not hand-roll search separately in each screen. Extend `RelationshipMemoryStore` with deterministic query methods and keep `PeopleOrganizationViewModel` either as the base organization source or split out a sibling recall view model that depends on the store. This keeps S03 local-first, testable, and aligned with S04’s need for a reusable record-list/detail contract.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Local persistence and query boundary | `RelationshipMemoryStore` | It already owns SwiftData access, recent ordering, memberships, encounter recording, and event linkage; S03 should add recall queries here instead of duplicating fetch logic in views. |
| Recent people / detail-ready person snapshots | `PeopleOrganizationViewModel` | It already computes recent summaries and person-detail snapshots and is the cleanest place to layer recall result snapshots without polluting capture orchestration. |
| UI-test seeded recall fixtures | `UITestSeeder` + `AppLaunchConfiguration` + `UITestSupport` | Deterministic seeded local data already exists for S02-style organization flows; S03 should reuse or extend that path for recall/search proof instead of inventing manual fixture plumbing. |
| SwiftUI app structure | Existing SwiftUI + SwiftData app shell | The project already follows an app-first local model with `@Observable` view models and store-backed persistence. Reuse that structure instead of introducing external search/indexing infrastructure in M001. |

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative local persistence boundary. Already exposes `fetchRecentContacts(limit:)`, `fetchMembers(in:)`, `fetchCircleSummaries()`, `fetchContact(id:)`, `recordEncounter(...)`, `linkMostRecentEncounter(...)`, and membership mutation. S03 should add contextual recall queries here.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — current read-model boundary for recent people, circles, and person-detail snapshots. This is the established seam to extend or compose from for search results.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current People surface mixes draft recovery with recent people. S03 must preserve recovery while adding recall UI without burying saved people.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders identity, circle memberships, encounter history, linked event labels, and source-capture context. This should stay the destination view for recall results.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` / `CircleDetailView.swift` — circles are already first-class, so S03 search should treat circle membership as a first-class recall dimension rather than secondary metadata.
- `AllMyCircles/App/RootView.swift` — app shell currently exposes Capture, People, and Circles as top-level tabs. S03 should fit inside this shell, likely by upgrading People into recent + recall instead of adding a fourth top-level surface unless user value clearly demands it.
- `AllMyCircles/App/AllMyCirclesApp.swift` and `AllMyCircles/App/UITestSeeder.swift` — current UI-test launch seeding path uses in-memory persistence during UI tests and seeds organization data before view-model creation. S03 proof should reuse this pattern.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — demonstrates the current test style for asserting ordered recent people, circle summaries, member queries, and detail-ready encounter history from real store data.
- `AllMyCirclesTests/Persistence/RelationshipMemoryModelPersistenceTests.swift` — demonstrates the persistence-contract style for proving circle membership, event linkage, and recent ordering on the real store.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — authoritative UI contract for seeded People/Circles/history anchors. S03 UI tests should follow this style with stable identifiers for recall query input, active filter state, and results.

## Constraints

- **S03 must deliver R004 from real stored data, not mocked filtering.** The roadmap explicitly requires contextual search/query behavior over event, location, notes, interests, circles, tags, company, and recent encounter dimensions.
- **Local-first remains non-negotiable.** Search/recall must work entirely against local SwiftData state without requiring account-backed sync or network access.
- **Search cannot be paywalled away.** D004 fixes core everyday contextual search as free-tier behavior, so the slice should define a foundational recall baseline rather than a crippled teaser.
- **The context-first model must remain intact.** Queries must preserve the distinction between contact identity and encounter context instead of flattening everything into one string blob.
- **Circles must stay primary.** R005 is already validated at the organization level; S03 recall should reinforce circles as a major recall/filter path, not reduce them to hidden tags.
- **S04 depends on reusable list/detail surfaces.** S03 output explicitly needs reusable record-list and detail presentation surfaces that can inform the web companion.
- **There is ongoing UI-suite fragility.** S02 summary notes full-scheme failures in `CaptureReviewFlowUITests`; S03 verification should expect targeted green first and avoid regressing the existing capture loop further.

## Common Pitfalls

- **Putting search logic directly in SwiftUI views** — avoid view-local filtering over already-fetched arrays. That will drift from persisted truth, weaken testability, and make S04 reuse harder.
- **Treating recency as only `createdAt` order** — the store already has `mostRecentEncounterAt`-based ordering. S03 recent/recall ranking should stay encounter-aware.
- **Flattening search into one free-text field without typed facets** — S03’s contract is explicitly dimensional. Even if the UI starts with one search box, the underlying query model should preserve which dimension matched.
- **Ignoring future dimensions not fully modeled yet** — the roadmap names interests and tags, but S02’s durable schema currently gives strong support for event/location/notes/circles/company/recency and only indirect smart-rule metadata. S03 must either introduce minimal contact/encounter fields for interests/tags or clearly constrain the M001 recall baseline around currently persisted dimensions plus additive minimal schema changes.
- **Breaking the People recovery entrypoint** — `PeopleHomeView` still carries the unfinished-draft recovery row from S01. S03 must preserve this durable continuity surface while adding search UI.
- **Relying on fragile seeded UI state without store verification** — the app has already seen seed hydration issues. Pair UI search tests with persistence/view-model tests so failures localize cleanly.

## Open Risks

- **Schema gap for interests/tags:** S02 established circles/events and organization state, but the currently visible models/query surfaces do not yet show dedicated persisted interests/tags fields. S03 may need additive model work before it can truthfully claim those recall dimensions.
- **Result quality/ordering ambiguity:** there is no ranking contract yet beyond recent ordering. S03 needs a deterministic policy for mixed-match recall results so tests can prove “core recall quality.”
- **Search UX crowding in People tab:** People already holds recovery plus recent people. Adding recall, recent-people emphasis, and maybe filters risks a crowded first surface unless carefully organized.
- **UI test instability from existing suite debt:** seeded app-state and post-capture selectors are already brittle in `CaptureReviewFlowUITests`; S03 should isolate its verification with targeted tests and stable identifiers.
- **Potential duplication between organization and recall view models:** if S03 creates a new recall model without clear ownership, recent people/detail state may diverge from `PeopleOrganizationViewModel`.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available in system prompt |
| SwiftData | `twostraws/swiftdata-agent-skill@swiftdata-pro` | available via `npx skills find "SwiftData"` |
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available via `npx skills find "SwiftData"` |
| Xcode UI testing | `charleswiltgen/axiom@axiom-ui-testing` | available via `npx skills find "Xcode UI testing"` |
| Xcode build/CLI workflow | `pzep1/xcode-build-skill@xcode-build` | available via `npx skills find "Xcode"` |

## Sources

- S03 ownership and handoff contract from the M001 roadmap: S03 must produce contextual search/query over event, location, notes, interests, circles, tags, company, and recent encounter dimensions, plus recent-people experience and reusable list/detail surfaces (source: preloaded `.gsd/milestones/M001/M001-ROADMAP.md`)
- Requirement ownership: S03 is the primary owner of R004 and a supporting slice for R005 and R007 (source: preloaded `.gsd/REQUIREMENTS.md`)
- Established organization/query seam and slice-forward guidance: build recall/search on top of `PeopleOrganizationViewModel` and stable store query surfaces instead of bypassing them in views (source: preloaded `.gsd/milestones/M001/slices/S02/S02-SUMMARY.md`)
- Local persistence/query capabilities and constraints observed in `RelationshipMemoryStore.swift` (source: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- Current organization read-model behavior observed in `PeopleOrganizationViewModel.swift` (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- Current People/Circles/detail UI structure and stable identifiers observed in `PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, and `CircleDetailView.swift` (source: project files)
- UI-test seed path and in-memory UI-test launch model observed in `AllMyCirclesApp.swift`, `UITestSeeder.swift`, and `AppLaunchConfiguration.swift` (source: project files)
- Existing proof style for persistence, organization view-model, and seeded UI anchors observed in `RelationshipMemoryModelPersistenceTests.swift`, `PeopleOrganizationViewModelTests.swift`, and `CirclesAndHistoryUITests.swift` (source: test files)
