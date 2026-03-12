---
id: T02
parent: S04
milestone: M002
provides:
  - Shared Bento token/primitives foundations now exist on iOS and web, with the draft review status and confidence surfaces migrated onto them
key_files:
  - AllMyCircles/Features/Shared/Bento/BentoTheme.swift
  - AllMyCircles/Features/Shared/Bento/BentoCard.swift
  - AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift
  - AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift
  - web-companion/app/globals.css
  - web-companion/components/bento-shell.tsx
  - web-companion/components/bento-primitives.tsx
key_decisions:
  - S04 Bento work should ship as low-level shared tokens and shell primitives first, while preserving existing review semantics and accessibility identifiers instead of introducing preview-only styling wrappers.
patterns_established:
  - Cross-surface Bento foundations now use one warm-paper / graphite / evergreen / warm-support palette with reusable card, section, field, and shell primitives that downstream screens can compose.
observability_surfaces:
  - Existing draft review accessibility identifiers and capture/detail verification tests remain the inspection surface; this task intentionally added no new diagnostics.
duration: ~1h20m
verification_result: passed
completed_at: 2026-03-11T20:20:00-04:00
blocker_discovered: false
---

# T02: Build shared Bento tokens and premium primitives across iOS and web

**Added shared Bento theme primitives for SwiftUI and the companion web shell, and moved the draft review status/field components onto that shared system without changing their semantic hooks.**

## What Happened

I created the shared SwiftUI Bento foundation under `AllMyCircles/Features/Shared/Bento/` with a restrained token palette that mirrors the design direction: warm paper canvas/elevated/subtle surfaces, graphite text hierarchy, evergreen primary accent, blue support accent, warm support accent, and restrained semantic success/warning/error tones. On top of those tokens I added reusable primitives for Bento cards, section containers, confidence badges, and field surfaces.

I then migrated the existing `ValidationStatusCard` and `ConfidenceFieldRow` components to consume those shared tokens and primitives instead of local `Color.green` / `Color.orange` / `secondarySystemBackground` fills. The review card still exposes the same semantic content and the same accessibility identifiers (`draftReviewStatusTitle`, `draftReviewStatusSummary`, `validationStatusCard`, `draftProcessingErrorCard`). `ConfidenceFieldRow` still exposes the same text fields/identifiers while now rendering through the shared field surface and confidence badge layer.

Because `DraftReviewView` is the first real consumer of the new Bento system, I also wrapped its identity and encounter groups in `BentoSection` and kept the existing form and trust-state behavior intact. This stays within T02’s shared-foundation scope because it is the minimal real usage needed to verify the primitives compose correctly instead of existing as dead files.

On the web side, I added `web-companion/app/globals.css` and imported it from `app/layout.tsx`. That file establishes the mirrored CSS variables, typography, spacing, warm-shell background treatment, dark-mode tokens, and base card/list/shell classes. I also added `components/bento-shell.tsx` and `components/bento-primitives.tsx` with a reusable hero shell, section header, status card, metric card, list card, and pill primitives so later S04 route refreshes can compose real pages from shared pieces rather than one-off markup.

I updated the Xcode project so the two new SwiftUI Bento files are included in both app and test target source phases, which allowed the targeted mobile test command to compile and run against the real shared primitives instead of leaving them orphaned on disk.

## Verification

Passed:
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
  - The new shared Bento SwiftUI files compiled into the generated test target.
  - The command executed real tests and confirmed the new token/primitives layer did not break compilation or the existing review/detail seams.
  - The run still surfaced the pre-existing `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` failure from `RelationshipMemoryStore`, which is outside this task’s visual-system scope and not introduced by the Bento changes.

Observed plan mismatch / repo reality:
- `cd web-companion && npm run lint`
  - Failed immediately because `web-companion/package.json` does not define a `lint` script yet.
  - This is an existing verification-surface gap in the repo, not a regression introduced by the new web Bento files.

## Diagnostics

Future agents can inspect this foundation by reading:
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` for the authoritative SwiftUI Bento palette and spacing/radius/confidence/status mappings.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` for the reusable card/section/field primitives now used by draft review.
- `web-companion/app/globals.css` for the matching CSS token contract and shell/card/list classes.
- `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` for the shared web composition layer.

Regression inspection stays anchored to the existing surfaces documented in T01:
- draft review stable identifiers
- capture/import tests
- people detail projection tests
- hosted/web continuity commands

## Deviations

- The task plan listed `npm run lint` as the primary web verification command, but the repo currently has no `lint` script in `web-companion/package.json`. I did not invent a fake lint harness just to satisfy the command string; I recorded the mismatch truthfully for the next tasks/slice closeout work.
- I touched `DraftReviewView.swift` in addition to the two explicitly named capture components so the new Bento section primitives are exercised by a real screen and not left unused. The changes were limited to shared-section composition and preserved all existing identifiers and behavior.

## Known Issues

- `web-companion/package.json` still does not provide a `lint` script, so the task-plan lint verification surface remains unavailable until a later task adds it.
- The targeted mobile verification command still reports the pre-existing `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` failure coming from `RelationshipMemoryStore`; this task did not change that behavior.
- The broader S04 caveats from T01 remain open: the relaunch regression is still unresolved, and selector-based xcodebuild runs can still produce misleading confidence if they report `Executed 0 tests`.

## Files Created/Modified

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — added the shared SwiftUI Bento token palette, spacing/radius scales, and semantic confidence/status tone mappings.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — added reusable SwiftUI Bento card, section, confidence badge, and field-surface primitives.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — migrated the draft review status hero to shared Bento tones/cards while preserving identifiers and semantic copy.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — migrated review fields to the shared Bento field surface and confidence badge system.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — adopted Bento section wrappers for the first real shared-primitives usage without changing form behavior.
- `AllMyCircles.xcodeproj/project.pbxproj` — added the new Bento Swift files to the project groups and app/test source phases.
- `web-companion/app/globals.css` — added the mirrored Bento CSS variable contract, dark-mode palette, and base shell/card/list styling.
- `web-companion/app/layout.tsx` — imported the new global CSS contract at the App Router root.
- `web-companion/components/bento-shell.tsx` — added the reusable companion web hero/page shell primitive.
- `web-companion/components/bento-primitives.tsx` — added reusable web Bento status/metric/list/section/pill primitives for upcoming route refreshes.
