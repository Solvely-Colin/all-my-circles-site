---
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
estimated_steps: 5
estimated_files: 8
---

# T02: Build shared Bento tokens and premium primitives across iOS and web
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
estimated_steps: 6
estimated_files: 6
---

# T02: Introduce shared Bento styling primitives and refresh capture/review/sync mobile surfaces
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
Create the cross-surface Bento foundation first so the rest of S04 composes real screens from shared design primitives instead of ad hoc local modifiers. This task establishes a restrained token set, reusable card/section/field primitives, and a root web shell/global CSS contract that can be reused by both mobile and web.

## Steps

1. Add SwiftUI Bento theme tokens for the warm paper canvas, elevated surfaces, graphite text, evergreen accent, warm support, and restrained semantic status colors.
2. Create small shared SwiftUI primitives for hero cards, section containers, and surface treatments, then migrate `ValidationStatusCard` and `ConfidenceFieldRow` to consume those tokens instead of local colors/fills.
3. Add `web-companion/app/globals.css` and import it from `web-companion/app/layout.tsx`, defining the corresponding CSS variables, spacing, typography, and dark-mode-ready surface rules.
4. Create minimal reusable web Bento primitives/shell components for page framing, hero/status cards, metric/list cards, and section headers.
5. Verify the shared foundation compiles/lints cleanly before any screen-level restyling begins.

## Must-Haves

- [ ] The iOS and web token sets mirror the same Bento palette and hierarchy so the refreshed surfaces can look like one product.
- [ ] Existing review/status components keep their semantic content and accessibility hooks while moving onto the shared token/primitives layer.

## Verification

- `cd web-companion && npm run lint`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`

## Observability Impact

- Signals added/changed: None; this task is visual-system extraction and must preserve existing persisted diagnostics and identifiers.
- How a future agent inspects this: Read the new Bento token/primitives files and verify downstream screens reference them instead of local one-off styling.
- Failure state exposed: Existing review/detail test failures will catch accidental semantic or accessibility regressions introduced during component extraction.

## Inputs

- `DESIGN_DIRECTION.md` and the Bento SVG references named in S04 research — define the required palette, hero restraint, and premium composition rules.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — existing status card seam that should become token-driven.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — existing field primitive that should become a premium shared field style.
- `web-companion/app/layout.tsx` — required root layout insertion point for global CSS.

## Expected Output

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI token/primitives foundation.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` and `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — migrated onto the Bento system.
- `web-companion/app/globals.css`, `web-companion/app/layout.tsx`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx` — shared web shell/token primitives.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
Create a reusable Bento-flavored visual seam for SwiftUI and apply it to the mobile surfaces most changed in M002: capture home, draft review, validation/confidence cards, and sync status. The task preserves all diagnostic and accessibility hooks while making those flows feel calmer, more premium, and more intentional.

## Steps

1. Add a shared design helper or token file for surface colors, accent/warm support colors, spacing, and reusable card/button treatments aligned to `DESIGN_DIRECTION.md`.
2. Refactor the capture home screen onto the new surface primitives so entrypoints and draft-state sections stop looking like stock list rows.
3. Refresh `DraftReviewView` using the shared system for hero hierarchy, trust cards, match cards, and finalize emphasis while preserving current identifiers and diagnostics.
4. Update `ConfidenceFieldRow` and `ValidationStatusCard` to use the shared Bento system rather than one-off secondary backgrounds and raw green/orange/red pills.
5. Refresh `SyncStatusView` so the sync hero, details, and attention state align visually with the rest of the milestone and keep failure visibility clear.
6. Run the mobile proof script and adjust only through shared primitives instead of introducing per-screen styling forks.

## Must-Haves

- [ ] Shared SwiftUI Bento primitives exist and are used by the refreshed capture/review/sync screens instead of one-off styling.
- [ ] The refreshed mobile surfaces keep all existing accessibility identifiers and diagnostic/trust content while passing the mobile proof script.

## Verification

- `bash scripts/verify-m002-mobile-surfaces.sh`

## Observability Impact

- Signals added/changed: None at the data layer; this task preserves existing UI identifiers and diagnostic copy while making those surfaces easier to inspect.
- How a future agent inspects this: Run the mobile proof script and inspect the same `draftReview*` and `sync*` identifiers on the refreshed screens.
- Failure state exposed: Existing draft validation, import diagnostics, match attention, and sync attention surfaces remain visible after the refresh.

## Inputs

- `DESIGN_DIRECTION.md` — locked Bento direction, palette, and component rules for the refresh.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — current stock-list capture entry surface.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — current trust/review/finalize surface that already exposes the required diagnostics.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — existing field-row styling seam.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — existing validation/trust card seam.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — current sync status presentation.

## Expected Output

- `AllMyCircles/Design/BentoTheme.swift` — shared SwiftUI styling primitives for surfaces, accents, and status treatments.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — refreshed Bento-aligned capture entry surface.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — refreshed review hierarchy using shared cards and emphasis.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — shared field styling aligned to the new system.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — calmer premium status card that still exposes failure detail.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — refreshed sync hero/details/attention surface on the same system.
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
