# M001: Core relationship memory foundation

**Vision:** Deliver an iPhone-led, offline-first relationship-memory product with a meaningful web companion so users can capture people they meet, preserve encounter context, organize them into circles, and recall them later without losing valuable connections.

## Success Criteria

- A user can capture a person from a card, badge, or quick add flow on iPhone, attach encounter context, and save a usable contact record even when offline.
- A user can later find that person through contextual recall using dimensions like event, location, notes, circles, interests, tags, company, or recent encounter activity.
- A user can start locally without signup, later connect account-backed sync, and see the same relationship-memory data appear in a meaningful web companion.
- The system makes draft uncertainty and sync attention states visible instead of silently dropping data or overwriting ambiguous state.

## Key Risks / Unknowns

- Offline-first local storage, source-capture assets, and later sync may not assemble cleanly enough for trustworthy continuity.
- Circles and event context may feel secondary or too heavy if the product model and navigation are not proved in a real app flow.
- Cross-surface M001 scope may sprawl unless the web companion is constrained to meaningful continuity rather than parity.
- Capture and review flow friction may undermine the speed required for real-world use.

## Proof Strategy

- Offline-first local storage and later sync continuity → retire in S04 by proving offline-created records and source context survive reconnect and appear in the synced web companion.
- Circles and context-first memory model viability → retire in S02 by proving saved contacts accumulate encounters and appear in circles/event-driven organization flows.
- Cross-surface scope discipline → retire in S04 by proving the web companion is useful on real synchronized data without requiring full product parity.
- Real-world capture flow speed and trust → retire in S01 by proving the iPhone app supports usable card, badge, and quick-add draft-to-save flows with review where needed.

## Verification Classes

- Contract verification: artifact checks, model and API wiring checks, unit/integration tests for persistence and search behaviors
- Integration verification: real iPhone app to backend sync plus real web companion data continuity on synchronized records
- Operational verification: offline capture, reconnect, sync resumption, and visible error/confidence states
- UAT / human verification: scan usability, circles feel, and mobile/web product quality judgments

## Milestone Definition of Done

This milestone is complete only when all are true:

- all slice deliverables are complete
- the iPhone app, backend sync, and web companion are actually wired together
- the real entrypoints for mobile capture, contextual recall, and cross-surface continuity exist and are exercised
- success criteria are re-checked against live behavior, not just artifacts
- final integrated acceptance scenarios pass

## Requirement Coverage

- Covers: R001, R002, R003, R004, R005, R006, R007, R010
- Partially covers: none
- Leaves for later: R008, R009, R011, R012, R013, R014, R015, R016
- Orphan risks: none

## Slices

- [ ] **S01: iPhone capture and offline draft loop** `risk:high` `depends:[]`
  > After this: the iPhone app can create local-first contacts from card, badge, and quick-add flows, preserve source captures and encounter drafts offline, and let the user review before save.
- [ ] **S02: Relationship memory model and circles** `risk:high` `depends:[S01]`
  > After this: saved people appear as contacts with encounter history, event context, and circles that feel like a primary organizing layer in the app.
- [ ] **S03: Contextual recall and recent-people experience** `risk:medium` `depends:[S02]`
  > After this: the user can browse recent people and search their relationship memory by contextual dimensions in the app, with core recall quality proven on real stored data.
- [ ] **S04: Account-backed sync and web companion integration** `risk:high` `depends:[S01,S02,S03]`
  > After this: the user can keep using the app locally, later connect sync, and see synchronized contacts, circles, and context in a meaningful secondary web companion with visible sync state.

## Boundary Map

### S01 → S02

Produces:
- iPhone capture flows for `businessCard`, `eventBadge`, and `quickAdd` source-capture types
- local draft record shape for `ContactDraft`, `EncounterDraft`, and `SourceCaptureDraft`
- save rules invariant: a draft can only finalize when it has a name or enough identifying information plus one qualifying context field
- draft review UI contract exposing extracted fields, confidence indicators, editable values, and finalize/save action
- local persistence surface for drafts, source assets, and finalized records

Consumes:
- nothing (first slice)

### S02 → S03

Produces:
- stable core entities for `Contact`, `Encounter`, `Circle`, `Event`, and `SourceCapture`
- contact detail surface showing encounter history and context accumulation over time
- circle membership model supporting manual grouping plus smart-rule inputs from tags/interests/events
- event association model that supports lightweight but real event context in M001
- app navigation contract where circles and recent people are first-class destinations

Consumes from S01:
- finalized local contact creation from draft review and save flows
- persisted source captures and encounter draft context

### S03 → S04

Produces:
- contextual search/query contract over event, location, notes, interests, circles, tags, company, and recent encounter dimensions
- recent-people home/recent experience backed by real stored records
- free-tier core recall behavior definition separating foundational search from later premium depth
- reusable record-list and detail presentation surfaces that can inform the web companion

Consumes from S02:
- stable contact, encounter, circle, event, and source-capture entities
- app navigation and organizing surfaces

### S01,S02,S03 → S04

Produces:
- account-backed sync contract for local-first records, assets, and sync metadata
- backend persistence model and auth boundary where the product backend/Postgres remains the system of record
- web companion surfaces for synchronized contact management, search continuity, and circle/context visibility
- visible sync status and attention-state UI for drafts, pending sync, and recoverable failures
- integrated mobile-to-backend-to-web continuity proof path

Consumes from S01:
- local capture and draft/finalization flows

Consumes from S02:
- stable relationship-memory entities and organizing model

Consumes from S03:
- contextual recall model, recent-people experience, and shared list/detail expectations
