---
id: T02
parent: S01
milestone: M003
provides:
  - Backend entitlement snapshot storage/projection plus normalized mobile/web runtime contracts that require explicit entitlement payloads.
key_files:
  - backend/schema/sync-schema.sql
  - AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift
  - AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift
  - AllMyCircles/Core/Support/AppLaunchConfiguration.swift
  - web-companion/lib/data/people.ts
  - web-companion/lib/data/live-people.ts
key_decisions:
  - Normalize stale-attention semantics and provider-neutral entitlement fields in backend/web/mobile adapters, and reject missing entitlement payloads instead of inferring plan state from absence.
patterns_established:
  - Entitlement contract fields are expressed once as tier/source/contact usage/feature gates/refresh/attention and normalized at the backend projection plus runtime adapter seams.
  - Web live continuity validation treats missing or malformed entitlement payloads as structured `sync.live.invalid_payload` failures rather than silent defaults.
observability_surfaces:
  - `backend/schema/sync-schema.sql` entitlement tables/views
  - `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift`
  - `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`
  - `web-companion/lib/data/live-people.ts`
  - `bash scripts/verify-m003-s01-entitlement-contract.sh`
duration: 50m
verification_result: passed
completed_at: 2026-03-14T17:24:00-04:00
blocker_discovered: false
---

# T02: Implement backend entitlement schema and runtime snapshot contract

**Added the authoritative entitlement schema/model/client contract, made web live continuity require explicit entitlement data, and normalized stale-attention metadata across the backend/mobile/web seams.**

## What Happened

Extended `backend/schema/sync-schema.sql` with additive `entitlement_snapshots` storage plus an `entitlement_snapshot_projection` view that exposes provider-neutral tier/source/usage/feature-gate/refresh/attention fields and normalizes stale snapshots into the stable `entitlement.snapshot.stale` code.

Added `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` with the normalized vocabulary the slice tests lock: `EntitlementTier`, `EntitlementSource`, `ContactUsageSnapshot`, `EntitlementFeatureGates`, `EntitlementRefreshMetadata`, `EntitlementAttentionCode`, and blocked-create derivation via `EntitlementFailureCode.contactLimitExceeded`. The model also normalizes stale snapshots so missing stale attention codes do not disappear.

Added `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` plus hosted runtime configuration/error types for a real backend-authenticated entitlement read seam. The client requests the backend projection with no-store style cache avoidance, maps the hosted row shape into the normalized runtime model, and surfaces structured unavailable/invalid-payload failures instead of fallback defaults.

Updated `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` to carry hosted entitlement runtime configuration alongside the existing fake-vs-live sync mode, and updated the Xcode project plus small compile-support call sites (`AllMyCirclesApp.swift`, `UITestSeeder.swift`, `AllMyCirclesTests/Support/TestSupport.swift`) so the new entitlement files build cleanly and future entitlement UI seed scenarios resolve.

Updated `web-companion/lib/data/people.ts` / `.js` so `CompanionSnapshot` now requires an `entitlement` object everywhere, including fixture seeds. Updated `web-companion/lib/data/live-people.ts` / `.js` to validate and normalize the entitlement payload explicitly, preserve `cache: 'no-store'`, reject missing or malformed entitlement data with `sync.live.invalid_payload`, and normalize stale snapshots into `entitlement.snapshot.stale` when refresh metadata says the payload is stale.

## Verification

Passed task-level verification:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementSnapshotTests`
- `bash -lc "cd web-companion && npm test -- --runInBand people-entitlement-continuity.test.js"`

Ran slice-level verification for visibility:
- `bash scripts/verify-m003-s01-entitlement-contract.sh`
  - Passed: mobile entitlement snapshot contract
  - Passed: web entitlement continuity contract
  - Still failing as expected for later tasks: mobile contact limit enforcement contract (T03), mobile people entitlement projection contract (T03), mobile entitlement UI diagnostics (T04), web workspace entitlement contract (T05)

## Diagnostics

Inspect backend truth in `backend/schema/sync-schema.sql` (`entitlement_snapshots` and `entitlement_snapshot_projection`).

Inspect mobile normalization and blocked-create derivation in `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` and hosted decoding/error handling in `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift`.

Inspect web payload validation in `web-companion/lib/data/live-people.ts`; missing entitlement payloads now fail with `sync.live.invalid_payload`, and stale refresh metadata normalizes to `entitlement.snapshot.stale`.

Re-run `bash scripts/verify-m003-s01-entitlement-contract.sh` to see which later slice phases remain red.

## Deviations

Touched `AllMyCircles.xcodeproj/project.pbxproj`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/UITestSeeder.swift`, and `AllMyCirclesTests/Support/TestSupport.swift` in addition to the planned files so the new entitlement sources compile in both the app and test targets and the expanded entitlement UI seed scenarios remain exhaustively handled.

## Known Issues

T03 is still required to enforce the 20-contact cap at finalize/save and to project blocked-create state into People view models.

T04 is still required to render the entitlement status / attention UI surfaces and corresponding accessibility identifiers expected by the UI tests.

T05 is still required to render workspace plan panels and blocked-create messaging in the web workspace helper/page surfaces.

## Files Created/Modified

- `backend/schema/sync-schema.sql` — added normalized entitlement snapshot storage and projection views with stale-attention normalization.
- `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` — introduced the authoritative mobile entitlement vocabulary and blocked-create derivation helpers.
- `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` — added hosted entitlement snapshot fetching, row decoding, and structured runtime errors.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — extended launch config with hosted entitlement runtime configuration and entitlement seed scenarios.
- `web-companion/lib/data/people.ts` — made companion snapshots require entitlement data and added typed entitlement fixture seeds.
- `web-companion/lib/data/live-people.ts` — added explicit entitlement payload validation/normalization and preserved no-store live fetch semantics.
- `web-companion/lib/data/people.js` — kept the runtime JS snapshot contract in sync with the TS entitlement changes.
- `web-companion/lib/data/live-people.js` — kept the runtime JS live validation logic in sync with the TS entitlement changes.
- `AllMyCircles.xcodeproj/project.pbxproj` — added the new entitlement Swift files to app/test targets and feature groups.
- `AllMyCircles/App/AllMyCirclesApp.swift` — handled new entitlement seed scenarios in runtime/session selection.
- `AllMyCircles/App/UITestSeeder.swift` — handled new entitlement seed scenarios for compile-safe seeded launches.
- `AllMyCirclesTests/Support/TestSupport.swift` — extended launch-config test helpers for entitlement runtime fields.
- `.gsd/DECISIONS.md` — recorded the entitlement normalization/rejection boundary for downstream tasks.
