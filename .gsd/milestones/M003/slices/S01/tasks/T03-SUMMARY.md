---
id: T03
parent: S01
milestone: M003
provides:
  - Store-owned contact-limit enforcement with derived entitlement usage projection across persistence, capture, and people surfaces
key_files:
  - AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift
  - AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift
  - AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift
  - AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift
  - AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift
key_decisions:
  - Added a dedicated `StoreError.entitlementBlocked` path so over-limit saves are distinguished from draft semantic validation failures.
  - Let `RelationshipMemoryStore` accept an optional entitlement snapshot override but always derive the effective snapshot by recomputing finalized-contact usage before enforcement and projection.
patterns_established:
  - Entitlement usage counts should be recomputed at the authoritative store boundary and then projected outward, rather than trusting inbound snapshot counters blindly.
  - Capture and People view models should expose shared entitlement projection metadata (`entitlementSummary`, `contactUsageSummary`, `blockedCreateReasonCode`) without collapsing existing read/search/detail flows.
observability_surfaces:
  - `RelationshipMemoryStore.StoreError.entitlementBlocked` plus persisted draft `lastProcessingErrorCode`/`lastProcessingErrorMessage`
  - `RelationshipMemoryStore.fetchEntitlementSnapshot()` for the effective tier/usage/attention projection
  - `CaptureFlowViewModel.entitlementSummary` and `PeopleOrganizationViewModel.entitlementSummary`
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
duration: 1h 35m
verification_result: passed
completed_at: 2026-03-14T17:35:00-04:00
blocker_discovered: false
---

# T03: Enforce the contact-limit invariant at the store and projection boundary

**Made the free-tier cap real at the store finalize boundary, then projected the resulting usage/blocked-create state into capture and people view models without breaking existing reads.**

## What Happened

`RelationshipMemoryStore` now owns a first-class entitlement gate failure path. It can accept an entitlement snapshot override for paid/stale scenarios, but before every enforcement/projection check it recomputes finalized-contact usage from persisted contacts and builds an effective snapshot from that truth. Free users at 20 finalized contacts are now blocked from creating contact 21 at finalize time with a stable `entitlement.contact_limit.exceeded` failure, while merge-into-existing paths and existing browse/search/detail/circle reads remain available.

I extended `EntitlementSnapshot` with shared projection helpers (`ContactUsageSummary`, `EntitlementProjectionSummary`, usage reprojection, blocked-create copy, upgrade copy, and a default free-tier snapshot factory) so mobile consumers stop re-deriving plan messaging ad hoc.

`CaptureFlowViewModel` now refreshes entitlement projection state from the store and handles `StoreError.entitlementBlocked` separately from semantic validation failures. Blocked finalize attempts surface explicit over-limit messaging, usage context, and upgrade context through `entitlementSummary`/`blockedCreateReasonCode` instead of generic save diagnostics.

`PeopleOrganizationViewModel` now refreshes and exposes `entitlementSummary`, `contactUsageSummary`, and `blockedCreateReasonCode` alongside the existing recent people, circles, recall, and detail projections. That keeps existing workspace reads visible while making free-at-limit, paid, and stale-entitlement state inspectable.

I also expanded the T03 proof surfaces: the persistence suite now covers free-at-limit blocking plus paid and stale snapshot scenarios, the People suite now asserts usage/blocked-create/attention projection for free/paid/stale cases, and a focused capture test proves the blocked finalize path surfaces explicit entitlement messaging.

## Verification

Passed:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests -only-testing:AllMyCirclesTests/CaptureFlowViewModelTests`
- `bash scripts/verify-m003-s01-entitlement-contract.sh` phases for:
  - mobile entitlement snapshot contract
  - mobile contact limit enforcement contract
  - mobile people entitlement projection contract
  - web entitlement continuity contract

Still red in the slice verifier, as expected for later tasks:
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests` (T04 not implemented yet)
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` (T05 not implemented yet)

## Diagnostics

Future agents can inspect the authoritative enforcement path through:
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — `StoreError.entitlementBlocked`, `setEntitlementSnapshot(_:)`, and `fetchEntitlementSnapshot()`
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — `entitlementSummary`, `contactUsageSummary`, `blockedCreateReasonCode`, and entitlement-specific finalize diagnostics
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — entitlement projection exposed alongside recent/recall/detail state
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` — free/paid/stale authoritative save-boundary proof
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` — free/paid/stale People projection proof
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — explicit blocked-finalize messaging proof

## Deviations

None.

## Known Issues

- iOS entitlement status UI proof is still failing because the dedicated entitlement hero/attention surfaces belong to T04.
- Web workspace entitlement rendering proof is still failing because the server-rendered workspace panel/badge surfaces belong to T05.

## Files Created/Modified

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — added store-owned entitlement gate failures, snapshot override/projection helpers, and finalize-boundary contact-limit enforcement.
- `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` — added shared usage/projection helpers plus blocked-create and upgrade messaging derivation.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — projected store entitlement state into capture diagnostics and handled entitlement-blocked finalize attempts explicitly.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — exposed entitlement summary, usage counts, and blocked-create reason alongside existing people/circle/detail/recall data.
- `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` — expanded the store contract to cover free-at-limit, paid, and stale entitlement scenarios.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` — added free/paid/stale People projection assertions for usage, blocked-create, and attention metadata.
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — added explicit capture over-limit messaging coverage.
- `.gsd/DECISIONS.md` — recorded the derived effective-snapshot pattern at the store seam.
- `.gsd/milestones/M003/slices/S01/S01-PLAN.md` — marked T03 complete.
- `.gsd/STATE.md` — advanced the next action to T04.
