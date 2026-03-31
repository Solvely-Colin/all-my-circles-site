---
estimated_steps: 4
estimated_files: 6
---

# T03: Enforce the contact-limit invariant at the store and projection boundary

**Slice:** S01 — Entitlement truth and over-limit access contract
**Milestone:** M003

## Description

Make the free-tier limit real at the authoritative persistence seam by enforcing it in `RelationshipMemoryStore`, then project the resulting blocked-create and usage state into capture and people read models without breaking the existing browse/search/detail behavior.

## Steps

1. Extend `RelationshipMemoryStore` to count finalized contacts deterministically, consult the current entitlement snapshot, and raise a store-owned entitlement gate failure when a free user tries to finalize contact 21.
2. Update `CaptureFlowViewModel` so blocked finalize attempts surface explicit over-limit messaging and upgrade context instead of generic save errors.
3. Update `PeopleOrganizationViewModel` and `EntitlementSnapshot.swift` usage helpers so people, circles, recall/search, and detail views continue loading existing data while also exposing usage counts, blocked-create state, and any premium gate metadata the UI needs.
4. Make the contact-limit and people-projection tests pass for free-at-limit, paid, and stale-entitlement scenarios.

## Must-Haves

- [ ] Contact-limit enforcement lives at the authoritative store/save boundary and counts finalized contacts only; it is not merely a disabled button or view-local heuristic.
- [ ] Existing people/circle/detail/recall access remains available while over limit, with explicit blocked-create state projected to consumers.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`

## Observability Impact

- Signals added/changed: Stable entitlement gate failure code for over-limit saves plus projected usage/blocked-create metadata in capture and people view models.
- How a future agent inspects this: Run the new persistence/view-model suites and inspect projected entitlement state in the store and people/capture view models.
- Failure state exposed: Free-limit drift, incorrect contact counting, or accidental read/search regression becomes visible through store tests and people projection assertions.

## Inputs

- `T02` entitlement snapshot model and runtime decoding — store enforcement depends on normalized tier, usage, and feature-gate fields.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` and `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — the existing authoritative save/query boundaries named in S01 research.

## Expected Output

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, and `AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift` — real store/projection enforcement for the S01 contact-limit contract.
