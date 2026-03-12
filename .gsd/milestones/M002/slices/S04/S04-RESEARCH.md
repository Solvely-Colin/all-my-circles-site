# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019** and **R020** at milestone-close. The slice is not greenfield design work: a substantial Bento token/component layer already exists on both mobile and web, and several touched M002 surfaces are already partially refreshed. The real job is to **assemble those surfaces into a coherent, milestone-level proof set**, close the premium-feel gap across the actual M002 paths, and make the final evidence truthful about what is and is not proven.

The strongest path is to treat S04 as a **systemization and proof slice**, not a screenshot-polish slice. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` already anchor Capture, People, Circles, Sync, and Person Detail. On web, `BentoShell` and `bento-primitives` already wrap `/people`, `/people/[id]`, and `/circles` with the same warm-paper palette and card hierarchy. That means the highest-value work is likely: (1) identify which M002 user-facing flows still feel uneven or under-assembled, (2) standardize any remaining layout/typography/status treatment gaps using the existing primitives rather than inventing new ones, and (3) produce milestone-close verification that combines live continuity proof, exercised M002 flows, and visual-system evidence.

## Recommendation

Take an **assemble-and-prove** approach:

1. **Use the existing Bento primitives as the only styling authority** for touched screens unless a missing primitive clearly blocks consistency.
2. **Audit the full M002 journey**, not isolated screens: capture entry → imported-source review → ambiguous match decision → saved detail/recall → sync status → web people/circles/detail continuity.
3. **Prefer proof artifacts over prose** for S04 closeout: truthful test commands, screenshots or browser verification for web, and explicit notes about remaining selector quirks on iOS.
4. **Do not widen backend claims.** S01 proved a supported live contact/source-capture boundary; S04 proof must stay on that truthful continuity seam.

This slice should likely validate premium coherence by reusing the already-shipped structure rather than redesigning from scratch. The biggest delivery risk is not lack of design tokens; it is allowing the milestone to close with a visually improved but weakly assembled proof story.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-screen mobile card/section styling | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already standardizes hero cards, sections, confidence badges, and field surfaces across M002 views. |
| Shared mobile palette/tone system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Encodes the design-direction palette and status/confidence semantics already used in shipped screens. |
| Web shell + premium page scaffolding | `web-companion/components/bento-shell.tsx` | Already provides the warm Bento frame, top nav, hero shell, and page composition for web companion routes. |
| Web card/list/pill/status primitives | `web-companion/components/bento-primitives.tsx` | Keeps route styling aligned without page-local ad hoc markup. |
| Truthful live continuity proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy executed integration proof in M002 so far; reuse as the continuity backbone instead of inventing a new one. |
| Mobile UI regression hooks | Existing accessibility identifiers in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `CaptureHomeView` | These are already the inspection surface for UI proof; changing them carelessly will weaken R020 support. |

## Active Requirements This Slice Owns or Supports

### Owns
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research target: determine whether the touched mobile/web surfaces actually form one coherent premium system, and what gaps remain.

### Supports
- **R019 — Production-ready backend continuity**
  - Support role: S04 milestone-close proof must show the refreshed UI still reflects the real hosted continuity path on the supported mobile/backend/web seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support role: S04 must not hide the existing selector/execution caveat. It should use truthful commands and, if necessary, stronger assembled proof in place of false-green targeted selectors.

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS design tokens. The palette directly mirrors `DESIGN_DIRECTION.md`: warm paper light theme, muted graphite dark theme, evergreen primary accent, limited support blue, warm warning. Reuse this file instead of adding per-screen colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS container primitives. `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` are the current contract for premium hierarchy and should be extended carefully, if at all.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — refreshed Bento launcher for the expanded M002 import/scanning entrypoints. It already expresses S02 scope in a premium shell and exposes stable UI IDs like `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, and `phoneContactsEntryLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important S04 mobile surface. It already separates **Import trust** and **Match trust** per S03 decision D047, and carries many accessibility identifiers that double as milestone proof anchors.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Bento recall/recovery shell with `recoveredDraftRow`, recall filters, results, and recent people. This is one of the key R020 surfaces because S01’s unresolved relaunch issue depends on the recovery row being stable.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory truth surface for merged history, source captures, and memberships. S03 explicitly identified this view-model projection as the preferred S04 truth surface over raw store internals.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — already styled with Bento primitives; useful for proving consistency on organization surfaces but lower priority than capture/review/detail/continuity.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — premium sync status treatment that preserves failure visibility. This is essential because R024 work must not soften or hide R010/R019/R020 diagnostics.
- `web-companion/components/bento-shell.tsx` — web app frame, hero shell, and shared nav. Important because it creates the multi-route continuity shell without changing route data seams.
- `web-companion/components/bento-primitives.tsx` — route-level web composition primitives (`BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`). Any S04 web refresh should expand or normalize through these, not page-local one-offs.
- `web-companion/app/globals.css` — canonical web Bento tokens and shell styling. It already implements the warm-paper palette, display/body font pairing, translucent cards, halos, and responsive shell.
- `web-companion/app/(app)/people/page.tsx` — primary web continuity dashboard surface. Reads from existing seams (`getRecentPeople`, `getSyncPanel`, `searchPeople`) and already frames sync state, search hits, recent people, and failure context.
- `web-companion/app/(app)/people/[id]/page.tsx` — web saved-detail continuity surface. Reuses `getPersonDetail` and shows encounter continuity and source evidence; ideal for proving cross-surface truthfulness.
- `web-companion/app/(app)/circles/page.tsx` — web circles route reusing the shared shell and current seam-protected data functions.
- `web-companion/lib/data/people.ts` — authoritative web read-model seam. Important constraint: S04 visual work must not bypass `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, or the live/seed runtime selection.
- `DESIGN_DIRECTION.md` — root visual intent. Confirms the warm editorial paper + deep evergreen + muted support/warm accents approach already embodied by the Bento tokens.
- `screens/bento-*.svg` — target visual artifacts for premium direction: especially `bento-home-screen.svg`, `bento-scan-review-screen.svg`, `bento-search-circles-screen.svg`, `bento-contact-memory-screen.svg`, and `bento-web-dashboard-screen.svg`.
- `scripts/verify-s01-live-continuity.sh` — strongest milestone-close continuity command available today.

