# Project

## What This Is

All My Circles is a relationship-memory product for people who meet others in real life and do not want to lose the context that makes those connections valuable.

## Core Value

Help users capture people they meet, preserve encounter context, organize those relationships into meaningful circles, and reliably recall them later without depending on immediate connectivity.

## Current State

M001 is complete. The repository now contains a real SwiftUI iPhone app with the shipped S01 capture loop, S02 relationship-memory organization layer, S03 contextual recall experience, and S04 account-backed sync plus web companion continuity boundary. Users can create local-first relationship drafts from quick add, business card fixtures, and event badge fixtures; review and edit extracted identity/encounter fields with visible confidence and validation blockers; recover unfinished drafts after relaunch; finalize into local `Contact`, `Encounter`, and `SourceCapture` records; accumulate multiple encounters per person; link lightweight events; organize people into durable circles; browse recent people in the People tab; run contextual recall against stored company, circle, event, location, notes, and interest/tag metadata with deterministic match reasons, contextual filters, and empty-state diagnostics; open a shipped Sync tab that surfaces local-only, healthy, and attention-needed account/sync state; and use a meaningful authenticated web companion that shows synchronized recent people, circles, contextual search, person detail, sync recency, and visible failure diagnostics from the shared S04 continuity model.

Milestone-close proof is strong at the store, coordinator, web, browser, and integrated seeded-continuity layers. The success criteria for capture, recall, offline-first local use, circles, sync continuity, and visible confidence/sync attention states are all met and documented in `.gsd/milestones/M001/M001-SUMMARY.md`. Verification caveats remain explicit: targeted S03/S04 iOS UI-test selectors still report 0 executed tests in this environment, full-scheme simulator verification is still blocked by two existing `CaptureReviewFlowUITests` failures plus one contextual recall UI path, and the current sync/web continuity proof remains deterministic and seed-backed until the real hosted backend adapter is wired in-repo.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, offline-first continuity at the local layer, draft-before-commit when extraction confidence is imperfect, encounter history as a first-class model, lightweight but real local events, circles as a primary organizing layer, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail snapshots, and a store-backed contextual recall boundary in `RelationshipMemoryStore` with deterministic match metadata consumed by the People tab. The app remains iPhone-led with a planned secondary web companion and later backend-owned sync source of truth.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual search, and baseline account-backed sync, with a meaningful but secondary web companion.
- [ ] M002: Capture intelligence and memory quality — Improve ingestion quality, draft review confidence handling, repeat-encounter matching, and source-capture enrichment.
- [ ] M003: Workspace, monetization, and integrations — Deliver stronger web workflows, billing and entitlements, follow-up operations, and HubSpot sync/conflict handling.
- [ ] M004: Expansion and scale — Extend the product into team workflows, analytics, broader event operations, and larger-scale product maturity.