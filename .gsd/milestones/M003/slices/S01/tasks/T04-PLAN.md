---
estimated_steps: 4
estimated_files: 7
---

# T04: Add iOS entitlement status and blocked-create surfaces using seeded diagnostics

**Slice:** S01 — Entitlement truth and over-limit access contract
**Milestone:** M003

## Description

Turn the new entitlement contract into visible iOS product behavior by mirroring the existing sync-status pattern, seeding deterministic entitlement scenarios for UI proof, and showing blocked-create explanations without hiding existing people data.

## Steps

1. Add `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift` and `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift` patterned after the sync status surface, including badge text, account/authority labels, usage counts, refresh recency, and stable attention/failure details.
2. Extend `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, `AllMyCircles/App/UITestSeeder.swift`, and `AllMyCircles/App/AllMyCirclesApp.swift` with seeded free-at-limit, paid, and stale-entitlement scenarios plus any fake/live entitlement runtime selection needed for deterministic proof.
3. Wire `AllMyCircles/App/RootView.swift` and `AllMyCircles/Features/People/Views/PeopleHomeView.swift` so the user can see the entitlement panel, plan usage, and blocked-create copy directly in the real app shell and People workflows.
4. Make `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` pass using stable accessibility identifiers and seeded scenarios.

## Must-Haves

- [ ] The iOS UI exposes entitlement truth through durable, inspectable status surfaces patterned after Sync, not hidden debug-only state.
- [ ] The over-limit path shows explicit blocked-create explanation while leaving existing recent people, recall/search, and detail navigation usable.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests`

## Observability Impact

- Signals added/changed: User-visible entitlement badge, usage, refresh diagnostics, and failure details become persistent UI inspection surfaces in the app shell.
- How a future agent inspects this: Launch the seeded app scenarios and inspect `EntitlementStatusView`, PeopleHome blocked-create identifiers, and the entitlement UI suite.
- Failure state exposed: Stale entitlement, backend-unavailable, or over-limit conditions remain visible with codes and timestamps instead of collapsing into generic disabled controls.

## Inputs

- `T03` store and projection enforcement — the UI surfaces depend on real blocked-create and usage state.
- Existing sync-status view-model/view pattern from the preloaded context — this task mirrors that proven observability vocabulary for entitlement state.

## Expected Output

- `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift`, `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`, and `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — real iOS entitlement status and blocked-create behavior proven by UI tests.
