# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close proof and premium Bento refresh layer for the surfaces materially touched by M002. From the preloaded roadmap and requirements, this slice directly owns **R024** and supports **R019**, **R020**, and **R021**. In practice that means S04 is not a greenfield styling pass: it must prove that the already-shipped live continuity seam, imported-source flows, conservative matching, and richer saved-memory detail all feel coherent across iOS and web, while also closing or truthfully replacing the remaining proof caveats from S01–S03.

The good news is that much of the Bento structure already exists in code. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` are already in use across capture, people, circles, sync, and person detail. On web, the companion already has a parallel Bento shell and primitive set with shared warm/calm visual language. The real S04 work is therefore less about inventing a design system and more about: 1) tightening the touched surfaces into one consistent premium hierarchy, 2) making milestone-proof routes and states visibly assembled rather than slice-fragmented, and 3) producing truthful verification that leans on real executed seams instead of the still-fragile targeted Xcode selector behavior.

## Recommendation

Take an **assembly-first** approach rather than a token-first or screen-by-screen cosmetic pass.

1. **Treat the existing Bento primitives as the canonical reuse seam** on both platforms, extending them only where repeated gaps appear.
2. **Focus on the real M002 proof journey**: capture launcher/import entry → draft review with import + match trust → saved person detail with merge/source continuity → sync attention state → web people/circles/detail continuity. Those are the surfaces that must feel intentionally connected.
3. **Do not anchor milestone proof on targeted `xcodebuild -only-testing` selectors alone.** Use the already-authoritative `scripts/verify-s01-live-continuity.sh` for R019 support, and supplement mobile proof with broader or class-name-based UI commands that actually execute tests, plus explicit documentation if the selector-discovery quirk still cannot be retired.
4. **Preserve truth surfaces while refreshing UI.** S03 established that persisted match state and projected person-detail snapshots are the trustworthy observability boundary; S04 should style and verify against those rather than introducing UI-only summaries.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium card/section styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already powers the touched M002 screens and gives a stable visual/token seam without ad hoc restyling. |
| Shared premium shell on web | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Keeps web refresh aligned with the existing read-model routes and avoids one-off page CSS. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal truthful integration command already established by S01 and repeatedly used by S02/S03. |
| Capture/import/matching trust surfaces | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | The draft review already separates import trust and match trust with stable identifiers; S04 should polish and verify this surface rather than replacing it. |
| Saved merge/source continuity detail | `AllMyCircles/Features/People/Views/PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 already moved truth out of raw store introspection and into a projected detail surface; reuse that for premium detail proof. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS palette, spacing, radius, and status/confidence tone system. Reuse first before adding new colors or spacing constants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS card, section, badge, and field-surface primitives. Best place to centralize any cross-screen premium polish.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already presents M002 capture entrypoints in Bento hierarchy. S04 should refine hierarchy and assembled-flow copy here, not rebuild navigation.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important assembled mobile M002 surface. It already contains separate sections for identity, encounter context, source/import trust, possible existing matches, diagnostics, and finalize CTA, with stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — contains the still-fragile recovery row (`recoveredDraftRow`) plus recall/recent/results surfaces. Important for R020 because S01’s unresolved relaunch proof issue depends on this recovery path staying stable.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already uses Bento surfaces for merged profile, memberships, encounter history, merge continuity, and source captures. This is the strongest mobile milestone-proof detail page.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and exposes pending count, last synced, failure phase/code/summary, and retry CTA. This is the key visible R019/R010 support surface in S04.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — simpler than the other screens but already aligned to the Bento palette and useful for cross-surface consistency checks.
- `web-companion/components/bento-shell.tsx` — defines the web app frame/topbar/hero structure. Reuse for any web refresh work instead of page-local shells.
- `web-companion/components/bento-primitives.tsx` — canonical web primitives for cards, pills, panels, list cards, and timeline. Extend here if multiple routes need the same pattern.
- `web-companion/app/globals.css` — contains the warm Bento token layer, card chrome, hover states, responsive grids, and dark-mode values. It already maps closely to the SwiftUI palette.
- `web-companion/app/(app)/people/page.tsx` — assembled web overview surface joining sync state, recent people, search, and continuity diagnostics through existing data seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled web detail route showing merged identity, timeline continuity, source continuity, and circles. This is the web analogue to `PersonDetailView`.
- `web-companion/app/(app)/circles/page.tsx` — Bento-styled circles route that explicitly preserves the existing session + read-model seams while presenting the refreshed shell.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — already proves key S02/S03 capture and ambiguous-match flows through stable IDs. This is likely the best existing mobile UI proof surface to include in S04 closeout.
- `scripts/verify-s01-live-continuity.sh` — authoritative multi-phase proof for hosted continuity and web live-read behavior. Should remain part of any final integrated proof bundle.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the whole app.** The roadmap and D032 make clear that S04 should refresh the mobile and web surfaces materially touched by this milestone, not boil the ocean.
- **Local-first must remain intact.** Nothing about the Bento refresh can make account/backend state a prerequisite for useful capture or review.
- **Truth surfaces must survive styling.** The imported-source diagnostics, match attention state, merge outcome summary, sync failure phase/code/summary, and live continuity errors are part of product trust and cannot be visually buried.
- **The supported hosted boundary is still narrow.** S01 only proved live continuity around contacts/source captures plus supported web live reads. S04 should not overclaim full hosted entity coverage for circles/events/encounters independent of that seam.
- **Targeted `xcodebuild -only-testing` remains unreliable in this repo.** S01 and S03 both document false-green `Executed 0 tests` behavior for some selector shapes. Milestone proof must account for that explicitly.
- **The People recovery/relaunch path is still fragile.** S01 names `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` as the unresolved blocker; any S04 work touching recovery UI must preserve or strengthen the `recoveredDraftRow` anchor.
- **Web refresh must preserve current read-model/server-component seams.** `people.ts`, `live-people.ts`, and the companion routes are already split between seeded/test and live runtime paths; S04 should not collapse that environment seam during visual work.

