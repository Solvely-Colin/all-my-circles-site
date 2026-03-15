---
id: T02
parent: S02
milestone: M003
provides:
  - Conflict-free S01-aligned workspace seams plus target-wired S02 Swift/web proofs that now fail on real all-contacts, sync-contract, and continuity-auth gaps instead of merge artifacts.
key_files:
  - AllMyCircles/App/AllMyCirclesApp.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift
  - AllMyCircles.xcodeproj/project.pbxproj
  - scripts/verify-m003-s02-workspace.sh
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/src/support/renderPeopleSyncCompanion.js
key_decisions:
  - Preserved the S01 entitlement-rich people/circles/detail shell as the baseline across Swift views, authored TS pages, runtime JS helpers, and the local companion server while clearing merge artifacts.
patterns_established:
  - The S02 verifier now mirrors the explicit-simulator-bootstrap pattern used in S01 so targeted XCTest phases execute against a stable UDID instead of false-green or preflight-flake states.
observability_surfaces:
  - `bash scripts/verify-m003-s02-workspace.sh`, named XCTest/node:test phase output, and the existing structured S02 failure messages (continuity auth, invalid payload, no recentPeople fallback, missing workspace rows/timeline).
duration: 2h 20m
verification_result: passed
completed_at: 2026-03-15T10:49:00-04:00
blocker_discovered: false
---

# T02: Resolve conflicted workspace seams so the new proof runs against one baseline

**Removed merge artifacts across the workspace shell, repaired the Xcode/test wiring the new proofs depend on, and left the S02 verifier red only on real contract behavior gaps.**

## What Happened

I reconciled the planned Swift and web workspace seams to one S01-aligned baseline:

- `AllMyCirclesApp.swift` now keeps the shipped launch-configured in-memory/reset behavior.
- `PeopleHomeView.swift` keeps the embedded S01 entitlement status card and blocked-create/readability behavior.
- `PersonDetailView.swift` keeps the S01 hero/timeline/background composition and membership toggle behavior.
- `LiveEntitlementSnapshotClient.swift` is conflict-free and remains `@MainActor`-aligned with the rest of the app’s client/protocol seams.
- `renderPeopleSyncCompanion.{ts,js}` now match again and project the same entitlement-aware workspace shell.
- `web-companion` page/authored/runtime files that still carried workspace-area conflict markers (`app/(app)/people/page.tsx`, `app/(app)/circles/page.tsx`, `server.mjs`, `app/globals.css`) were normalized to the same S01 shell so authored TS and runnable JS no longer drift immediately after cleanup.

Once the merge markers were gone, the verifier surfaced additional baseline blockers that were no longer parser-related but still prevented truthful proof execution:

1. `RelationshipMemoryStore.swift` contained a duplicated entitlement helper block (`effectiveEntitlementSnapshot`, `entitlementGateFailure`, `persistEntitlementBlock`). I removed only the redundant copy.
2. `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` still had merge markers and was being compiled as a dependency of targeted XCTest runs. I cleared those markers.
3. The new S02 XCTest files added in T01 existed on disk but were not wired into `AllMyCircles.xcodeproj/project.pbxproj`, which caused zero-test false greens. I added:
   - file refs,
   - build-file refs,
   - Persistence/Sync group membership,
   - AllMyCirclesTests sources-phase membership.
4. `WorkspaceSyncContractTests.swift` had a compile-time argument-order mismatch against the current `SourceCaptureDraft` initializer. I fixed the test call so the proof compiles.
5. `scripts/verify-m003-s02-workspace.sh` was still using a shutdown-by-name simulator destination and was hitting the known `SBMainWorkspace` / preflight-check flake. I updated it to resolve the iPhone 17 simulator to a UDID, reset/boot it, and run Swift phases against the explicit destination before applying its zero-test guards.

After those repairs, the verifier reached real S02 failures instead of merge/parser/compiler ambiguity:

- `RelationshipMemoryWorkspaceProjectionTests` now executes 3 tests and fails because the 25-contact workspace fixture hits the S01 free-tier contact gate before the all-contacts proof can project its rows.
- `WorkspaceSyncContractTests` now executes 2 tests and fails on the intended missing workspace-grade sync contract fields / structured error passthrough.
- All three web phases still fail on the intended missing S02 behavior: continuity-token auth, invalid-payload rejection, all-contacts loader rows/query/selection state, and selected-person timeline projection.

## Verification

Commands run:

