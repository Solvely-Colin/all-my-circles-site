---
estimated_steps: 4
estimated_files: 7
---

# T02: Implement backend entitlement schema and runtime snapshot contract

**Slice:** S01 — Entitlement truth and over-limit access contract
**Milestone:** M003

## Description

Create the authoritative entitlement contract this slice depends on by extending the backend schema, adding normalized mobile entitlement models/runtime decoding, and making the web live snapshot require explicit entitlement data instead of inferring plan state from absence.

## Steps

1. Extend `backend/schema/sync-schema.sql` with additive entitlement tables/views for normalized plan tier, authority/source, contact usage counters, refresh timestamps, attention codes, and future-facing feature gates without embedding provider-specific raw payloads in product surfaces.
2. Add `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` and `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` so the app can decode a backend-authenticated entitlement snapshot and keep runtime selection consistent with existing fake-vs-live seams.
3. Update `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `web-companion/lib/data/people.ts`, and `web-companion/lib/data/live-people.ts` so entitlement state is a required part of the authenticated companion snapshot with explicit validation and no-store/request-fresh fetch behavior.
4. Make the new mobile and web contract tests pass by normalizing attention/error codes, refresh metadata, and feature-gate fields across the schema and runtime adapters.

## Must-Haves

- [ ] The schema and runtime contract expose one normalized entitlement snapshot with provider-neutral product semantics, not Stripe- or StoreKit-shaped UI fields.
- [ ] Invalid, missing, or stale entitlement payloads surface stable structured codes instead of optional-field defaults or silent local fallbacks.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementSnapshotTests`
- `bash -lc "cd web-companion && npm test -- --runInBand people-entitlement-continuity"`

## Observability Impact

- Signals added/changed: Durable entitlement tier, usage, refresh metadata, feature gates, and attention/error codes become first-class runtime fields on both mobile and web.
- How a future agent inspects this: Read the entitlement snapshot model/client, inspect the schema/view definitions, and run the entitlement continuity tests for payload validation behavior.
- Failure state exposed: Backend-unavailable, invalid-payload, or stale entitlement states become structured errors visible in the app/web contract instead of disappearing behind empty data.

## Inputs

- `T01` failing tests and verification script — these define the contract that the schema and runtime adapters must satisfy.
- `web-companion/lib/data/live-people.ts` and `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — existing live-runtime seams that this task extends instead of replacing.

## Expected Output

- `backend/schema/sync-schema.sql`, `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift`, `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `web-companion/lib/data/people.ts`, and `web-companion/lib/data/live-people.ts` — a working cross-surface entitlement snapshot contract backed by schema and validated runtime adapters.