## Constraints

- **S04 must stay attached to touched M002 surfaces, not broad app-wide redesign.** The roadmap and requirement language scope the Bento refresh to the surfaces materially touched by this milestone.
- **Do not weaken observability to achieve visual calm.** `SyncStatusView`, `DraftReviewView`, and web sync/status cards preserve failure visibility and trust cues; S04 must enhance hierarchy without flattening warnings or diagnostics.
- **The real hosted proof boundary is still narrow.** S01 proved live contact/source-capture continuity, not a blanket live write/read contract for all entities. S04 proof language must remain inside that boundary.
- **Targeted iOS `-only-testing` selectors remain unreliable.** S01 and S03 both recorded false-green `Executed 0 tests` behavior. Any final assembled proof must name which commands actually executed tests.
- **The People recovery surface is still fragile.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains red because unfinished scanned drafts do not present a stable relaunch anchor after restart.
- **Web routes must preserve the current auth/read-model seam.** `protectAppRoute` and `lib/data/people.ts` are explicit continuity boundaries; page components already call them correctly.
- **Mobile visuals are SwiftUI/system-font driven by design direction.** `DESIGN_DIRECTION.md` prefers SF Pro, restrained materials, and one stronger hero area per screen. Avoid decorative type or multi-accent drift.

## Common Pitfalls

- **Treating S04 like a net-new design system build** — Avoid creating parallel tokens or primitives. The Bento system already exists; use it to standardize remaining rough edges.
- **Over-claiming verification because a command is green** — Some `xcodebuild -only-testing` invocations can succeed with 0 executed tests. Verify actual execution counts or rely on stronger truthful surfaces.
- **Breaking accessibility identifiers while polishing UI** — Many existing IDs are the proof surface for mobile UI tests (`draftFinalizeButton`, `draftMatchSectionTitle`, `recoveredDraftRow`, `syncStatusBadge`, etc.). Styling changes must preserve them.
- **Softening error states into generic neutral cards** — The design direction emphasizes restraint, but sync failures and ambiguous matches still need explicit danger/warning treatment.
- **Building route-specific web styling by hand** — `bento-shell.tsx`, `bento-primitives.tsx`, and `globals.css` already encode the intended shell. Page-local bespoke styling will fragment the web companion.
- **Using screenshots as the only proof of R024** — Premium feel matters, but S04 also has to support milestone-close truth about continuity and verification. Pair visual evidence with executable proof.

## Verification Surfaces to Reuse for S04

