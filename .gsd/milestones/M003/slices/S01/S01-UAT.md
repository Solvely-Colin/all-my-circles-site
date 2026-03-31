# S01: Authoritative entitlement contract and free-tier limit enforcement — UAT

**Milestone:** M003
**Written:** 2026-03-14

## UAT Type

- UAT mode: mixed
- Why this mode is sufficient: S01 is an entitlement-contract and enforcement slice, not a live billing-provider slice. The shipped acceptance boundary is a mix of seeded-but-real iOS/web runtime checks and the one-command verifier that exercises every mobile/web proof phase without false-green zero-test runs.

## Preconditions

- Work from the repository root: `/Users/solvely/Projects/AllMyCircles`.
- Xcode is installed and the iPhone 17 simulator runtime is available.
- `web-companion` dependencies are installed.
- No live Stripe or StoreKit account setup is required; this slice uses deterministic entitlement scenarios and contract fixtures.

## Smoke Test

Run `bash scripts/verify-m003-s01-entitlement-contract.sh`.

The slice basically works if all six phases pass, every phase reports executed tests greater than zero, and the final line is `M003 / S01 entitlement contract verification passed.`

## Test Cases

### 1. One-command slice verifier stays green

1. From repo root, run: `bash scripts/verify-m003-s01-entitlement-contract.sh`
2. Wait for all mobile and web phases to complete.
3. **Expected:** The script passes these phases with no zero-test false greens:
   - `AllMyCirclesTests/EntitlementSnapshotTests`
   - `AllMyCirclesTests/ContactLimitEnforcementTests`
   - `AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
   - `AllMyCirclesUITests/EntitlementAndContactLimitUITests`
   - `people-entitlement-continuity.test.js`
   - `people-workspace-entitlement.contract.tsx`
   And the script ends with `M003 / S01 entitlement contract verification passed.`

### 2. Free-at-limit iOS scenario blocks net-new create but preserves continuity

1. Run:
   `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests/testFreeAtLimitShowsBlockedCreateDiagnosticsWhilePeopleSurfaceStaysReachable`
2. Let the test launch the seeded free-at-limit app, open the People tab, and exercise recall/detail navigation.
3. **Expected:** Exactly 1 UI test executes and passes. The app shows the entitlement hero plus blocked-create code/message, still exposes the People recall field, still shows Jordan Builder in recent/recall results, and still reaches the person detail screen.

### 3. Paid and stale iOS entitlement states stay distinct

1. Run:
   `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests/testPaidScenarioShowsPlanStatusWithoutBlockedCreateBanner -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests/testStaleEntitlementShowsAttentionCodeAndLastRefreshContext`
2. Let the two seeded scenarios execute.
3. **Expected:** Both tests pass. The paid state shows plan status without the blocked-create banner. The stale state shows an entitlement attention card, a stable attention code, a last-refresh label, and still allows People recall to return Jordan Builder.

### 4. Web live entitlement continuity rejects malformed or unavailable truth explicitly

1. Run: `bash -lc "cd web-companion && npm test -- --runInBand people-entitlement-continuity.test.js"`
2. Review the test names and result summary.
3. **Expected:** 3 tests pass. Coverage includes explicit rejection of live snapshots that omit entitlement payloads, preservation of request-fresh/no-store fetch behavior, and structured backend-unavailable diagnostics instead of silent fallback plan defaults.

### 5. Web workspace keeps people, circles, and recall visible while over-limit creation is blocked

1. Run: `bash -lc "cd web-companion && npm test -- --runInBand people-workspace-entitlement.contract.tsx"`
2. Review the test names and result summary.
3. **Expected:** 2 tests pass. The rendered workspace projection shows plan/usage diagnostics and blocked-create state while leaving people, circles, and recall content visible for both free-at-limit and stale-entitlement scenarios.

## Edge Cases

### Missing entitlement payload from the backend

1. Run the web continuity contract: `bash -lc "cd web-companion && npm test -- --runInBand people-entitlement-continuity.test.js"`
2. **Expected:** The suite passes only if a missing entitlement payload fails with a structured invalid-payload error. It must not silently fall back to a guessed free plan.

### Stale entitlement snapshot at the free limit

1. Run the stale iOS selector:
   `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests/testStaleEntitlementShowsAttentionCodeAndLastRefreshContext`
2. **Expected:** The stale attention code and last-refresh context remain visible, existing People recall stays usable, and the stale free snapshot still enforces the over-limit create block.

### Verifier protects against false-green selectors

1. Run `bash scripts/verify-m003-s01-entitlement-contract.sh` after any test-target or wrapper change.
2. **Expected:** The script fails if any mobile selector reports `Executed 0 tests` or if a web run reports zero tests, so the slice cannot be closed on a harness false green.

## Failure Signals

- The slice verifier exits non-zero or prints `Executed 0 tests` for any phase.
- The free-at-limit iOS test loses the blocked-create code/message or can no longer reach recall/detail surfaces.
- The paid iOS scenario still shows a blocked-create banner.
- The stale iOS scenario loses its attention code or refresh metadata.
- The web continuity contract starts accepting snapshots with no entitlement payload.
- The web workspace contract hides people/circles/recall content when over limit instead of only blocking net-new create and premium actions.

## Requirements Proved By This UAT

- R009 — proves the authoritative 20-contact free-tier enforcement boundary, preserved access to existing data, and the paid-snapshot lift of the 21st-contact block.
- R022 — proves entitlement-aware web workspace continuity, visible plan diagnostics, and blocked-create messaging while people/circles/search remain readable.
- R023 — proves the shared backend-authenticated entitlement contract is rendered coherently across iOS and web at the contract/diagnostic layer.

## Not Proven By This UAT

- Real Stripe Checkout, Billing Portal, StoreKit purchase, and restore flows.
- Real provider-event reconciliation feeding the entitlement snapshot.
- All-contacts workspace queries, advanced search/filter depth, timeline views, bulk edit, or CSV export.
- Relationship-linked follow-up inbox creation, snooze, or complete flows.

## Notes for Tester

- This slice intentionally uses seeded entitlement scenarios rather than live billing accounts; that is the truthful proof boundary for S01.
- If simulator state gets noisy, rerun the named verifier rather than ad hoc commands first; it preboots the target simulator and catches zero-test regressions.
- When touching web data/render seams, update both the TypeScript sources and their runtime `.js` mirrors or the Node tests and custom server can drift apart.
