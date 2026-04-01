---
estimated_steps: 4
estimated_files: 7
---

# T01: Add failing proof for entitlement snapshot, over-limit blocking, and cross-surface diagnostics

**Slice:** S01 — Entitlement truth and over-limit access contract
**Milestone:** M003

## Description

Define S01’s stopping condition before implementation by adding failing-first tests for the backend entitlement snapshot contract, free-tier contact-limit enforcement, preserved read/search behavior while over limit, and matching plan-status diagnostics on iOS and web.

## Steps

1. Create `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift` to codify normalized entitlement fields, stable attention/error codes, feature-gate flags, and refresh metadata expected from the backend-authenticated snapshot.
2. Create `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift` and `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift` to assert that free users are blocked at contact 21 while recent people, recall/search, circles, and detail projections remain readable.
3. Create `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` plus web tests `web-companion/src/__tests__/people-entitlement-continuity.test.js` and `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx` for seeded free-at-limit, paid, and stale-entitlement states and for explicit web plan-status / blocked-create rendering.
4. Add `scripts/verify-m003-s01-entitlement-contract.sh` that runs the direct mobile suite selectors and the named web tests phase by phase, fails loudly on any unmet contract, and treats `Executed 0 tests` as a hard failure so the slice cannot close on a false-green run.

## Must-Haves

- [ ] The tests explicitly encode provider-neutral entitlement snapshot semantics and the stable over-limit/stale/unavailable failure codes this slice depends on.
- [ ] At least one test in mobile and web coverage asserts a diagnostic or failure-path signal, not just the happy-path visible state.

## Verification

- The new test files compile into the existing unit/UI/web test runners and fail because S01 behavior is not implemented yet, not because of selector, harness, or missing-file issues.
- `bash scripts/verify-m003-s01-entitlement-contract.sh`

## Observability Impact

- Signals added/changed: Expected entitlement tier, source, usage, refresh metadata, and attention/error codes become explicit testable signals before runtime wiring exists.
- How a future agent inspects this: Read the new entitlement-focused test files and run the verification script to see the intended contract in one place.
- Failure state exposed: Missing entitlement data, over-limit drift, or hidden fallback behavior will fail deterministically in unit/UI/web tests instead of degrading silently.

## Inputs

- `backend/schema/sync-schema.sql` — current backend schema lacks entitlement storage or projection, so the failing tests must define the new contract explicitly.
- Existing sync-status and live-continuity patterns from the preloaded S01 research — these define the expected shape for durable diagnostics, request-fresh web reads, and direct executed proof.

## Expected Output

- `AllMyCirclesTests/Entitlements/EntitlementSnapshotTests.swift`, `AllMyCirclesTests/Persistence/ContactLimitEnforcementTests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelEntitlementTests.swift`, `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`, `web-companion/src/__tests__/people-entitlement-continuity.test.js`, `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`, and `scripts/verify-m003-s01-entitlement-contract.sh` — failing-first executable proof for the complete S01 boundary.
