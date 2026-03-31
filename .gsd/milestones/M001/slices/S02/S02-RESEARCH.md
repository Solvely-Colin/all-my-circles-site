# M001 / S02 — Research

**Date:** 2026-03-11

## Summary

S02 owns **R005 (Circles as a primary organizing layer)** and materially supports **R001, R003, and R004**. The slice has to turn the verified S01 capture output into a real relationship-memory product surface: saved contacts must accumulate context over time, lightweight events must exist as durable objects instead of only freeform strings, and circles must become a first-class navigation and organization layer rather than extra metadata bolted onto the People list.

The current codebase is a strong S01 base but is still structurally too flat for S02. `RelationshipMemoryStore` only persists `Contact`, `Encounter`, and `SourceCapture`; `PeopleHomeView` exposes a single recovery section and a flat saved-people list; `PersonDetailView` only renders the first encounter and first source capture. That means S02 cannot just add UI polish. It needs a real local model expansion for **Circle** and **Event**, a store/API expansion for membership and encounter history, and a navigation update that makes **People / Circles / recent organization** feel intentional without breaking the verified draft-finalize pipeline from S01.

Primary recommendation: keep the existing draft-first save path intact, but expand the finalized data layer with **lightweight SwiftData `@Model` types for `Circle` and `Event` plus explicit relationships from `Contact` and `Encounter`**. Then evolve the app shell so Circles and recent people are first-class destinations, with Person Detail showing accumulated encounter history and circle membership. This keeps S02 aligned with the roadmap, preserves offline-first local trust, and avoids repainting the persistence layer again in S03/S04.

## Recommendation

Take this approach:

1. **Preserve the S01 draft/finalize boundary exactly as the ingestion path.**
   - `CaptureFlowViewModel.startQuickAdd`, `startScanImport`, and `RelationshipMemoryStore.finalizeDraft` are already verified and should remain the only path from draft to saved data.
   - S02 should extend what finalization creates and what post-save organization can edit, not replace the capture pipeline.

2. **Introduce lightweight real models for `Circle` and `Event` now.**
   - Roadmap and PRD both require stable core entities for `Contact`, `Encounter`, `Circle`, `Event`, and `SourceCapture` in this slice.
   - Current `Encounter.eventName: String` is not enough for S02 because it blocks event-driven grouping, event reuse, and later contextual recall.
   - Keep events lightweight in M001 per decision D008: name-first, maybe optional date/location metadata, no heavy event subsystem.

3. **Model circles so manual grouping is explicit and smart grouping inputs are preserved even if rule evaluation stays simple.**
   - R005 and the roadmap require manual grouping plus smart-rule inputs from tags/interests/events.
   - For S02, the lowest-risk path is:
     - explicit manual membership as the durable truth
     - stored rule seeds/metadata for future smart circles
     - optional derived counts/previews in UI, without full-blown rule engine complexity yet

4. **Upgrade People and Detail surfaces around accumulated history, not just one latest row.**
   - `PeopleHomeView` currently shows only the first encounter snippet.
   - `PersonDetailView` currently only renders `contact.encounters.first` and `contact.sourceCaptures.first`.
   - S02 should show multiple encounters, event context over time, and circle membership so the product actually feels like relationship memory.

5. **Change navigation so circles are visible at the top level.**
   - The roadmap explicitly says S02 produces an app navigation contract where circles and recent people are first-class destinations.
   - The current `RootView` only has `Capture` and `People` tabs; that is not enough to prove circles are primary.
   - Best-fit S02 direction: keep Capture, add a top-level Circles destination, and make People explicitly recent/history oriented.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Local offline persistence and relationships | SwiftData models and `RelationshipMemoryStore` | The app is already built on SwiftData; extending the schema is lower risk than introducing a second persistence stack mid-milestone. |
| Draft-to-finalized save orchestration | `CaptureFlowViewModel` + `RelationshipMemoryStore.finalizeDraft` | S01 already verified this path end-to-end; replacing it would reopen capture risk unnecessarily. |
| Basic app shell/navigation | Existing SwiftUI `TabView` + `NavigationStack` in `RootView.swift` | S02 can evolve the shell from a working base instead of inventing a new routing system. |
| Circle visual hierarchy guidance | `DESIGN_DIRECTION.md` + `screens/bento-search-circles-screen.svg` | The repo already defines that circles must feel important and more prominent than tags; follow that instead of inventing a new visual language. |

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative local persistence layer. Today it only includes `ContactDraft`, `EncounterDraft`, `SourceCaptureDraft`, `Contact`, `Encounter`, and `SourceCapture` in the schema. S02 should extend this store rather than creating parallel persistence APIs.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — established orchestration boundary for draft creation, OCR enrichment, validation diagnostics, and finalization. It already refreshes saved contacts from the store, so it is a natural place to expand lightweight saved-data state unless S02 extracts a dedicated People/Circles view model.
- `AllMyCircles/App/RootView.swift` — current shell has only two tabs: Capture and People. This is the clearest sign the app navigation contract is still pre-S02.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — durable recovery surface plus flat people list. Good base to keep, but insufficient for circles-first organization.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — proves contact/encounter/source separation, but only for the first encounter/source item. S02 should evolve this into a real timeline/history view.
- `AllMyCircles/Features/People/Models/Contact.swift` — current finalized person model has identity fields plus `encounters` and `sourceCaptures`. It has no circle memberships, tags/interests seeds, or derived recency helpers yet.
- `AllMyCircles/Features/People/Models/Encounter.swift` — current encounter model stores `eventName` as a string. This is the biggest model limitation for S02.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — existing end-to-end proof depends on stable accessibility identifiers and the People tab remaining a trustworthy post-finalize surface. S02 should extend, not destabilize, these proof paths.

