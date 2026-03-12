# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports **R019, R020, and R021**. The codebase is already partially prepared for this slice: both iOS and web now have a shared Bento direction in place, with reusable mobile primitives (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and reusable web primitives (`BentoShell`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`). This means S04 should **not** invent a new visual system. It should instead finish the milestone by applying the existing Bento system consistently across the specific M002 proof surfaces: mobile capture launcher/review/detail/sync and the web companion people/circles/detail routes.

The main risk is that S04 can easily devolve into “looks nicer” work without retiring the remaining milestone proof caveats. The strongest existing truthful proof surface is still `scripts/verify-s01-live-continuity.sh`, while targeted `xcodebuild -only-testing` remains fragile and can still report false-green `Executed 0 tests`. So S04 research points to a dual closeout strategy: **(1)** complete the cross-surface Bento refresh using the already-shipped primitives and trust surfaces, and **(2)** assemble milestone proof around the executed continuity script plus carefully chosen mobile/web assertions that target real accessibility/test IDs rather than selector-path assumptions.

## Recommendation

Take a **reuse-first, proof-coupled** approach:

1. **Reuse the existing Bento token/component layer** on both platforms rather than restyling screens ad hoc.
2. **Limit S04 surface area to the true M002 touched flows** already established by S01–S03:
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and any recovery/recall surfaces needed for milestone proof.
   - web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`, plus shared Bento shell/primitives/CSS.
3. **Use existing persisted truth surfaces as the design content model** instead of inventing new view-local summaries:
   - draft import trust and match trust in `DraftReviewView`
   - saved merge/source continuity in `PersonDetailSnapshot`
   - sync diagnostics in `SyncStatusViewModel` and the web `SyncPanel`
4. **Treat assembled milestone proof as part of the deliverable**, not a postscript. S04 should close with a truthful command set that explicitly distinguishes:
   - real executed hosted continuity proof (`scripts/verify-s01-live-continuity.sh`)
   - mobile UI proof that uses stable identifiers and class-name targets known to execute
   - web proof against the existing App Router/server-side read-model seams

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/bento-*.tsx` + `web-companion/app/globals.css` | These already encode the warm Bento palette, card hierarchy, spacing, pills, and panels. Reusing them keeps mobile and web aligned. |
| Draft review trust presentation | `DraftReviewView` existing split between “Import trust” and “Match trust” | S03 already made this separation explicit and testable; S04 should refine hierarchy and tone, not collapse or replace it. |
| Saved merge/source proof surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` rendered by `PersonDetailView` and web `getPersonDetail` routes | The persisted/projection boundary is already the truthful saved-memory surface for merged history and source continuity. |
| Web app frame and hero hierarchy | `BentoAppFrame`, `BentoShell`, and `BentoSectionHeader` | These give the companion a coherent premium shell without bypassing route/data seams. |
| Sync attention styling | `SyncStatusView` + `SyncStatusViewModel`, and web `SyncPanel` rendered via people/circles routes | Existing diagnostics are already truthful and user-adjacent. S04 should improve presentation, not invent parallel diagnostics. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal executed proof surface in M002 and already reports mobile/web/smoke phases separately. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative mobile palette, spacing, radii, confidence colors, and status tones. S04 should extend within this token set rather than introduce new one-off constants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical mobile card/section/field-surface primitives. Use these for any additional styling changes so screens remain visually related.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento cards and a warm launcher hierarchy. Strong candidate for final premium polish because it is the front door to all M002 ingestion paths.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — primary M002 trust surface. Already contains explicit sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness with stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory truth surface for merge continuity, encounter timeline, source captures, and memberships. S04 should use this rather than a new detail presentation layer.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — existing premium-ish sync screen with Bento cards and failure details. Important because R019/R020 support depends on visible sync truth, not hidden retries.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — includes recovery, recall, recent-people, and result rows, and exposes the `recoveredDraftRow` identifier tied to the unresolved relaunch recovery proof area.
- `web-companion/components/bento-shell.tsx` — canonical web app frame and shell. Keeps the companion in a single warm Bento language.
- `web-companion/components/bento-primitives.tsx` — shared web cards, pills, section headers, panels, and timeline primitives. Reuse for any additional route polish.
- `web-companion/app/globals.css` — authoritative web Bento tokens, type choices, surface radii, halo effects, and panel/grid primitives. Central place for web Bento refinements.
- `web-companion/app/(app)/people/page.tsx` — current companion overview that already carries sync state, recent people, and search hits through the read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — current person-detail route that preserves source continuity and timeline detail from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — current circle hierarchy route that already advertises it shares the same Bento shell as people/detail.
- `web-companion/lib/data/people.ts` — authoritative read-model seam for seed/live selection and companion snapshots. S04 should preserve this boundary instead of fetching directly from UI routes.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity failure surface with structured error codes like `sync.live.config_missing` and `sync.live.continuity_unavailable`.
- `scripts/verify-s01-live-continuity.sh` — durable integrated proof command to reuse in S04 acceptance.

## Constraints

- **S04 owns R024 but only supports R019/R020/R021.** It must not claim to re-own live backend wiring or matching architecture; it should assemble and prove the already-shipped work.
- **Local-first remains non-negotiable.** Styling work cannot make account/backend presence a prerequisite for useful capture.
- **The truthful hosted boundary is still narrow.** S01 explicitly proved hosted continuity on the supported contact/source-capture seam, not a broad full-entity hosted sync claim.
- **Web pages must stay on the existing read-model/auth seams.** Continue routing through `protectAppRoute`, `getRecentPeople`, `getCircles`, `getPersonDetail`, and `getSyncPanel`.
- **Do not collapse trust surfaces.** S03 deliberately separated import trust from match trust in `DraftReviewView`; S04 should preserve that distinction visually and semantically.
- **Do not flatten saved merge/source continuity.** Person detail must continue exposing merge outcomes and multiple source captures, not simplify them into decorative copy.
- **Targeted mobile UI proof is still unreliable by selector path.** Some `xcodebuild -only-testing` invocations can still succeed with `Executed 0 tests`, so proof must use commands known to execute real tests or explicitly document when a selector shape is untrustworthy.
- **The unresolved relaunch recovery gap is still real.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the known red area from S01 and should shape S04 risk management.

## Common Pitfalls

- **Ad hoc Bento restyling** — Avoid per-screen one-off colors, paddings, or card treatments. Use `BentoTheme` and `globals.css` primitives, otherwise the milestone will look superficially refreshed but systemically inconsistent.
- **Design-only proof claims** — Avoid closing S04 on screenshots or prose. Couple every “premium refresh” claim to shipped components/routes/views and explicit verification.
- **Breaking stable identifiers while polishing UI** — Many current proof surfaces depend on `accessibilityIdentifier` and `data-testid` hooks such as `draftReviewTitle`, `draftMatchCandidateCard_*`, `personDetailSourceCaptureRow_*`, `syncStatusBadge`, and `recoveredDraftRow`. Preserve these or replace them deliberately with updated proof.
- **Bypassing persisted truth surfaces** — Avoid recomputing merge/source summaries in views. The store/view-model/read-model seams are already the durable source of truth.
- **Using class-path-only Xcode selectors as milestone proof** — The repo history shows these can false-green with 0 executed tests. Prefer direct class-name targets or broader commands that are known to run.
- **Letting web styling drift from mobile tokens** — The web `globals.css` token set is already clearly mapped to the same warm Bento palette as `BentoTheme`. Keep them intentionally aligned.

## Open Risks

- The unresolved relaunch recovery failure from S01 may still block a clean “assembled milestone proof” if S04 depends on that exact path without replacing it with stronger truthful proof.
- R020 is still vulnerable because targeted iOS selector execution remains fragile even after S03; S04 must be explicit about which proof commands truly executed.
- The web companion’s Bento frame is consistent, but the current routes are still overview/detail/circles only. If S04 overreaches into new workspace scope, it risks bleeding into M003.
- The current Bento layer is warm and coherent, but some surfaces may still feel “componentized” rather than editorial/premium unless S04 improves hierarchy, emphasis, and cross-screen composition without breaking test hooks.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router | `vercel-react-best-practices` | installed (adjacent, relevant to web companion patterns/perf) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright / browser verification | `playwright-dev` | installed (dev/tooling oriented) |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Frontend visual design | `frontend-design` | installed |

## Sources

- M002 roadmap defined S04 as the slice that must prove the assembled milestone and Bento-guided refresh across touched mobile and web surfaces. (source: preloaded `.gsd/milestones/M002/M002-ROADMAP.md`)
- M002 context identified Bento-guided premium refresh, live continuity, and stable proof as the completion bar and risk bundle for the milestone. (source: preloaded `.gsd/milestones/M002/M002-CONTEXT.md`)
- Decisions D032, D034, D035, D037, D043, D044, D045, D047 constrain S04 to a Bento refresh attached to real product surfaces, using preserved live/test seams and persisted trust surfaces rather than ad hoc replacements. (source: preloaded `.gsd/DECISIONS.md`)
- `BentoTheme.swift` and `BentoCard.swift` show that mobile already has an established Bento token/primitives layer to extend. (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- `CaptureHomeView.swift`, `DraftReviewView.swift`, `PersonDetailView.swift`, and `SyncStatusView.swift` are the main iOS M002 user-facing surfaces already wired to Bento styling and stable accessibility identifiers. (source: those SwiftUI files)
- `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/globals.css` show a parallel Bento shell/token layer already in place on the web companion. (source: those web files)
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` are the current web Bento routes that should form the web half of assembled S04 proof. (source: those route files)
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` confirm that web live continuity still depends on the existing read-model seam and structured live-error boundary. (source: those data files)
- S01 forward intelligence established `scripts/verify-s01-live-continuity.sh` as the most trustworthy continuity proof and recorded the remaining relaunch/UI selector fragility that S04 must not ignore. (source: preloaded `S01-SUMMARY.md`)
- S02 and S03 forward intelligence established imported-source provenance, explicit trust cues, persisted draft match state, and projected person-detail snapshots as the correct truth surfaces for any S04 visual/proof work. (source: preloaded `S02-SUMMARY.md`, `S03-SUMMARY.md`)
