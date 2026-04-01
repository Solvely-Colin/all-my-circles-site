---
estimated_steps: 4
estimated_files: 4
---

# T01: Add failing live continuity contracts and truthful proof commands

**Slice:** S01 — Live backend continuity and proof hardening
**Milestone:** M002

## Description

Create the executable proof surface for S01 before implementation by adding failing mobile and web live-continuity tests plus a single verification script that the rest of the slice will make pass. This closes the planning gap between “we intend to wire live continuity” and a truthful contract that proves it.

## Steps

1. Add `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` covering supported S01 record sync, hosted adapter selection, and diagnostic failure metadata expectations.
2. Add `web-companion/src/__tests__/people-live-continuity.integration.tsx` asserting that the web data layer reads the live continuity path and reports structured auth/continuity errors when unavailable.
3. Create `scripts/verify-s01-live-continuity.sh` to run the mobile contract tests, web integration test, and a live continuity smoke flow in one place.
4. Run the new commands and confirm they fail for missing live adapter/data-path wiring rather than passing vacuously or skipping execution.

## Must-Haves

- [ ] New mobile and web tests assert the real S01 continuity contract and fail against the current fake/seed-only runtime.
- [ ] `scripts/verify-s01-live-continuity.sh` exists as the durable slice-level proof command and reports meaningful failure context.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync/LiveSyncBackendClientTests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-live-continuity.integration.tsx && bash ../scripts/verify-s01-live-continuity.sh`

## Observability Impact

- Signals added/changed: Expected adapter error-code assertions and structured verification script phases for mobile, web, and continuity smoke checks.
- How a future agent inspects this: Run `bash scripts/verify-s01-live-continuity.sh` or either targeted test file directly.
- Failure state exposed: Missing live runtime selection, auth/session gaps, and absent backend continuity reads become explicit failing assertions instead of hidden seed fallbacks.

## Inputs

- `backend/schema/sync-schema.sql` — target hosted continuity contract for the live adapter assertions.
- `AllMyCircles/Features/Sync/Services/SyncModels.swift` and `web-companion/lib/data/people.ts` — current fake/seed seams that the new tests should pin and then force past.

## Expected Output

- `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` — failing live-backend mobile contract coverage.
- `web-companion/src/__tests__/people-live-continuity.integration.tsx` and `scripts/verify-s01-live-continuity.sh` — failing web/live proof surfaces that the slice will later turn green.