## Constraints

- **S02 must advance the requirements this slice owns/supports:**
  - Owns: **R005**
  - Supports: **R001, R003, R004**
- **Do not break S01’s verified capture contract.** Drafts still must finalize through the shared validator and store boundary.
- **Events must stay light but real** per D008. Avoid building a heavy event-management subsystem.
- **The product remains offline-first.** Circle and event organization must be locally durable with no account dependency.
- **SwiftData schema evolution is now a real concern.** Adding new `@Model` types and relationships will require careful migration-safe changes because the runtime store is disk-backed in Application Support.
- **Circles must feel primary in UX, not just present in the schema.** The roadmap explicitly calls out the risk that circles could feel secondary or too heavy.
- **S03 depends on this slice’s stable entity shape.** If S02 leaves circles/events as ad hoc strings or view-only constructs, S03 search/recall work will inherit avoidable rework.

## Common Pitfalls

- **Keeping event data as freeform strings only** — This makes event-driven organization and later search/filtering brittle. Use a lightweight `Event` model with relationships instead of relying only on `Encounter.eventName`.
- **Adding circles as hidden metadata instead of a destination** — This would technically satisfy part of the model but fail R005 in product terms. Put circles into navigation and give them a clear overview/list/detail flow.
- **Overbuilding smart-circle logic in S02** — The roadmap only requires support for smart-rule inputs in this slice. Full dynamic rule evaluation can stay intentionally modest if manual grouping and rule seeds are real.
- **Breaking stable UI test anchors from S01** — `savedPersonRow_*`, `recoveredDraftRow`, and `personDetailEvent` are already used as proof surfaces. Preserve or migrate them carefully alongside new tests.
- **Expanding the persistence layer without a migration plan** — SwiftData supports custom schema behavior and relationship rules, but model additions/renames can still become a local-store trap. Favor additive changes with explicit naming stability.

## Open Risks

- **Schema migration risk:** S02 is the first slice that likely changes the persisted SwiftData schema materially. Adding `Circle` and `Event` models plus new relationships could break existing on-disk stores if done carelessly.
- **View-model sprawl risk:** `CaptureFlowViewModel` already manages capture, diagnostics, saved contacts, and selection. If S02 piles circle/event/recent-people state into the same object, it may become the wrong long-term boundary.
- **Primary-layer UX risk:** It is easy to technically add circles without making them feel first-class. Navigation, hierarchy, and density choices matter as much as the data model here.
- **Recency definition risk:** The roadmap says circles and recent people become first-class destinations, but the current code has no explicit recent-people policy. S02 needs a stable definition that S03 can reuse rather than inventing a second sort/filter contract later.
- **Smart-rule scope risk:** Tags/interests/events are required as smart grouping inputs, but none of those inputs are yet modeled beyond event/location/notes strings. S02 must choose a disciplined minimal shape instead of leaving this ambiguous.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available |
| SwiftData migration | `charleswiltgen/axiom@axiom-swiftdata-migration` | available |
| XcodeGen | `zyuapp/agent-skills@xcodegen-cli` | available |

Notes:
- Installed-relevant skill already present: `swiftui`.
- Promising non-installed skills discovered via `npx skills find`:
  - `npx skills add dpearson2699/swift-ios-skills@swiftdata`
  - `npx skills add charleswiltgen/axiom@axiom-swiftdata-migration`
  - `npx skills add zyuapp/agent-skills@xcodegen-cli`
- These are directly relevant to S02 because the slice depends on SwiftUI shell evolution, SwiftData schema growth, and the existing XcodeGen-managed project layout.

## SwiftData / dependency notes

Using Apple SwiftData docs for the current stack confirms a few important constraints for S02:

- `@Attribute(.unique)` is the right existing pattern for stable identity keys and should continue for new durable models where identity must remain unique.
- `@Relationship(deleteRule:)` should be chosen intentionally. Current code already uses `.cascade` from `Contact` to `Encounter` and `SourceCapture`; S02 should decide whether circle memberships/event references should cascade or nullify based on whether deleting a circle/event should delete contacts (almost certainly no).
- SwiftData supports additive schema/model expansion, but renames and relationship changes need care. S02 should prefer additive models/fields over rewriting existing persisted property names unless there is a compelling reason.

## Research findings by requirement

### R005 — Circles as a primary organizing layer (owned by S02)

