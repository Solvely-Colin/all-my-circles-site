# Project

## What This Is

All My Circles is a mobile-first relationship-memory product for people who meet others in the real world and do not want to lose the context that makes those connections valuable. It combines fast real-world capture, context-preserving organization, later recall, and cross-surface continuity without collapsing into a generic contact manager or a CRM sync shell.

## Core Value

Help users capture people they meet, preserve why those relationships matter, organize them into meaningful circles and contextual groupings, and reliably recall or act on those relationships later even when connectivity, data quality, or external systems are imperfect.

## Current State

M001 and M002 are complete. The repository now contains a real SwiftUI iPhone app plus a meaningful secondary web companion with a production-grade hosted continuity seam on the supported contact/source-capture boundary. Users can still capture locally first, recover unfinished work, finalize into separate `Contact`, `Encounter`, and `SourceCapture` records, organize people into circles, and run contextual recall; on top of that foundation, M002 added runtime-selectable hosted mobile/web continuity, verified email-signature, LinkedIn URL, and phone-contact ingestion, persisted conservative repeat-encounter matching with explicit merge-vs-keep-separate review, richer saved-memory source and merge detail, and a shared Bento design system across the touched mobile and web routes.

The current shipped truth is stronger than M001 but not caveat-free. Hosted continuity remains proven by the executable `scripts/verify-s01-live-continuity.sh` boundary, and the refreshed web companion routes continue to pass assembled contract/integration/browser verification after the Bento refresh. Requirements R008, R011, R012, R019, R021, and R024 are now validated. However, R020 remains explicitly open: direct mobile proof is still not fully stable because the targeted ambiguous-review verification path is red, the earlier relaunch recovery regression remains unresolved, and targeted `xcodebuild -only-testing` selector behavior can still produce misleading 0-executed success. The next milestone should build on M002’s real continuity, import, matching, and design-system seams while either retiring R020 first or keeping that proof caveat explicit.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, draft-before-commit review when confidence is imperfect, offline-first local continuity, encounter history as a first-class model, circles as a primary organizing layer, lightweight but real events, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail state, and a store-backed contextual recall boundary in `RelationshipMemoryStore` with deterministic match metadata. Sync and web continuity now sit behind explicit runtime-selectable hosted adapters while preserving fake/seed seams for deterministic local and test modes. Imported non-scan sources normalize into shared provenance, confidence, and diagnostics models before entering the existing draft-review-finalize pipeline. Repeat-encounter matching is store-owned, persisted, and conservative by default, with UI acting as a projection/control surface rather than the source of truth. Shared Bento tokens and primitives wrap the touched mobile and web surfaces without replacing the underlying diagnostics, identifiers, or continuity seams. The product remains iPhone-led, with the web companion used for continuity, management, and later advanced workflows.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual recall, and baseline account-backed sync with a meaningful secondary web companion.
- [x] M002: Productionization, capture intelligence, and memory quality — Shipped hosted continuity on the supported seam, additional imported-source capture, conservative repeat-encounter matching, and a shared Bento refresh across touched mobile and web surfaces; milestone verification is truthful but partial because R020 remains open on direct mobile proof.
- [ ] M003: Workspace workflows and monetization — Expand the web workspace, introduce bulk operations/export/follow-up workflows, and establish billing plus entitlement enforcement.
- [ ] M004: CRM integration and conflict-aware operations — Deliver paid HubSpot integration, field mapping, bidirectional sync, and explicit conflict-resolution workflows without surrendering system-of-record ownership.
- [ ] M005: Team collaboration and event operations — Extend the product into shared/team workflows, stronger event intelligence, and larger-network operating surfaces.
- [ ] M006: Intelligence and scale expansion — Add later-stage AI enrichment, analytics, and broader maturity work once the core product, monetization, and collaboration layers are proven.