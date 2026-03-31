---
id: T01
parent: S01
milestone: M003
provides:
  - Failing-first executable entitlement contract proof across mobile unit tests, iOS UI tests, web continuity/workspace tests, and one phase-by-phase verifier script
key_files:
  - AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift
  - AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift
  - AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift
  - web-companion/src/__tests__/people-entitlement-continuity.test.js
  - web-companion/src/__tests__/people-workspace-entitlement.contract.tsx
  - scripts/verify-m003-s01-entitlement-contract.sh
  - web-companion/scripts/run-tests.mjs
  - AllMyCircles.xcodeproj/project.pbxproj
key_decisions:
  - Treat `.contract.tsx` web tests as executable proof by routing them through the shared runner via transient sibling `.mjs` wrappers
patterns_established:
  - Future-facing entitlement contracts are locked with a mix of passing semantic fixtures and failing source/runtime assertions so T02-T05 can turn red proof green incrementally
  - The slice verifier treats zero executed tests as a hard failure and runs each mobile/web phase independently so false-green selectors cannot close the slice
observability_surfaces:
  - scripts/verify-m003-s01-entitlement-contract.sh
  - AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift
  - AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift
  - AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift
  - web-companion/src/__tests__/people-entitlement-continuity.test.js
  - web-companion/src/__tests__/people-workspace-entitlement.contract.tsx
duration: 2h 10m
verification_result: passed
completed_at: 2026-03-14 17:06:48 EDT
blocker_discovered: false
---

# T01: Add failing proof for entitlement snapshot, over-limit blocking, and cross-surface diagnostics

**Added failing-first entitlement contract suites and a one-command verifier that now execute cleanly and fail for the missing S01 implementation instead of selector or harness gaps.**

## What Happened

I created the full T01 proof surface:

- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift` codifies provider-neutral snapshot semantics, stable attention/error codes, required schema/model vocabulary, and refresh metadata.
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` codifies the free-tier 20-contact boundary plus preserved read/recall/circle/detail availability.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` proves People data remains readable at the limit and fails until entitlement summary / usage / blocked-create projection exists.
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` exercises seeded free-at-limit, paid, and stale-entitlement app flows and fails on the missing entitlement UI diagnostics.
- `web-companion/src/__tests__/people-entitlement-continuity.test.js` adds live entitlement payload validation and request-fresh diagnostics coverage.
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` codifies workspace-level plan panel / blocked-create expectations while keeping people/circles/search visible.
- `scripts/verify-m003-s01-entitlement-contract.sh` runs each phase directly and rejects `Executed 0 tests` / zero-test web runs.

To make the proof runnable instead of aspirational, I also:

- registered the new Swift files in `AllMyCircles.xcodeproj/project.pbxproj`
- added raw seed names to `AllMyCirclesUITests/Support/UITestSupport.swift`
- upgraded `web-companion/scripts/run-tests.mjs` so `.contract.tsx` files actually execute through the shared runner

I made one small test-design correction after the first verification pass: the 21st-contact draft now uses a unique organization so the failing persistence proof reflects the real missing behavior (`finalize` is still allowed) instead of getting tripped by the existing duplicate-match review path.

## Verification

Ran the slice-level verifier and targeted suites:

- `bash scripts/verify-m003-s01-entitlement-contract.sh` → fails in 6 phases as expected for unimplemented S01 runtime behavior, with no zero-test false green
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementSnapshotTests` → compiles/runs; fails on missing entitlement schema/model contract
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests` → one continuity test passes; over-limit enforcement test fails because contact 21 still finalizes and no stable entitlement code exists
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests` → workspace continuity test passes; projection contract test fails on missing entitlement fields
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests` → app launches and reaches People; fails on missing entitlement status/attention surfaces
- `cd web-companion && npm test -- --runInBand people-entitlement-continuity.test.js` → request-fresh fetch and structured unavailable diagnostics pass; missing-entitlement rejection fails as expected
- `cd web-companion && npm test -- --runInBand people-workspace-entitlement.contract.tsx` → contract test executes via the shared runner and fails on missing `planPanel` / blocked-create rendering as expected

## Diagnostics

Use these surfaces for future inspection:

- `bash scripts/verify-m003-s01-entitlement-contract.sh` for one-command phase-by-phase entitlement diagnosis
- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift` for the authoritative mobile/backend snapshot vocabulary and stable code list
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` for the authoritative save-boundary limit contract and preserved read behavior
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` for People projection expectations
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` for expected iOS accessibility identifiers / seeded scenarios
- `web-companion/src/__tests__/people-entitlement-continuity.test.js` and `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` for live payload validation and workspace plan-status expectations
- `web-companion/scripts/run-tests.mjs` now executes `.contract.tsx` proofs, so web contract files are runnable inspection surfaces instead of dead artifacts

## Deviations

- Added `web-companion/scripts/run-tests.mjs`, `AllMyCirclesUITests/Support/UITestSupport.swift`, and `AllMyCircles.xcodeproj/project.pbxproj` updates even though they were not listed in the task plan, because the new contract files had to be executable by the existing runners/targets rather than merely present on disk.

## Known Issues

- Expected failing-first state remains: backend entitlement schema/model files do not exist yet, the store still allows contact 21, People projections do not expose entitlement metadata, iOS entitlement status UI is absent, and the web runtime/render layer still ignores entitlement payloads.

## Files Created/Modified

- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift` — provider-neutral entitlement snapshot contract, stable code taxonomy, and schema/model assertions
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` — free-tier 21st-contact blocking proof plus preserved read/search/circle/detail continuity
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` — People projection continuity plus missing entitlement-summary projection proof
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — failing UI proof for free-at-limit, paid, and stale-entitlement surfaces
- `web-companion/src/__tests__/people-entitlement-continuity.test.js` — live entitlement payload validation and no-store diagnostics proof
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` — failing workspace plan panel / blocked-create proof
- `scripts/verify-m003-s01-entitlement-contract.sh` — phase-by-phase slice verifier with zero-test hard-failure handling
- `web-companion/scripts/run-tests.mjs` — runner support for executable `.contract.tsx` proof files
- `AllMyCirclesUITests/Support/UITestSupport.swift` — raw UI-test seed names for entitlement scenarios
- `AllMyCircles.xcodeproj/project.pbxproj` — test-target registration for the new Swift suites
- `.gsd/DECISIONS.md` — recorded the executable `.contract.tsx` runner decision
- `.gsd/milestones/M003/slices/S01/S01-PLAN.md` — marked T01 complete
