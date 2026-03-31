---
id: T05
parent: S01
milestone: M003
provides:
  - Web workspace entitlement panels, blocked-create and premium-gate messaging, plus a green slice closeout verifier across mobile and web
key_files:
  - web-companion/lib/data/people.ts
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/circles/page.tsx
  - web-companion/server.mjs
  - scripts/verify-m003-s01-entitlement-contract.sh
  - AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
key_decisions:
  - Fetch one companion snapshot per web request and derive plan badge, refresh diagnostics, blocked-create state, and feature-gate messaging from that shared projection instead of issuing separate helper reads.
  - Resolve the closeout simulator to a UDID, preboot it, and run xcodebuild selectors against that explicit destination so the slice verifier is repeatable instead of depending on flaky shutdown-by-name simulator launch behavior.
patterns_established:
  - Web people/circles/search surfaces should project entitlement truth from one request-scoped workspace loader so plan, blocked-create, and premium-gate copy cannot drift across cards on the same render.
  - Entitlement UI proof should wait on stable, user-visible detail-card identifiers (`personDetailIdentityHeroCard`) instead of brittle container roots when verifying over-limit continuity navigation.
observability_surfaces:
  - web-companion/lib/data/people.ts workspace loader and entitlement panel projection (`getCompanionWorkspaceData`, `planPanel`, `blockedCreate`, `featureGates`)
  - web-companion/src/support/renderPeopleSyncCompanion.ts and the People/Circles pages/server-rendered HTML surfaces
  - AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift plus AllMyCircles/Features/People/Views/PersonDetailView.swift detail identifiers
  - bash scripts/verify-m003-s01-entitlement-contract.sh
  - HTTP route checks against `web-companion/server.mjs` with an over-limit live entitlement payload
duration: 4h 30m
verification_result: passed
completed_at: 2026-03-14T18:23:00-04:00
blocker_discovered: false
---

# T05: Render web workspace entitlement panels, blocked-create messaging, and close slice verification

**Finished the web entitlement workspace, mirrored the contract into the runnable companion routes, closed the remaining iOS UI proof gap, and made the one-command S01 verifier pass end to end.**

## What Happened

I extended the web companion data seam so request-scoped workspace reads carry the same entitlement truth that iOS projects: `web-companion/lib/data/people.ts` / `.js` now expose a shared `getCompanionWorkspaceData` loader that fetches one snapshot per request and derives a structured `planPanel`, `blockedCreate`, and `featureGates` projection from the backend-authenticated entitlement snapshot. That projection includes badge text, usage copy, refresh labels, stale/attention details, blocked-create reason codes, and premium workflow lock state.

I updated `renderPeopleSyncCompanion` to consume that shared workspace loader so the executable contract harness now sees entitlement metadata, blocked-create state, and feature gates alongside recent people, circles, recall, and detail navigation. This made the existing web workspace entitlement contract go green without inventing a separate test-only projection path.

I rewired both `web-companion/app/(app)/people/page.tsx` and `web-companion/app/(app)/circles/page.tsx` (plus their `.js` runtime mirrors and `server.mjs`) to render visible entitlement surfaces in the shipped web companion. The People route now shows plan status, refresh/attention copy, a disabled Add contact control plus upgrade messaging when free-tier creation is blocked, and keeps recent people, recall results, and circles visible. The Circles route now mirrors the same entitlement badge/refresh surface while showing blocked-create state and disabled export/bulk controls from the same feature-gate metadata.

I added the matching button/layout styling in `web-companion/app/globals.css` so these controls render as durable workspace surfaces instead of raw text, and I exercised the actual runnable web companion over HTTP in two modes: the normal seeded route, and an over-limit live route backed by a temporary JSON entitlement fixture server. The over-limit route confirmed that the real server-rendered People and Circles pages show `Free • 20 / 20 contacts`, stale-attention diagnostics, `entitlement.contact_limit.exceeded`, a disabled Add contact button, and disabled premium actions while preserved people/circle/search reads remain visible.

Closing the slice required one more iOS proof fix that T04 had left red. I hardened the entitlement UI suite by waiting for the stable `personDetailIdentityHeroCard` detail identifier instead of a brittle container-level `personDetailView` assertion, and I wrapped `PersonDetailView` in a stable outer container so the detail surface remains explicit for future inspection. That turned the last failing entitlement UI test green.

Finally, I finished the slice verifier itself. `scripts/verify-m003-s01-entitlement-contract.sh` now resolves the iPhone 17 simulator to a UDID, preboots it, runs all mobile phases against the explicit simulator destination, and cleans up its temp logs without tripping `set -u`. With that change, the full mobile unit/UI and web entitlement contract list passes from the single closeout command.

## Verification

Passed targeted web proof:
- `cd web-companion && npm test -- --runInBand people-workspace-entitlement.contract.tsx`
- `cd web-companion && npm test -- --runInBand people-entitlement-continuity.test.js`

