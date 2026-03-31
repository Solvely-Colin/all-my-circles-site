---
estimated_steps: 6
estimated_files: 6
---

# T02: Introduce shared Bento styling primitives and refresh capture/review/sync mobile surfaces

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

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
