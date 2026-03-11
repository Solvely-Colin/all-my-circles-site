# Project

## What This Is

All My Circles is a relationship-memory product for people who meet others in real life and do not want to lose the context that makes those connections valuable. The current project state is a greenfield product definition with a PRD, visual direction, and concept screens for mobile and web. No production application code exists yet.

## Core Value

Help users capture people they meet, preserve encounter context, and reliably recall those relationships later without depending on immediate connectivity.

## Current State

The repository now contains a real SwiftUI iPhone app for the S01 capture loop. Users can create local-first relationship drafts from quick add, business card fixtures, and event badge fixtures; review and edit extracted identity/encounter fields with visible confidence and validation blockers; recover unfinished drafts after relaunch; and finalize into local `Contact`, `Encounter`, and `SourceCapture` records shown in a minimal People list/detail flow. Web companion, backend sync, circles, and contextual recall are not implemented yet.

## Architecture / Key Patterns

Planned architecture is mobile-first with an iPhone-led product experience, a secondary web companion, and a backend-owned source of truth. The current intended stack is SwiftUI on iPhone, Next.js and TypeScript for web surfaces, Supabase/Postgres for backend persistence and sync, StoreKit 2 for iOS subscriptions, Stripe for web billing, HubSpot as an optional later integration, and Sentry for monitoring. Product patterns already established at the planning level are local-first capture, offline-first continuity, draft-before-commit when extraction confidence is imperfect, encounter history as a first-class model, circles as a primary organizing layer, and conservative merge behavior.

## Capability Contract

See `.gsd/REQUIREMENTS.md` for the explicit capability contract, requirement status, and coverage mapping.

## Milestone Sequence

- [ ] M001: Core relationship memory foundation — Ship the iPhone-led core loop for capture, offline continuity, circles, contextual search, and baseline account-backed sync, with a meaningful but secondary web companion.
- [ ] M002: Capture intelligence and memory quality — Improve ingestion quality, draft review confidence handling, repeat-encounter matching, and source-capture enrichment.
- [ ] M003: Workspace, monetization, and integrations — Deliver stronger web workflows, billing and entitlements, follow-up operations, and HubSpot sync/conflict handling.
- [ ] M004: Expansion and scale — Extend the product into team workflows, analytics, broader event operations, and larger-scale product maturity.
