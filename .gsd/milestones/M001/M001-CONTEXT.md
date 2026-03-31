# M001: Core relationship memory foundation — Context

**Gathered:** 2026-03-11
**Status:** Ready for planning

## Project Description

M001 establishes All My Circles as an iPhone-led relationship-memory product with a meaningful secondary web companion. The milestone must prove the core loop: capture someone from the real world, preserve encounter context, organize that person into circles and event context, recall them later through contextual search, and keep working when connectivity is unreliable. Local-first use is required, but the milestone must also include a real baseline path for account-backed sync so the product is launchable rather than a single-device toy.

## Why This Milestone

This milestone proves the product's core promise in the smallest complete form that still feels real: users can avoid losing valuable connections. It must validate the hardest product truths early — that offline-first capture is workable, that circles and encounter context improve recall, and that users can trust the product to keep data safe locally first and synchronize later.

## User-Visible Outcome

### When this milestone is complete, the user can:

- capture a new person on iPhone from a card, badge, or quick add flow, review the draft if needed, save it with encounter context, and find that person later by contextual search
- continue using the app offline, see their recent people and circles, then sign in or connect an account-backed sync path that also exposes their data in a web companion

### Entry point / environment

- Entry point: iPhone app as the primary product surface, with a secondary web companion for management and continuity
- Environment: mobile app, browser, backend services, and production-like sync flows
- Live dependencies involved: local device storage, backend database and auth, sync transport, uploaded source-capture assets

## Completion Class

- Contract complete means: the contact/encounter/circle/event/source-capture model, offline persistence, search behavior, and sync/account surfaces are implemented and verifiable through artifacts and behavior
- Integration complete means: the iPhone app, backend persistence/auth, sync, and web companion operate together on real data rather than mocked-only flows
- Operational complete means: offline capture survives reconnect, sync resumes safely, and the user can see when drafts or sync states need attention

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- a user can capture a person on iPhone while offline, save encounter context locally, reconnect later, and see the same record persist through sync
- a user can search by contextual dimensions such as event, location, note, or circle and retrieve the expected person record from real stored data
- a user can open the secondary web companion and see synchronized relationship-memory data that reflects the iPhone-led product rather than an unrelated admin shell

## Risks and Unknowns

- Offline-first data architecture across local storage, media assets, and later sync is easy to get subtly wrong — if this is weak, the product's defining promise fails
- Real-world capture quality and confidence handling may introduce friction — if draft review is too noisy or unclear, capture speed drops below useful levels
- Circles and event context must feel primary without making the data model or UI heavy — this is central to differentiation and may affect navigation and search design
- The cross-surface story can bloat M001 — web scope must be meaningful without stealing focus from the iPhone core loop

## Existing Codebase / Prior Art

- `PRODUCT_PRD.md` — primary product contract and scope source for this milestone
- `DESIGN_DIRECTION.md` — visual-system and product-aesthetic guidance for premium, restrained UI direction
- `prototype/index.html` — concept-level marketing/prototype artifact showing product framing and cross-surface narrative
- `screens/` — concept screens for home, scan review, search/circles, paywall, contact memory, and web dashboard

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions — it is an append-only register; read it during planning, append to it during execution.

## Relevant Requirements

- R001 — establish the iPhone-led relationship capture loop
- R002 — prove offline-first continuity and later sync
- R003 — establish the context-first core object model
- R004 — prove contextual recall and search
- R005 — make circles a primary organizing layer
- R006 — deliver baseline account-backed sync without blocking local use
- R007 — include a meaningful but secondary web companion
- R010 — make confidence and sync failure states visible

## Scope

### In Scope

- iPhone-first capture for business cards, badges, and quick add
- local-first drafts, contacts, encounters, circles, events, and source-capture persistence
- contextual search and recent-people recall flows
- circles as a primary organizing experience
- baseline account creation/sign-in and sync to backend
- meaningful web companion for synchronized contact management and continuity
- visible draft confidence and sync-state feedback

### Out of Scope / Non-Goals

- HubSpot sync and conflict resolution
- follow-up reminders as a mature product workflow
- LinkedIn URL import, phone contact import, and email signature capture
- team sharing, analytics, and large-event operator workflows
- broad AI enrichment beyond core extraction and draft review support

## Technical Constraints

- The product must remain local-first: account creation cannot gate first useful capture
- M001 should stay iPhone-led even though a web companion exists
- Search quality must be good enough to support real contextual recall in the free tier
- The data model must preserve encounter history and avoid flattening everything into plain contacts
- Merge behavior should remain conservative and reversible in early versions

## Integration Points

- iPhone local persistence layer — stores drafts, contacts, encounters, circles, events, and source-capture assets offline
- backend auth and database — provides account-backed sync and durable system of record
- media/upload pipeline — stores source capture assets and connects them to local and synced records
- web companion — reads synchronized relationship-memory data for desktop continuity
- monitoring/diagnostics surface — exposes sync and confidence issues without silent failure

## Open Questions

- Which local persistence approach best balances offline robustness, asset storage, and later sync conflict handling — likely SwiftData/Core Data plus explicit sync metadata, but needs technical confirmation during planning
- How much of draft review belongs in M001 versus M002 if extraction quality proves noisy — current expectation is baseline review in M001, smarter confidence handling in M002
- What exact minimum makes the web companion meaningful without turning M001 into a dual-primary-surface milestone — likely read/manage/search continuity rather than full parity
