# Project

## What This Is

All My Circles is a mobile-first relationship-memory product for people who meet others in the real world and do not want to lose the context that makes those connections valuable. It combines fast real-world capture, context-preserving organization, later recall, and cross-surface continuity without collapsing into a generic contact manager or a CRM sync shell.

## Core Value

Help users capture people they meet, preserve why those relationships matter, organize them into meaningful circles and contextual groupings, and reliably recall or act on those relationships later even when connectivity, data quality, or external systems are imperfect.

## Current State

M001 is complete. The repository contains a real SwiftUI iPhone app plus a meaningful secondary web companion. Users can create local-first relationship drafts from quick add, business card fixtures, and event badge fixtures; review extracted fields with visible confidence and validation blockers; recover unfinished drafts after relaunch; finalize into separate `Contact`, `Encounter`, and `SourceCapture` records; accumulate multiple encounters per person; link lightweight events; organize people into circles; browse recent people; run contextual recall against company, circles, events, locations, notes, interests, and tags; and see seeded account/sync continuity in both the mobile Sync tab and authenticated web companion.

M002 is now underway with S01 and S02 closed. The repo now contains runtime-selectable hosted continuity paths on mobile and web, a repeatable live mobile-to-backend-to-web proof command, and verified additional-ingestion flows for email signatures, LinkedIn URLs, and phone contacts. Those imported sources normalize into the existing draft-first relationship-memory model with typed provenance, deterministic sparse/invalid diagnostics, real mobile entrypoints, shared review/save blocking, and saved-source continuity that survives the hosted S01 contact/source-capture boundary. The remaining explicit caveat is outside S02 scope: one older capture-relaunch UI regression still keeps the broad iOS UI proof red, so future slices should treat hosted continuity and additional-ingestion proof as real while not assuming the entire UI-proof surface is fully green yet. Later milestone work still extends this foundation into richer review/matching quality, Bento-guided refresh, workspace workflows, monetization, HubSpot integration, and larger-scale collaboration/analytics capabilities captured in the PRD.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, draft-before-commit review when confidence is imperfect, offline-first local continuity, encounter history as a first-class model, circles as a primary organizing layer, lightweight but real events, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail state, and a store-backed contextual recall boundary in `RelationshipMemoryStore` with deterministic match metadata. Sync and web continuity currently sit behind explicit read-model and sync-status seams, with deterministic seeded adapters standing in for the still-unwired hosted backend path. The product remains iPhone-led, with the web companion used for continuity, management, and later advanced workflows.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual recall, and baseline account-backed sync with a meaningful secondary web companion.
- [ ] M002: Productionization, capture intelligence, and memory quality — S01 complete at the slice-artifact level with live continuity wired and proven on the hosted contact/source-capture boundary; later slices still need additional ingestion, review/matching quality, Bento refresh, and final integrated proof.
- [ ] M003: Workspace workflows and monetization — Expand the web workspace, introduce bulk operations/export/follow-up workflows, and establish billing plus entitlement enforcement.
- [ ] M004: CRM integration and conflict-aware operations — Deliver paid HubSpot integration, field mapping, bidirectional sync, and explicit conflict-resolution workflows without surrendering system-of-record ownership.
- [ ] M005: Team collaboration and event operations — Extend the product into shared/team workflows, stronger event intelligence, and larger-network operating surfaces.
- [ ] M006: Intelligence and scale expansion — Add later-stage AI enrichment, analytics, and broader maturity work once the core product, monetization, and collaboration layers are proven.