### Mobile
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Exercises new import entrypoints, review surface, and ambiguous match decision path.
  - Best mobile proof for S02/S03-to-S04 assembly on capture/review.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Exercises People recall, filters, result navigation, and Person Detail.
  - Best mobile proof for recall/detail Bento cohesion.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Exercises sync hero/failure/retry surfaces.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Still contains the unresolved relaunch regression and should be treated as explicit caveat/retirement target, not quietly omitted.

### Web
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Strong assembled seam-level proof that people, circles, sync panel, search results, and person detail render coherently from the shared companion contract.
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - Best proof that web companion reads the hosted runtime path truthfully and surfaces structured errors.

### Integrated
- `scripts/verify-s01-live-continuity.sh`
  - Use as the continuity backbone for S04 final proof rather than inventing new hosted smoke commands.

## Likely Scope Hotspots for S04 Execution

1. **Draft review completeness on iOS**
   - `DraftReviewView.swift` is already rich, but likely needs final consistency passes in spacing, card emphasis, section ordering clarity, and perhaps action hierarchy so the import-trust vs match-trust separation feels deliberately composed rather than just functionally separated.

2. **Recovery + recall + person detail assembly on iOS**
   - `PeopleHomeView.swift` and `PersonDetailView.swift` already use Bento primitives, but they are the milestone’s strongest mobile assembly path after capture. They should feel like one system.

3. **Sync status polish without hiding risk**
   - `SyncStatusView.swift` is a key proof and trust surface. Any changes should improve hierarchy and retry affordance clarity, not reduce failure salience.

4. **Web route consistency and evidence density**
   - `/people`, `/people/[id]`, and `/circles` already share shell primitives, but S04 may still need consistency tuning in metrics, section hierarchy, and “proof of continuity” visibility so the web companion clearly reads as the premium secondary surface of the same product.

5. **Milestone-close proof artifact assembly**
   - S04 likely needs one durable proof command or documented verification bundle that combines: mobile M002 UI flows, `verify-s01-live-continuity.sh`, and web companion route verification. This is the biggest non-visual deliverable.

## Open Risks

- **R020 may remain only partially supported unless S04 truthfully replaces selector-fragile proof.** Even with refreshed UI, milestone-close proof will still be weak if it leans on commands that execute 0 tests.
- **The unresolved relaunch recovery defect may undermine milestone-close “assembled flow” claims** if the final proof depends on unfinished scanned-draft recovery after restart.
- **Visual inconsistency may persist across mobile/web despite shared tokens** because current primitives exist, but not every touched route/view may use them with equivalent information density or emphasis.
- **Premium refresh could devolve into cosmetic churn** if S04 changes copy/layout/components without tying them back to the actual milestone truth surfaces: imported provenance, ambiguous match review, sync attention, and hosted continuity.

## Skill Discovery

Installed skills from `<available_skills>` that are directly relevant:

- **`frontend-design`** — already installed; highly relevant for premium web and app-surface refinement.
- **`design-motion-principles`** — already installed; relevant if S04 introduces or audits motion/polish, though current evidence suggests this slice is more hierarchy/system work than animation-heavy work.
- **`swiftui`** — already installed; relevant for iOS surface work.
- **`vercel-react-best-practices`** — already installed; relevant for web companion route/component refinements.

Promising external skills found (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Library / Framework Notes

No additional Context7 lookup was required for this research pass because the relevant technologies and patterns are already familiar and the strongest constraints are codebase-specific rather than library-API unknowns. The main framework stack implicated by S04 is:

- **SwiftUI** for mobile touched surfaces
- **Next.js-style App Router / React server components** shape for web companion routes
- **Node test runner** for truthful web continuity verification in this repo

## Sources

- Requirement ownership/support and milestone close expectations were derived from the preloaded roadmap, context, decisions register, and requirements contract.
- Mobile Bento token/system evidence: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- Mobile touched-surface evidence: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Web shell/token evidence: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`
- Web route/seam evidence: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`
- Design intent source: `DESIGN_DIRECTION.md`
- Verification surface evidence: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `web-companion/src/__tests__/people-live-continuity.test.js`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- Visual artifact inventory: `screens/bento-home-screen.svg`, `screens/bento-scan-review-screen.svg`, `screens/bento-search-circles-screen.svg`, `screens/bento-contact-memory-screen.svg`, `screens/bento-web-dashboard-screen.svg`