Passed targeted iOS proof after the final UI/detail assertion fix:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests`

Exercised the runnable web companion routes with real HTTP checks:
- Started `web-companion/server.mjs` on `http://127.0.0.1:3100` and verified People/Circles HTML includes plan badge, premium gate messaging, and preserved people/circle/search content.
- Started a temporary live entitlement fixture on `http://127.0.0.1:4100` plus `web-companion/server.mjs` on `http://127.0.0.1:3101` with `WEB_COMPANION_SEED=live-continuity AMC_WEB_CONTINUITY_RUNTIME=live AMC_WEB_CONTINUITY_URL=http://127.0.0.1:4100`, then verified the real routes show:
  - `Free • 20 / 20 contacts`
  - `entitlement.snapshot.stale`
  - `Reason code: entitlement.contact_limit.exceeded`
  - disabled `Add contact`, `Export workspace`, and `Bulk organize` controls
  - preserved `Jordan Lee` / `Builders` / recall content

Passed slice closeout command:
- `bash scripts/verify-m003-s01-entitlement-contract.sh`

That final command ran green for:
- `AllMyCirclesTests/EntitlementSnapshotTests`
- `AllMyCirclesTests/ContactLimitEnforcementTests`
- `AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests`
- `AllMyCirclesUITests/EntitlementAndContactLimitUITests`
- `web-companion/src/__tests__/people-entitlement-continuity.test.js`
- `web-companion/src/__tests__/people-workspace-entitlement.contract.tsx`

## Diagnostics

Future agents can inspect the shipped entitlement workspace through:
- `web-companion/lib/data/people.ts` / `.js` — `getCompanionWorkspaceData`, `planPanel`, `blockedCreate`, `featureGates`, and the single-snapshot derivation path
- `web-companion/src/support/renderPeopleSyncCompanion.ts` / `.js` — executable entitlement projection surface used by the web contract tests
- `web-companion/app/(app)/people/page.tsx` and `web-companion/app/(app)/circles/page.tsx` — real route-level plan/blocked-create rendering
- `web-companion/server.mjs` — runnable HTML companion surface for manual route inspection
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — the final free-at-limit / paid / stale iOS continuity proof
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — stable person detail identifiers used by entitlement continuity UI proof
- `bash scripts/verify-m003-s01-entitlement-contract.sh` — one-command slice diagnosis / closeout surface

## Deviations

- I updated `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` and `AllMyCircles/Features/People/Views/PersonDetailView.swift` even though they were not listed in the T05 file list. This was necessary because the slice verifier exposed one remaining real red assertion from T04, and S01 could not be truthfully closed until the last entitlement UI proof passed.
- I also updated `web-companion/server.mjs` and `web-companion/app/globals.css` in addition to the task-plan file list so the runnable web companion—not only the page render helpers/tests—shows the shipped entitlement surfaces during real route verification.

## Known Issues

None.

## Files Created/Modified

- `web-companion/lib/data/people.ts` — added the shared request-scoped workspace loader and web entitlement panel / blocked-create / feature-gate projection types and derivation logic.
- `web-companion/lib/data/people.js` — mirrored the runtime JS data loader/projection changes used by Node tests and the custom server.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — projected entitlement, plan panel, blocked-create state, and feature gates into the executable workspace harness.
- `web-companion/src/support/renderPeopleSyncCompanion.js` — mirrored the runtime JS harness changes.
- `web-companion/app/(app)/people/page.tsx` — rendered plan status, blocked-create messaging, preserved recent people/recall/circles, and premium gate surfaces in the real People route.
- `web-companion/app/(app)/people/page.js` — updated the runtime People page loader to use the shared workspace projection.
- `web-companion/app/(app)/circles/page.tsx` — rendered matching entitlement, blocked-create, and locked premium controls while keeping circles and recall visible.
- `web-companion/app/(app)/circles/page.js` — updated the runtime Circles page loader to use the shared workspace projection.
- `web-companion/app/globals.css` — added durable button/action-row styling for the new workspace controls.
- `web-companion/server.mjs` — mirrored the shipped People/Circles entitlement surfaces into the runnable custom server HTML.
- `scripts/verify-m003-s01-entitlement-contract.sh` — preboots/resolves the simulator by UDID, runs the full phase list against the explicit destination, and cleans up temp logs safely under `set -u`.
- `AllMyCirclesUITests/People/EntitlementAndContactLimitUITests.swift` — switched the last free-at-limit continuity assertion to the stable detail hero identifier so the final iOS entitlement UI proof is truthful and deterministic.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — wrapped the detail screen in a stable outer container while preserving the detail hero identifier used by UI proof.
- `.gsd/DECISIONS.md` — recorded the shared web workspace entitlement projection boundary and the simulator-preboot verification choice.
- `.gsd/milestones/M003/slices/S01/S01-PLAN.md` — marked T05 complete.
- `.gsd/STATE.md` — advanced state from executing T05 to the next milestone action after S01 closeout.
