# Project

## What This Is

All My Circles is a mobile-first relationship-memory product for people who meet others in the real world and do not want to lose the context that makes those connections valuable. It combines fast real-world capture, context-preserving organization, later recall, and cross-surface continuity without collapsing into a generic contact manager or a CRM sync shell.

## Core Value

Help users capture people they meet, preserve why those relationships matter, organize them into meaningful circles and contextual groupings, and reliably recall or act on those relationships later even when connectivity, data quality, or external systems are imperfect.

## Current State

M001 and M002 are complete, and M003 is now underway with S01 closed. The repository now contains a real SwiftUI iPhone app and a meaningful secondary web companion with a productionized continuity path on the shipped contact/source-capture seam. Users can still start locally, capture or recover drafts, preserve encounter context, organize people into circles, browse recent people, and run contextual recall — and M003/S01 now adds a backend-authenticated entitlement snapshot contract, authoritative 20-contact free-tier enforcement at the finalize/save boundary, and matched plan/usage/attention diagnostics on both iOS and web while preserving browse/search/detail access for existing data.

The touched mobile and web surfaces still share a Bento-guided premium shell, but the product now also has a durable monetization seam: `RelationshipMemoryStore` recomputes and enforces entitlement usage from persisted contacts, iOS exposes a sync-style entitlement status surface, and the web companion renders request-scoped plan panels, blocked-create messaging, and premium gate copy from the same normalized snapshot. The milestone-close proof surface remains wrapper-first: `scripts/verify-s01-live-continuity.sh`, `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, and now `scripts/verify-m003-s01-entitlement-contract.sh` run real named phases and reject false-green `Executed 0 tests` runs. The next roadmap focus is M003/S02: all-contacts workspace queries, search, and timeline depth on top of the new entitlement boundary.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, draft-before-commit review when confidence is imperfect, encounter history as a first-class model, circles as a primary organizing layer, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail state, and a store-backed contextual recall plus repeat-encounter matching boundary in `RelationshipMemoryStore`. Sync and web continuity now sit behind explicit runtime-selectable hosted adapters while preserving deterministic local/test seams. Imported-source entrypoints normalize into shared provenance/confidence/diagnostic models before entering the same draft-first pipeline, and final milestone proof is wrapper-first: phase-based scripts verify executed mobile UI flows, web continuity contracts, and hosted regression without trusting raw selector folklore.

The product remains iPhone-led, with the web companion now operating as a calmer management and continuity surface rather than bare scaffolding. Shared Bento styling seams exist on both SwiftUI and web, so later milestones can extend the same product language instead of restyling each new screen independently.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual recall, and baseline account-backed sync with a meaningful secondary web companion.
- [x] M002: Productionization, capture intelligence, and memory quality — Wire the real hosted continuity path on the shipped seam, add additional ingestion sources, ship conservative repeat-encounter review, apply the Bento refresh to touched mobile/web surfaces, and close on truthful assembled proof.
- [ ] M003: Workspace workflows and monetization — Expand the web workspace, introduce bulk operations/export/follow-up workflows, and establish billing plus entitlement enforcement.
- [ ] M004: CRM integration and conflict-aware operations — Deliver paid HubSpot integration, field mapping, bidirectional sync, and explicit conflict-resolution workflows without surrendering system-of-record ownership.
- [ ] M005: Team collaboration and event operations — Extend the product into shared/team workflows, stronger event intelligence, and larger-network operating surfaces.
- [ ] M006: Intelligence and scale expansion — Add later-stage AI enrichment, analytics, and broader maturity work once the core product, monetization, and collaboration layers are proven.