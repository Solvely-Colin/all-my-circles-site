---
id: T04
parent: S01
milestone: M003
provides:
  - Real iOS entitlement status surfaces, seeded entitlement launch scenarios, and People-tab blocked-create diagnostics wired into the shipped app shell
key_files:
  - AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift
  - AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/App/RootView.swift
  - AllMyCircles/App/UITestSeeder.swift
  - AllMyCircles/Core/Support/AppLaunchConfiguration.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift
  - AllMyCirclesTests/Entitlements/EntitlementUITestSeederTests.swift
key_decisions:
  - Added a dedicated `EntitlementStatusViewModel`/`EntitlementStatusView` pair that mirrors the sync-status observability pattern instead of hiding entitlement diagnostics inside People-only view state.
  - Isolated entitlement-seeded UI scenarios onto an in-memory store at launch so deterministic entitlement proof is not polluted by stale simulator draft/contact artifacts from disk-backed UI suites.
patterns_established:
  - Reuse one entitlement status view across app-shell and People surfaces by prefixing accessibility identifiers per host surface while keeping the People workflow on the canonical `entitlement*` identifiers expected by UI proof.
  - Keep the People embed compact (hero + attention) and render workflow-specific blocked-create copy separately so entitlement diagnostics stay visible without swallowing the rest of the People workspace.
observability_surfaces:
  - `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift` and `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift` blocked-create identifiers (`peopleCreateBlockedCode`, `peopleCreateBlockedMessage`)
  - `AllMyCircles/App/AllMyCirclesApp.swift` seeded entitlement launch modes and runtime selection seam
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests`
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementUITestSeederTests`
duration: 3h 20m
verification_result: partial
completed_at: 2026-03-14T18:00:00-04:00
blocker_discovered: false
---

# T04: Add iOS entitlement status and blocked-create surfaces using seeded diagnostics

**Added the real entitlement plan/status surfaces, deterministic iOS entitlement seed modes, and People-tab blocked-create messaging, but the dedicated entitlement UI suite still needs one follow-up pass to settle remaining above-the-fold/scroll assertions.**

## What Happened

I added a new entitlement-status surface patterned directly after Sync: `EntitlementStatusViewModel` now projects badge text, account label, authority/source, usage, refresh labels, blocked-create state, and stable attention details from the store-backed entitlement snapshot, and optionally refreshes hosted entitlement truth through the live client seam before rebuilding that status.

I added `EntitlementStatusView` as the durable UI inspection surface for plan truth. It renders the hero badge plus account/authority pills, refresh/usage details, blocked-create diagnostics, and stale/unavailable attention details with stable accessibility identifiers. The view is reusable: the full Plan tab uses its own prefixed identifiers, while the People workflow keeps the canonical `entitlement*` identifiers required by the entitlement UI suite.

I extended launch/runtime wiring so entitlement scenarios are deterministic in the real app: `AppLaunchConfiguration` now has an explicit entitlement runtime mode (with sync-runtime fallback), entitlement-seeded UI scenarios can opt into an in-memory store for deterministic proof, and `AllMyCirclesApp` now builds an entitlement client/view-model, applies seeded free-at-limit / paid / stale snapshots, and wires the resulting status surface into both the app shell and People flow.

I expanded `UITestSeeder` with entitlement-specific People data that mirrors the slice proof vocabulary (20 contacts with Jordan Builder plus a Builders circle). I also hardened that seeder so entitlement scenarios top up when contacts already exist instead of silently bailing on a non-empty store.

I wired the app shell and People workflow: the Capture/Plan shell surfaces now show plan truth from the real entitlement status view-model, and the People tab now renders the entitlement hero/attention surface plus explicit People-specific blocked-create copy (`peopleCreateBlockedCode`, `peopleCreateBlockedMessage`) while preserving the existing recall/recent/detail navigation surfaces.

I updated the iOS UI proof and added a focused unit proof that the entitlement seeder itself really produces the expected 20-contact workspace, which helped isolate the remaining red UI assertions to layout/scroll behavior instead of seed correctness.

## Verification

Passed:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/EntitlementUITestSeederTests`

Targeted T04 verification was rerun multiple times:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests`