What the slice must prove:
- circles exist as durable local objects
- users can see them as a first-class destination
- contacts can belong to circles in a way that is visible and editable
- the system preserves both manual grouping and seeds for smart grouping

Implications from current code:
- there is no `Circle` model yet
- there is no circle membership relationship on `Contact`
- there is no navigation slot for circles
- there are no tests or accessibility surfaces for circle organization yet

Recommended implementation boundary:
- `Circle` model with fields like name, kind/manual-vs-smart, optional description, optional rule seed metadata, createdAt/updatedAt
- explicit membership relationship between `Contact` and `Circle`
- UI surfaces: circles list, circle detail showing members, membership display on person detail
- initial smart support can be stored criteria metadata without requiring full reactive rule engine complexity in S02

### R003 — Context-first relationship memory model (supported by S02)

S01 validated the separation of `Contact`, `Encounter`, and `SourceCapture`, but S02 is where the rest of the v1 object model becomes real.

Current gap:
- `Circle` and `Event` do not yet exist as durable entities even though the PRD and roadmap say they are part of the core model.

Required direction:
- preserve encounter-first history
- avoid flattening circles/tags/interests/events into only text blobs on contact
- keep event as a lightweight object linked to encounters, not a heavyweight subsystem

### R004 — Contextual recall and search (supported by S02, owned later by S03)

S02 does not need to ship full search, but it does need to avoid blocking it.

Current search-readiness gaps:
- no event entity
- no circles relation
- no tags/interests representation
- no recent-encounter helpers or store queries beyond simple `fetchContacts()` sorted by creation time

S02 should leave behind:
- stable event references from encounters
- stable circle membership from contacts
- enough metadata fields that S03 can query by event/circle/company/notes/recency without another schema redesign

### R001 — Mobile relationship capture loop (supported by S02)

S01 already validated capture. S02 supports it by ensuring finalized records become more useful after save.

The main S02 obligation for R001:
- saved people should no longer feel like dead-end rows; they should lead into richer detail/history/circle organization flows.

## Most relevant repo evidence

- `PRODUCT_PRD.md` — defines the v1 primary model as `Contact`, `Encounter`, `Circle`, `Event`, `Source Capture`; says circles are manual/smart and driven by tags/interests/events; says default UX should make circles feel primary and tags should remain lower-level building blocks.
- `DESIGN_DIRECTION.md` — explicitly says “make circles feel important” and “make tags feel quieter than circles,” reinforcing that S02 is a product-hierarchy slice, not just persistence work.
- `screens/bento-search-circles-screen.svg` — shows the intended product language: circles as large prominent cards, different circle types called out, and search results visually linked back to circles.
- `.gsd/milestones/M001/M001-ROADMAP.md` — S02 deliverables are stable `Contact`, `Encounter`, `Circle`, `Event`, `SourceCapture` entities; circle membership model supporting manual grouping plus smart-rule inputs from tags/interests/events; lightweight but real event association model; and app navigation where circles and recent people are first-class destinations.
- `.gsd/milestones/M001/slices/S01/S01-SUMMARY.md` — warns S02 to consume and extend the verified local entities and People flow instead of replacing the storage boundary.
- `.gsd/PROJECT.md` — states web companion, backend sync, circles, and contextual recall are not implemented yet, so S02 is the first slice where the app has to feel like more than capture + flat people list.

## Suggested execution guardrails for the upcoming plan

- Prefer **additive schema changes** over refactors that rename or repurpose existing persisted fields.
- Keep **S01 capture verification intact** and add S02-specific tests rather than rewriting old proof.
- Add **unit tests for circle/event persistence and membership queries** before or alongside implementation.
- Add **UI tests for circles-first navigation and multi-encounter detail visibility** so the slice proves product shape, not just models.
- If a new people/circles domain layer is introduced, keep capture orchestration separate so the codebase does not collapse into one giant observable object.

## Sources

- S02 ownership, deliverables, and navigation/model expectations (source: local repo `.gsd/milestones/M001/M001-ROADMAP.md`)
- Requirement ownership/support mapping for R005, R003, R004, and R001 (source: local repo `.gsd/REQUIREMENTS.md`)
- Existing validated S01 boundary and forward-intelligence constraints (source: local repo `.gsd/milestones/M001/slices/S01/S01-SUMMARY.md`)
- Product object model and circles behavior expectations (source: local repo `PRODUCT_PRD.md`)
- UI hierarchy guidance that circles must feel important and tags quieter (source: local repo `DESIGN_DIRECTION.md`)
- Visual intent for circles/search prominence (source: local repo `screens/bento-search-circles-screen.svg`)
- Current persistence and model constraints (source: local repo `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/Models/Contact.swift`, `AllMyCircles/Features/People/Models/Encounter.swift`)
- Current navigation and people/detail surfaces (source: local repo `AllMyCircles/App/RootView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- SwiftData model attribute/relationship behavior and additive schema considerations (source: Apple SwiftData docs via Context7 `/websites/developer_apple_swiftdata`)
- Skill discovery results for SwiftData and XcodeGen (source: `npx skills find "SwiftData"`, `npx skills find "XcodeGen"`)
