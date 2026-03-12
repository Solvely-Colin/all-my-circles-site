# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 (Bento-guided premium UI refresh for M002 surfaces)** and materially supports milestone-close proof for **R019 (production-ready backend continuity)** and **R020 (stable full-surface verification for capture, recall, and sync)**, while also carrying forward the already-validated **R021** review/detail trust surfaces that now need to look and feel coherent across mobile and web. The repo is in a much stronger place than M001: the touched iOS surfaces already use a shared `BentoTheme`, the web companion already has a parallel Bento shell/primitives system, and S02/S03 established the exact high-value surfaces to refresh rather than leaving S04 to invent scope.

The main recommendation is to treat S04 as **systemization + assembled proof**, not screen-by-screen polish. The highest-value work is to tighten the shared Bento visual language across the already-touched surfaces (`CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and the web `people` / `people/[id]` routes), then close the milestone with truthful proof that uses the already-established live continuity script plus explicit UI/browser checks on the refreshed surfaces. The main risk is not missing components; it is ending with two parallel Bento dialects (SwiftUI and web) that share names but drift in hierarchy, tone usage, or trust-state treatment.

## Recommendation

Take S04 in three layers:

1. **Token/hierarchy pass first**
   - Audit `BentoTheme.swift` and `web-companion/app/globals.css` / Bento web primitives as the cross-surface source of truth.
   - Align semantic tone usage across mobile and web: active/support for continuity state, warm/warning for attention, evergreen/success for confirmed confidence, neutral/subtle for read-only detail.
   - Avoid ad hoc per-screen styling; extend the shared primitives only where multiple screens benefit.

2. **Refresh the milestone-touched surfaces only**
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView`
   - web: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and likely the circles route if it participates in final milestone proof
   - Preserve the truth surfaces added in S02/S03: source provenance, diagnostics, match trust, merge outcomes, sync failure summaries.

3. **Assemble milestone proof around executed truth, not screenshots**
   - Reuse `bash scripts/verify-s01-live-continuity.sh` as the top integration signal for R019.
   - Add/browser-verify the refreshed web routes and, if S04 changes mobile UI substantially, run the already-relevant iOS suites with explicit note that targeted `-only-testing` selectors still have discovery quirks unless replaced.
   - The final S04 proof should explicitly separate: live continuity proof, refresh proof, and remaining UI-discovery caveat status.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-screen mobile visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` plus `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | The iOS surfaces already speak this design system; extending it preserves consistency and reduces one-off styling drift. |
| Cross-page web visual language | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The web companion already has reusable Bento layout, pill, panel, metric, list, and timeline primitives. S04 should deepen them, not bypass them. |
| Milestone integration proof for live continuity | `scripts/verify-s01-live-continuity.sh` | This is still the most trustworthy executed proof surface across mobile/backend/web and already reports phases separately. |
| Trust-state modeling in review/detail flows | Existing S03 persisted match/import diagnostics and detail snapshots | The trust model is already solved semantically; S04 should visually clarify it rather than creating new state concepts. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite/emerald dark theme, restrained accent usage, semantic status color, premium hero areas, and a warning against loud AI-gradient styling.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — current iOS token layer for palette, spacing, radii, confidence tones, and status tones. This is the main reuse point for S04 mobile styling.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed into a Bento launcher pattern with hero card, grouped entry sections, and consistent entry cards. S04 should treat this as a baseline reference for other iOS surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the highest-value mobile trust surface. It already separates identity, encounter, import trust, match trust, diagnostics, and finalize state. The opportunity is hierarchy refinement, not structural reinvention.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged history, source continuity, circle memberships, and encounter timeline through Bento sections/cards. Likely S04 work is around stronger hero hierarchy, denser but calmer metadata presentation, and visual consistency with review screens.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and strongly aligned with S04 scope because it represents R019/R020 proof visibility. It should visually match the capture/detail hierarchy rather than feel like a separate subsystem.
- `web-companion/components/bento-shell.tsx` — established web frame, hero, nav, and shell structure. This is the correct place to refine overall page hierarchy rather than hacking individual pages.
- `web-companion/components/bento-primitives.tsx` — shared card/list/panel/timeline/pill primitives. If S04 needs richer trust/status presentation, extend these primitives so `people` and `person detail` remain coherent.
- `web-companion/app/globals.css` — web token layer already mirrors the palette in `DESIGN_DIRECTION.md`, including light/dark variables, hero styling, panel tones, timeline treatment, and warm/editorial typography.
- `web-companion/app/(app)/people/page.tsx` — already uses the Bento shell to present sync state, recent people, search results, and continuity visibility. S04 should tighten emphasis and proof-oriented clarity here.
- `web-companion/app/(app)/people/[id]/page.tsx` — already presents merged profile, timeline, and source continuity through the web Bento components. This is the web analog of `PersonDetailView.swift` and should stay semantically aligned.

## Constraints

- S04 owns **R024**, but it also supports active **R019** and **R020**. The refresh cannot become cosmetic-only; it must remain attached to real continuity and verification surfaces.
- The product must remain local-first. Styling work must not erase or de-emphasize failure visibility, pending-local state, or review blockers that protect trust.
- S01’s live hosted continuity boundary is still intentionally narrow: contact plus source-capture continuity is proven, not a blanket claim for every entity. S04 proof should stay inside that truthful boundary.
- The known `xcodebuild -only-testing` selector/discovery quirk still exists. S04 milestone proof must be explicit about whether a given command executed real tests or only returned green with `Executed 0 tests`.
- S03 already established a critical UX rule: import trust and match trust are separate review surfaces. Any Bento consolidation must preserve that separation rather than collapsing them into one generic “confidence” card.
- Web pages currently render through existing read-model seams (`getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`). S04 should not bypass these seams for styling-only data shaping.

## Common Pitfalls

- **Creating two Bento systems instead of one** — Mobile and web already have parallel token/primitives layers. If S04 changes tone semantics or hierarchy in only one stack, the milestone will feel inconsistent. Keep palette/tone meaning aligned across `BentoTheme.swift` and CSS/primitives.
- **Polishing cards while weakening proof surfaces** — The current product has stable identifiers and explicit trust/failure copy. Do not hide diagnostics, reduce contrast on warning states, or bury sync errors inside decorative hero cards.
- **Overusing color because the design direction sounds premium** — `DESIGN_DIRECTION.md` is explicit: premium here means restraint, one hero area per screen, and limited accent usage. Avoid turning every section into a tinted emphasis card.
- **Restyling screen-by-screen with duplicated component code** — If S04 needs denser section headers, new status treatments, or better hero metrics, add them to shared Bento components instead of duplicating custom stacks across each screen.
- **Claiming R020 closure from fragile selectors** — The S01 and S03 summaries both warn that some targeted `-only-testing` invocations can still succeed with `Executed 0 tests`. Final milestone proof should distinguish actual execution from selector-only green output.
- **Breaking test hooks during visual cleanup** — `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` already carry many accessibility identifiers used as truthful inspection points. Preserve them when restructuring layouts.

## Open Risks

- The largest milestone-close risk is not component availability but **verification truthfulness**: S04 may visually succeed while still failing to retire or truthfully replace the remaining R020 caveat.
- The mobile and web Bento implementations may drift in typography/hierarchy despite sharing the same palette, making the milestone feel assembled rather than designed as one system.
- The web companion appears further along visually than some mobile surfaces; if S04 only tunes web polish, the milestone may miss the “across both mobile and web surfaces touched” requirement.
- If the S04 proof story relies too heavily on screenshots instead of executed continuity/UI checks, milestone closeout will remain vulnerable to the same caveat pattern that M002 set out to retire.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising external skill |
| SwiftUI | `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` | promising external skill |
| Frontend / UI aesthetics | `frontend-design` | installed |
| Component systems / design tokens | `building-components` | installed |
| Next.js App Router | `vercel-react-best-practices` | installed (best fit for React/Next performance/review) |
| Next.js App Router | `npx skills add wshobson/agents@nextjs-app-router-patterns` | promising external skill |
| Design tokens | `tailwind-design-system` | installed but only partially relevant because this web layer uses custom CSS, not Tailwind |
| Design tokens | `npx skills add dylanfeltus/skills@design-tokens` | promising external skill, low install count |

## Sources

- S04 owns R024 and supports R019/R020 at milestone-close; the refresh must stay attached to real touched surfaces and real proof (source: preloaded `.gsd/REQUIREMENTS.md`, `.gsd/milestones/M002/M002-ROADMAP.md`, `.gsd/milestones/M002/M002-CONTEXT.md`)
- The design direction explicitly favors warm editorial light theme, graphite/emerald dark theme, restrained accents, semantic hierarchy, and premium calm over loud AI visuals (source: local repo `DESIGN_DIRECTION.md`)
- iOS already has a shared Bento token layer with palette, spacing, confidence tones, and semantic status tones (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- `CaptureHomeView` is already a strong Bento launcher reference with a hero card, sectioned entrypoints, and consistent card patterns (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`)
- `DraftReviewView` is the main trust surface and already preserves explicit separation between import trust and match trust with stable identifiers (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- `PersonDetailView` already exposes merged-history and source continuity through stable Bento sections and identifiers, making it the correct post-save refresh target (source: `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- `SyncStatusView` already uses Bento hierarchy and remains the mobile truth surface for sync state, retry, and failure visibility (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- The web companion already uses a Bento shell/primitives system and mirrored palette/tone tokens in global CSS, so S04 should extend rather than replace this system (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- The `people` and `people/[id]` web routes already present sync, recent people, search, timeline, circles, and source continuity through the Bento system; these are the correct web refresh/proof surfaces for S04 (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- The most trustworthy milestone integration proof is still `scripts/verify-s01-live-continuity.sh`, while targeted `xcodebuild -only-testing` discovery remains fragile and must be discussed honestly in S04 closeout (source: preloaded `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`, `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`)