## Common Pitfalls

- **Cosmetic Bento drift** — It is easy to restyle cards screen-by-screen and end up with near-duplicate but inconsistent surfaces. Avoid by making reusable changes in `BentoTheme.swift`, `BentoCard.swift`, `bento-shell.tsx`, `bento-primitives.tsx`, and `app/globals.css` first.
- **Hiding trust under polish** — The premium direction cannot suppress failure and uncertainty cues. Keep match ambiguity, import diagnostics, sync attention, and merge/source continuity visually first-class.
- **Using selector-green output as proof** — S01/S03 already proved some targeted commands can say success while executing 0 tests. Any S04 proof doc should distinguish truly executed tests from selector-only green output.
- **Overextending web scope** — The current companion is still a management/read-model companion, not the later M003 workspace. Keep S04 focused on quality and coherence of current routes, not bulk operations or entirely new desktop workflows.
- **Duplicating token systems across mobile and web** — The palette already maps cleanly between SwiftUI and CSS (`canvas/elevated/subtle`, evergreen/support/warm, success/warning/danger). Introduce new tones only if both platforms need them.
- **Breaking accessibility while adding premium motion/chrome** — Web has hover transitions but no explicit reduced-motion rules today; any motion additions should include `prefers-reduced-motion` handling. SwiftUI polish should likewise avoid heavy or attention-stealing animations on high-frequency workflows.

## Open Risks

- The main unresolved milestone-quality risk is still **R020 proof truthfulness**, not raw styling. If S04 does not retire or truthfully replace the remaining targeted/full-surface UI caveat, the milestone could look polished but still fail its closeout bar.
- The existing Bento implementation may already be “good enough” structurally, so S04 risks devolving into low-value copy/shadow tweaks unless it defines a clear assembled proof journey and quality bar.
- The recovery/relaunch UI bug from S01 can undermine the assembled milestone story because it touches both premium UX and proof reliability.
- Web and mobile Bento systems are aligned in spirit but not centrally shared; small token drift between SwiftUI and CSS could accumulate unless changes are mirrored deliberately.
- There is limited evidence of current motion/reduced-motion treatment on web beyond simple hover transitions. If S04 adds more premium motion, accessibility and performance need explicit attention.

## Active Requirement Targeting

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the premium, calm, intentional Bento direction is materially present across the M002 mobile and web surfaces already touched by S02/S03/S01 support work.
  - Most leverage is in the assembled user journey, not isolated token edits.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 should not reimplement continuity, but final proof must visibly include the real hosted continuity path and the web live-read surfaces now wrapped in Bento UI.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - This is the biggest support risk. S04 research should assume milestone closeout may need a truthful replacement proof strategy if the selector quirk remains.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the underlying behavior; S04 should ensure the premium refresh strengthens, not weakens, those trust cues.

## Skill Discovery

Installed skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/web UI design | `frontend-design` | installed |
| Motion/interaction review | `design-motion-principles` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |
| Playwright/tooling knowledge | `playwright-dev` | installed |

Promising not-yet-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright automation | `microsoft/playwright-cli@playwright-cli` | available — `npx skills add microsoft/playwright-cli@playwright-cli` |

## Technology Notes

### SwiftUI
- The mobile app is already heavily invested in SwiftUI with a lightweight custom design system rather than UIKit or a third-party component kit.
- The installed `swiftui` skill is directly relevant if S04 expands into animation, component extraction, or App Store-grade polish decisions.

### Next.js / React
- The web companion uses the App Router structure under `web-companion/app/`, server-rendered page functions, and shared component primitives.
- The installed `vercel-react-best-practices` skill is relevant if S04 adds more composition or data-fetch assembly across the companion routes.

### Motion / accessibility
- Current web motion is minimal: hover transitions on interactive list items and nav links. `app/globals.css` includes color-scheme support but no explicit `prefers-reduced-motion` block.
- If the Bento refresh adds motion, the installed `design-motion-principles` skill is a useful audit lens, but it should be applied with restraint because this is a productivity-style relationship-memory product, not a playful marketing site.

## Verification Implications for S04

Recommended proof stack for the slice:

1. **Keep `bash scripts/verify-s01-live-continuity.sh` in the final proof list** for R019 support.
2. **Use existing real mobile UI tests that already execute** as milestone-close evidence where possible, especially `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`.
3. **If targeted selector commands still return 0 executed tests, prefer broader executable commands or class-name selectors**, and document the replacement truthfully rather than pretending the original contract is green.
4. **Add proof that touches the assembled refreshed surfaces**, not only underlying model tests — especially draft review, saved person detail, sync status, and web people/detail/circles.
5. **Browser verification for local web UI can be useful as supporting UAT evidence**, but it should not replace the scripted/node proof surfaces already established in S01.

## Sources

- Milestone roadmap, context, decisions, requirements, and S01–S03 summaries (preloaded in task context)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCircles/App/RootView.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/app/globals.css`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `scripts/verify-s01-live-continuity.sh`
- `~/.gsd/agent/extensions/gsd/templates/research.md`
- Installed skill guidance from:
  - `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`
  - `/Users/solvely/.agents/skills/design-motion-principles/SKILL.md`
  - `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`
- Skill search results:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Playwright"`
