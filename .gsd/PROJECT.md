# Project

## What This Is

All My Circles is a relationship-memory product for people who meet others in real life and do not want to lose the context that makes those connections valuable.

## Core Value

Help users capture people they meet, preserve encounter context, organize those relationships into meaningful circles, and reliably recall them later without depending on immediate connectivity.

## Current State

The repository now contains a real SwiftUI iPhone app with the S01 capture loop, the S02 relationship-memory organization layer, the completed S03 contextual recall experience, and the completed S04 account-backed sync + web companion proof boundary. Users can create local-first relationship drafts from quick add, business card fixtures, and event badge fixtures; review and edit extracted identity/encounter fields with visible confidence and validation blockers; recover unfinished drafts after relaunch; finalize into local `Contact`, `Encounter`, and `SourceCapture` records; accumulate multiple encounters per person; link lightweight events; organize people into durable circles; browse recent people in the People tab; run contextual recall against stored company, circle, event, location, notes, and interest/tag metadata with deterministic match reasons, contextual filters, and empty-state diagnostics; open a shipped Sync tab that surfaces local-only, healthy, and attention-needed account/sync state; and use a meaningful authenticated web companion that shows synchronized recent people, circles, contextual search, person detail, sync recency, and visible failure diagnostics from the shared S04 continuity model.

S04 targeted sync unit tests and the web continuity test pass, and browser proof against the running local companion confirms recent people, circles, Jordan Lee detail, sync recency, and attention-needed failure visibility. The targeted S03/S04 UI-test selectors still return success while reporting 0 executed UI tests in this environment, so the shipped mobile UI shells are present and inspectable but not fully re-proven by executed targeted UI tests in this closeout run. Full-scheme verification is still blocked by two existing `CaptureReviewFlowUITests` failures in the capture/recovery flow plus one existing contextual recall UI path, so the whole simulator suite is not yet green.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, offline-first continuity at the local layer, draft-before-commit when extraction confidence is imperfect, encounter history as a first-class model, lightweight but real local events, circles as a primary organizing layer, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail snapshots, and a store-backed contextual recall boundary in `RelationshipMemoryStore` with deterministic match metadata consumed by the People tab. The app remains iPhone-led with a planned secondary web companion and later backend-owned sync source of truth.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [x] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual search, and baseline account-backed sync, with a meaningful but secondary web companion.
- [ ] M002: Capture intelligence and memory quality — Improve ingestion quality, draft review confidence handling, repeat-encounter matching, and source-capture enrichment.
- [ ] M003: Workspace, monetization, and integrations — Deliver stronger web workflows, billing and entitlements, follow-up operations, and HubSpot sync/conflict handling.
- [ ] M004: Expansion and scale — Extend the product into team workflows, analytics, broader event operations, and larger-scale product maturity.