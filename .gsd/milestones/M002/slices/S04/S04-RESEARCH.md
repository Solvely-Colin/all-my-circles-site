# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase is already partway through a Bento refresh: the iOS capture, review, people, detail, and sync surfaces now share a real `BentoTheme` token layer plus reusable SwiftUI primitives (`BentoCard`, `BentoSection`, `BentoFieldSurface`). The web companion also already has a parallel Bento shell (`BentoAppFrame`, `BentoShell`, `bento-primitives.tsx`, `globals.css`) wired onto the existing `people` / `circles` / `person detail` read-model seams. That means S04 should **not** invent a new design system; it should finish the milestone by tightening consistency, closing obvious shell mismatches, and proving the assembled flows against the already-established mobile/backend/web contracts.

The highest-value S04 path is to treat the milestone as an **assembly and polish slice**, not a greenfield redesign. On iOS, the touched M002 flows already read like Bento surfaces but still sit inside a non-Bento `RootView` wrapper and uneven navigation chrome, which risks making the milestone look only partially refreshed. On web, the Bento visual shell is strong, but it currently reads from fixed demo sessions/seeds inside the route modules, so S04 proof must stay honest: style and proof should continue using the real `protectAppRoute` / `getRecentPeople` / `getPersonDetail` / `getCircles` / `getSyncPanel` / live-continuity seams rather than introducing a screenshot-only presentation layer that bypasses runtime truth.

## Recommendation

Take a **reuse-first Bento completion strategy**:

1. **Use the existing token/component layers as the only styling foundation** on both platforms.
2. **Refresh only the real M002-touched surfaces**: iOS capture launcher, draft review, people/recovery/recall, saved person detail, sync status; web people overview, person detail, circles, and shared app shell.
3. **Finish the shell-level consistency work** that currently undermines the premium feel, especially iOS root composition and any non-Bento wrapper/chrome around already-refreshed content.
4. **Prove assembled milestone behavior through existing truthful seams**: `scripts/verify-s01-live-continuity.sh` for live continuity, the S02/S03 capture UI tests for touched mobile review flows, and web companion contract/integration tests on the current node-based test runner.
5. **Do not promise that S04 resolves the lingering Xcode targeted-selector false-green quirk unless execution proof actually changes.** If the quirk remains, milestone proof must be explicit about which commands executed real tests versus which selector shapes remain untrustworthy.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | The palette already matches `DESIGN_DIRECTION.md`; adding a second token set would fragment the milestone refresh. |
| Reusable iOS premium card/section treatment | `BentoCard`, `BentoSection`, `BentoFieldSurface` | These already power the touched mobile flows and preserve a shared hierarchy/testability pattern. |
| Web shell/layout hierarchy | `web-companion/components/bento-shell.tsx` and `bento-primitives.tsx` | The companion pages already share a premium frame, hero, panel, pill, and metric vocabulary. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the most truthful executed integration surface in M002 and already reports mobile/web/smoke phases separately. |
| Saved-memory truth for merge/source detail | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` | S03 established this as the correct inspection surface; S04 should style/project it, not re-derive from raw store internals. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token layer; already mirrors the warm paper / evergreen / support / warm palette in `DESIGN_DIRECTION.md`.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS premium surface primitives; use for hero, section, and field surfaces instead of ad hoc backgrounds.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already strongly Bento-aligned; good pattern for hero + launcher + compact entry grid.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — real M002 review surface with separate import trust and match trust cards; S04 should preserve this separation while refining hierarchy only.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento cards/sections for recovery, recall, and recent/results shells; likely S04 target for polish rather than re-architecture.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — S03 truth surface for merged history, source continuity, and memberships; S04 should keep stable identifiers while improving premium composition.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already styled with Bento cards and pills; use this as the sync-side benchmark for visual consistency and failure visibility.
- `AllMyCircles/App/RootView.swift` — currently the biggest iOS visual mismatch. It still wraps `CaptureHomeView` inside a plain `VStack` with bootstrap/debug text and a basic `TabView` shell, which can dilute the premium Bento feel even when child screens are refreshed.
- `web-companion/components/bento-shell.tsx` — authoritative web shell pattern; preserves a shared app frame, topbar, hero layout, and shell spacing.
- `web-companion/components/bento-primitives.tsx` — reusable web list/panel/metric/pill/timeline primitives; extend these rather than adding page-local special cases.
- `web-companion/app/globals.css` — authoritative web token and primitive styling; already encodes the Bento palette and restrained material language.
- `web-companion/app/(app)/people/page.tsx` — good example of Bento metrics + read-model continuity copy, but note it currently seeds itself with a fixed demo session and query.
- `web-companion/app/(app)/people/[id]/page.tsx` — person-detail composition already fits the S03 saved-memory truth surface and should remain tied to `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — circles shell already matches the Bento direction and should be refined through shared primitives, not rewritten.
- `web-companion/lib/data/people.ts` — authoritative web read-model seam. S04 must keep this seam intact for proof and avoid styling-only adapters.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity error/read boundary. Proof copy and tests should continue asserting structured continuity failures here.
- `web-companion/lib/auth/session.ts` — authoritative route-protection seam; web refresh work should not weaken auth/session truth for prettier route demos.

