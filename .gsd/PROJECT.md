# Project

## What This Is

All My Circles is a mobile-first relationship-memory product for people who meet others in the real world and do not want to lose the context that makes those connections valuable. It combines fast real-world capture, context-preserving organization, later recall, and cross-surface continuity without collapsing into a generic contact manager or a CRM sync shell.

## Core Value

Help users capture people they meet, preserve why those relationships matter, organize them into meaningful circles and contextual groupings, and reliably recall or act on those relationships later even when connectivity, data quality, or external systems are imperfect.

## Current State

M001 and M002 are complete, and M003 now has both S01 and S02 closed. The repository contains a real SwiftUI iPhone app and a meaningful secondary web companion with a productionized continuity path, authoritative entitlement diagnostics, and a truthful all-contacts workspace seam. Users can still start locally, capture or recover drafts, preserve encounter context, organize people into circles, browse recent people, and run contextual recall — and the web companion now also operates over synchronized all-contact workspace data with real search, circle/event filters, sorting, pagination, organization summaries, and selected-person timeline/context panels from one request-scoped loader.

The touched mobile and web surfaces still share a Bento-guided premium shell, and the product now has two durable M003 foundations in place: `RelationshipMemoryStore` recomputes and enforces entitlement usage from persisted contacts, while the workspace path no longer falls back to `recentPeople` or `Bearer userId` auth. Hosted sync payloads now carry workspace-grade organization, membership, encounter, and source-capture context; the backend schema exposes workspace projection views; and the web companion renders people/circles route state plus selected-person continuity on the runnable Node surface. The milestone-close proof surface remains wrapper-first: `scripts/verify-s01-live-continuity.sh`, `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, `scripts/verify-m003-s01-entitlement-contract.sh`, and `scripts/verify-m003-s02-workspace.sh` run real named phases and reject zero-test false greens. The next roadmap focus is M003/S03: premium bulk edit, stable row selection actions, and curated CSV export on top of the new workspace contract.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, draft-before-commit review when confidence is imperfect, encounter history as a first-class model, circles as a primary organizing layer, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail state, and a store-backed contextual recall plus repeat-encounter matching boundary in `RelationshipMemoryStore`. Sync and web continuity sit behind explicit runtime-selectable hosted adapters while preserving deterministic local/test seams. Imported-source entrypoints normalize into shared provenance/confidence/diagnostic models before entering the same draft-first pipeline.

M003 extends those patterns in two important ways. First, entitlement truth remains backend-authenticated and request-scoped across mobile and web. Second, the desktop workspace now has one authoritative all-contacts query/read-model: live reads require the continuity session seam, synchronized contacts carry workspace-grade context, `RelationshipMemoryStore.fetchWorkspace(query:)` owns query/pagination/selection/timeline truth, and `getCompanionWorkspaceData()` projects that same truth into the people and circles routes without route-local data drift.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual recall, and baseline account-backed sync with a meaningful secondary web companion.
- [x] M002: Productionization, capture intelligence, and memory quality — Wire the real hosted continuity path on the shipped seam, add additional ingestion sources, ship conservative repeat-encounter review, apply the Bento refresh to touched mobile/web surfaces, and close on truthful assembled proof.
- [ ] M003: Workspace workflows and monetization — Expand the web workspace, introduce bulk operations/export/follow-up workflows, and establish billing plus entitlement enforcement.
- [ ] M004: CRM integration and conflict-aware operations — Deliver paid HubSpot integration, field mapping, bidirectional sync, and explicit conflict-resolution workflows without surrendering system-of-record ownership.
- [ ] M005: Team collaboration and event operations — Extend the product into shared/team workflows, stronger event intelligence, and larger-network operating surfaces.
- [ ] M006: Intelligence and scale expansion — Add later-stage AI enrichment, analytics, and broader maturity work once the core product, monetization, and collaboration layers are proven.