- `bash -lc "! rg -n '<<<<<<<|>>>>>>>|=======' AllMyCircles web-companion"`
- `rg -n '<<<<<<<|=======|>>>>>>>' AllMyCircles web-companion AllMyCirclesTests AllMyCirclesUITests AllMyCircles.xcodeproj`
- `node --check web-companion/server.mjs`
- `node --check web-companion/src/support/renderPeopleSyncCompanion.js`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests`
- `bash scripts/verify-m003-s02-workspace.sh`

Observed results:

- Merge-marker grep passed after cleanup.
- JS parser checks passed for the companion server and helper mirror.
- Direct targeted XCTest now executes real tests instead of returning a zero-test false green.
- `bash scripts/verify-m003-s02-workspace.sh` is still red overall, but now for real S02/runtime-proof reasons:
  - `swift: RelationshipMemoryWorkspaceProjectionTests` executes 3 tests and fails because the workspace fixture trips S01’s 20-contact entitlement gate.
  - `swift: WorkspaceSyncContractTests` executes 2 tests and fails because the sync payload is still missing organization/notes/interest/circle/encounter/source workspace context and still collapses 422 JSON bodies into `sync.live.transport.http_422`.
  - `web: people-live-workspace.test.js` executes 3 tests and fails on `Bearer userId` auth, incomplete-payload acceptance, and recentPeople-only search.
  - `web: people-workspace-query.contract.tsx` executes 2 tests and fails on missing `workspaceRows`, query/pagination/selection state, and empty-state diagnostics.
  - `web: people-workspace-timeline.contract.tsx` executes 3 tests with 1 pass / 2 fails, preserving the detail seam while still missing shared workspace row/timeline projection.

## Diagnostics

Future agents can inspect this baseline by:

- running `bash -lc "! rg -n '<<<<<<<|>>>>>>>|=======' AllMyCircles web-companion"` to confirm the runtime seams remain conflict-free,
- running `bash scripts/verify-m003-s02-workspace.sh` to get the named phase breakdown,
- noting that the verifier now uses an explicit simulator UDID bootstrap before Swift phases,
- reading the failure messages directly to see the remaining real S02 work:
  - entitlement-limit interaction on the all-contacts Swift fixture,
  - missing workspace-grade sync payload fields / structured 422 mapping,
  - continuity-token auth not yet used on the web live path,
  - loader/render output still anchored to `recentPeople` rather than a true all-contacts workspace projection.

## Deviations

I expanded beyond the six runtime files named in the task plan because the verifier still could not reach truthful S02 failures without additional baseline repair. Specifically, I also updated:

- `AllMyCircles.xcodeproj/project.pbxproj`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift`
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift`
- `scripts/verify-m003-s02-workspace.sh`

These were not feature changes; they were necessary to remove zero-test/configuration/simulator-launch ambiguity from the S02 proof path.

## Known Issues

- S02 runtime work is still outstanding.
- `RelationshipMemoryWorkspaceProjectionTests` currently fails because its 25-contact fixture collides with the S01 free-tier save gate before the all-contacts projection assertions can prove their intended behavior.
- `WorkspaceSyncContractTests` currently fails because `LiveSyncBackendClient` / sync payload generation still omit workspace-grade organization, notes, interest tags, circle memberships, encounter context, and source-capture references, and because 422 JSON errors are not yet preserved as structured failure codes/messages.
- The web live/query/timeline proofs still fail because the current web path continues to authenticate with `Bearer userId`, accept incomplete payloads, derive search from `recentPeople`, and omit all-contacts workspace/timeline projection.

## Files Created/Modified

- `AllMyCircles/App/AllMyCirclesApp.swift` — removed merge markers while keeping the launch-configured store setup used by shipped S01 behavior.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — restored one conflict-free People workspace shell with embedded entitlement status and blocked-create continuity.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — restored the S01 detail/timeline presentation without nested merge markers.
- `AllMyCircles/Features/Entitlements/Services/LiveEntitlementSnapshotClient.swift` — removed merge markers and kept the client/protocol on the app’s main-actor seam.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — removed a duplicated entitlement helper block that was blocking Swift compilation.
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — removed lingering merge markers in the UI-test dependency target.
- `AllMyCircles.xcodeproj/project.pbxproj` — cleaned conflict artifacts and wired the new S02 XCTest files into groups and the AllMyCirclesTests sources phase.
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — fixed the `SourceCaptureDraft` argument order so the new proof compiles.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — aligned the authored TS helper with the runnable JS helper on the entitlement-aware S01 workspace shell.
- `web-companion/src/support/renderPeopleSyncCompanion.js` — aligned the runnable helper with the TS-authored mirror.
- `web-companion/app/(app)/people/page.tsx` — removed workspace-shell merge markers while preserving the S01 plan-status / blocked-create web render.
- `web-companion/app/(app)/circles/page.tsx` — removed workspace-shell merge markers while preserving the S01 plan-status / blocked-create web render.
- `web-companion/server.mjs` — rewrote the local companion server to one conflict-free S01-aligned shell.
- `web-companion/app/globals.css` — restored the shared button/action-row styles needed by the S01 web shell.
- `scripts/verify-m003-s02-workspace.sh` — added explicit simulator UDID bootstrap and retained zero-test guards so the verifier reaches real S02 failures.
- `.gsd/milestones/M003/slices/S02/S02-PLAN.md` — marked T02 complete.
- `.gsd/STATE.md` — advanced the next action to T03.