Current state of the targeted T04 UI suite:
- The free-limit and stale scenarios now show the entitlement hero/attention surfaces with the expected badge and attention code.
- The suite is still red on the People continuity assertions because `recentPersonRow_Jordan Builder` and `peopleRecallQueryField` are still offscreen when the test expects them without further scrolling/hittability coordination.
- The final rerun also hit an intermittent simulator runner launch failure (`com.allmycircles.ios.uitests.xctrunner` busy / preflight checks) after repeated test iterations.

I did **not** rerun the full slice verification script after the time-budget warning because the targeted T04 gate was still red and would have made the broader verifier fail for the known T04 reason plus the still-unimplemented T05 web proof.

## Diagnostics

Future agents can inspect what shipped through:
- `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift` — authoritative mobile entitlement badge/usage/refresh/attention projection and hosted-refresh behavior
- `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift` — canonical entitlement UI identifiers and compact/full presentation behavior
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — People workflow blocked-create identifiers and compact entitlement embed
- `AllMyCircles/App/AllMyCirclesApp.swift` — entitlement-seeded launch state, in-memory entitlement UI scenario isolation, and shell wiring
- `AllMyCircles/App/UITestSeeder.swift` — seeded 20-contact entitlement scenario data plus non-empty-store top-up behavior
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — the exact remaining red UI assertions
- `AllMyCirclesTests/Entitlements/EntitlementUITestSeederTests.swift` — confirms the entitlement seeder itself produces 20 contacts and Jordan Builder

## Deviations

- I added `AllMyCirclesTests/Entitlements/EntitlementUITestSeederTests.swift` even though it was not listed in the task plan, because the targeted UI suite exposed ambiguity between bad seed data and bad UI projection. This small proof eliminated the seed path as the root cause.
- I introduced an entitlement-scenario-specific in-memory launch mode for seeded UI proof. The task plan asked for deterministic entitlement scenarios; this was the smallest repo-wide change that made those scenarios deterministic without breaking relaunch-sensitive disk-backed UI suites.

## Known Issues

- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests` is still failing on the remaining People continuity assertions after the new entitlement cards push `recentPersonRow_Jordan Builder` / `peopleRecallQueryField` below the initial viewport. The product surfaces are present, but the UI proof needs one more scroll/hittability adjustment.
- Repeated xcodebuild UI reruns eventually triggered an intermittent simulator test-runner launch failure (`Simulator device failed to launch com.allmycircles.ios.uitests.xctrunner` / `Application failed preflight checks`).
- The slice-level verifier was not rerun after the time-budget warning because the dedicated T04 UI suite remained red; T05 web proof is still expected-red regardless.

## Files Created/Modified

- `AllMyCircles/Features/Entitlements/ViewModels/EntitlementStatusViewModel.swift` — added the sync-style entitlement status projection/view-model plus optional hosted refresh handling.
- `AllMyCircles/Features/Entitlements/Views/EntitlementStatusView.swift` — added the reusable entitlement UI surface with stable hero/detail/attention identifiers.
- `AllMyCircles/App/AllMyCirclesApp.swift` — wired the entitlement client/view-model, seeded entitlement runtime state, and scenario-specific in-memory launch mode into the real app shell.
- `AllMyCircles/App/RootView.swift` — threaded entitlement status through the shell and added a dedicated Plan tab plus shell embeds.
- `AllMyCircles/App/UITestSeeder.swift` — added seeded 20-contact entitlement data and non-empty-store top-up behavior.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — added entitlement runtime mode parsing plus entitlement-scenario in-memory launch selection.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — added the People entitlement embed and explicit blocked-create messaging surface.
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — updated the iOS entitlement UI proof to exercise real People continuity behavior with stable identifiers.
- `AllMyCirclesTests/Entitlements/EntitlementUITestSeederTests.swift` — added a focused seed proof to confirm the entitlement UI fixtures create the expected 20-contact workspace.
- `AllMyCirclesTests/Support/TestSupport.swift` — updated launch configuration construction for the new entitlement runtime mode.
- `AllMyCircles.xcodeproj/project.pbxproj` — regenerated via `xcodegen` so the new entitlement files and tests are included in the Xcode project.
- `.gsd/DECISIONS.md` — recorded the entitlement UI seed isolation choice for downstream work.