## Constraints

- **R024 is owned by S04, but it must stay attached to real touched workflows.** `DESIGN_DIRECTION.md` explicitly favors restraint, semantic hierarchy, and limited accent use over flashy gradients or decorative churn.
- **Do not replace the existing local-first / live-runtime seams.** S01 decision D034 requires preserving fake/seed implementations alongside live adapters.
- **Do not bypass the read-model contract on web.** People/circles/detail routes must keep reading via `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and `protectAppRoute`.
- **Do not collapse trust surfaces for convenience.** S03 decision D047 requires import trust and match trust to remain separate review surfaces.
- **Stable identifiers remain part of the product contract.** `DraftReviewView`, `PersonDetailView`, `PeopleHomeView`, and `SyncStatusView` expose many UI-test identifiers; Bento polish must preserve them.
- **The lingering R020 proof caveat still matters.** S01/S03 both report that some targeted `xcodebuild -only-testing` invocations can succeed with `Executed 0 tests`; S04 cannot claim this is fixed unless proof changes materially.
- **The unresolved scan-draft relaunch regression is still real.** S01’s `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains a milestone-level risk if S04 wants assembled proof without caveat.
- **Web routes currently use fixed route-local session/seed values in their default exports.** That is acceptable for local authored/demo rendering, but milestone proof should remain tied to the tested seam rather than assuming those page defaults equal production auth wiring.

## Common Pitfalls

- **Mistaking “already Bento-ish” for “milestone complete.”** Many child views are refreshed, but `RootView.swift` still presents non-premium bootstrap/debug chrome. Finish shell composition, not just cards inside screens.
- **Introducing a second styling vocabulary on web.** The companion already has `BentoShell` and `bento-primitives`; page-local custom wrappers will make the refresh feel inconsistent fast.
- **Breaking test anchors while polishing.** `draftMatchSectionTitle`, `draftFinalizeButton`, `personDetailMergeOutcome`, `syncStatusBadge`, `recoveredDraftRow`, and similar identifiers are part of real proof surfaces.
- **Weakening truthful proof by leaning on screenshots only.** S04 needs milestone-close evidence, so visual polish must still ride on existing executable seams and regression commands.
- **Over-claiming R020 closure.** Unless the targeted-selector quirk and/or relaunch regression are actually retired, milestone documentation should truthfully separate “premium refresh shipped” from “all UI-proof caveats fully eliminated.”
- **Restyling away trust semantics.** Import diagnostics, merge ambiguity, sync failure summaries, and saved source continuity are product trust surfaces, not clutter to hide for aesthetics.

## Open Risks

- The biggest milestone risk is that S04 could ship a credible visual refresh but still inherit the unresolved S01/S03 verification caveat, leaving R020 only partially proven at milestone close.
- The iOS root shell may still feel prototype-like if `RootView.swift` keeps bootstrap/debug labels prominent above the real Capture flow.
- Web proof could become misleading if refreshed pages rely too heavily on route-local hardcoded session/seed values instead of the tested read-model/runtime seams.
- If S04 broadens scope into a full design-system rewrite, it risks destabilizing already-green S02/S03 flows without materially improving milestone proof.
- Cross-platform token drift is still possible: iOS and web share the same intended palette, but there is no single generated token source, so manual divergence can creep in.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Web UI / product styling | `frontend-design` | installed |
| Component systems | `building-components` | installed |
| Tailwind / design systems | `tailwind-design-system` | installed but likely not directly relevant because the web companion uses custom CSS, not Tailwind |
| Next.js App Router | `vercel-react-best-practices` | installed and relevant for route/component review |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Playwright / browser proof | `playwright-dev` | installed but only indirectly relevant because current web proof is node-test-first, not browser-E2E-first |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Bento design goals, palette, and restraint rules (source: local repo `DESIGN_DIRECTION.md`)
- Existing mobile Bento token layer and primitives (source: local repo `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Current M002 mobile touched surfaces already using Bento composition (source: local repo `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Current iOS shell mismatch and composition boundary (source: local repo `AllMyCircles/App/RootView.swift`)
- Existing web Bento shell, primitives, and tokens (source: local repo `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Current web M002-touched route composition (source: local repo `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Authoritative web data/auth/live continuity seams to preserve during refresh (source: local repo `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/auth/session.ts`)
- Milestone ownership and proof caveats for S04 support of R019/R020/R021 (source: preloaded milestone roadmap, context, requirements, and S01/S02/S03 summaries)
