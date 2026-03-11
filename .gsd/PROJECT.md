# Project

## What This Is

All My Circles is a relationship-memory product for people who meet others in real life and do not want to lose the context that makes those connections valuable.

## Core Value

Help users capture people they meet, preserve encounter context, organize those relationships into meaningful circles, and reliably recall them later without depending on immediate connectivity.

## Current State

The repository now contains a real SwiftUI iPhone app with the S01 capture loop, the S02 relationship-memory organization layer, and the completed S03 contextual recall experience. Users can create local-first relationship drafts from quick add, business card fixtures, and event badge fixtures; review and edit extracted identity/encounter fields with visible confidence and validation blockers; recover unfinished drafts after relaunch; finalize into local `Contact`, `Encounter`, and `SourceCapture` records; accumulate multiple encounters per person; link lightweight events; organize people into durable circles; browse recent people in the People tab; and run contextual recall against stored company, circle, event, location, notes, and interest/tag metadata with deterministic match reasons, contextual filters, and empty-state diagnostics before opening the existing person detail surface.

S03 targeted persistence and People recall view-model verification pass under the slice verification command. The targeted S03 UI-test invocation still returns success while reporting 0 executed UI tests in this environment, so the shipped recall UI shell is present and inspectable but not fully re-proven by an executed targeted UI test in this closeout run. Full-scheme verification is still blocked by two existing `CaptureReviewFlowUITests` failures in the capture/recovery flow, so the whole simulator suite is not yet green.

## Architecture / Key Patterns

Current implemented patterns are local-first capture, offline-first continuity at the local layer, draft-before-commit when extraction confidence is imperfect, encounter history as a first-class model, lightweight but real local events, circles as a primary organizing layer, a dedicated organization-query boundary (`PeopleOrganizationViewModel`) for recent people/circles/detail snapshots, and a store-backed contextual recall boundary in `RelationshipMemoryStore` with deterministic match metadata consumed by the People tab. The app remains iPhone-led with a planned secondary web companion and later backend-owned sync source of truth.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [ ] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual search, and baseline account-backed sync, with a meaningful but secondary web companion.
- [ ] M002: Capture intelligence and memory quality — Improve ingestion quality, draft review confidence handling, repeat-encounter matching, and source-capture enrichment.
- [ ] M003: Workspace, monetization, and integrations — Deliver stronger web workflows, billing and entitlements, follow-up operations, and HubSpot sync/conflict handling.
- [ ] M004: Expansion and scale — Extend the product into team workflows, analytics, broader event operations, and larger-scale product maturity.