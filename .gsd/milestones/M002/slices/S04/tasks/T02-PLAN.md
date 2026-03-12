---
estimated_steps: 5
estimated_files: 8
---

# T02: Build shared Bento tokens and premium primitives across iOS and web

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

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
