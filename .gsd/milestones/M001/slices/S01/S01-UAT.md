# S01: iPhone capture and offline draft loop — UAT

**Milestone:** M001
**Written:** 2026-03-11

## UAT Type

- UAT mode: mixed
- Why this mode is sufficient: S01 needs both live runtime proof on the iPhone simulator and explicit human judgment around the capture/review flow, while unit/UI automation already covers the detailed contract and relaunch persistence behavior.

## Preconditions

- XcodeGen project generated successfully.
- iPhone 15 Pro simulator available.
- App built from current slice state.
- Launch in fixture mode for scan-based UAT when testing card/badge flows.
- Start from a clean store when running a fresh smoke pass.

## Smoke Test

Launch the app, create a quick-add draft with only a name and event, verify the save button becomes enabled, finalize it, switch to People, and confirm the saved person appears with encounter context visible in detail.

## Test Cases

### 1. Quick add blocked-save then finalize

1. Launch the app on iPhone simulator with a clean store.
2. Open **Quick Add**.
3. Tap **Create Draft** without entering any fields.
4. Confirm the review screen explains why save is blocked.
5. Enter a full name and one encounter-context field such as Event.
6. Tap **Save Person**.
7. Open the **People** tab and open the new person.
8. **Expected:** finalize is blocked until both identity and encounter context exist, then the person saves successfully and detail shows the encounter context separately.

### 2. Fixture business-card recovery after relaunch

1. Launch the app in fixture mode with a clean store.
2. Open **Business Card** and import the fixture.
3. Switch to the **People** tab.
4. Confirm an unfinished recovery row appears.
5. Terminate the app.
6. Relaunch without resetting persistence.
7. Open the **People** tab again.
8. Open the recovered draft.
9. **Expected:** the unfinished draft is still present after relaunch and review shows persisted draft processing state instead of silently losing the capture.

### 3. Fixture badge review confidence visibility

1. Launch the app in fixture mode.
2. Open **Event Badge** and import the fixture.
3. Open the resulting draft review.
4. **Expected:** extracted values and confidence state are visible, and the draft remains editable before save.

## Edge Cases

### Invalid draft stays local instead of silently saving

1. Create a quick-add draft with only a name and no encounter context.
2. Try to save.
3. **Expected:** save remains blocked, the explanation is visible in the review status card, and the unfinished draft remains recoverable.

## Failure Signals

- Capture entrypoints fail to create a draft.
- Scan import creates a saved person directly without review.
- Relaunch loses the unfinished draft.
- Finalize button enables before the validator contract is satisfied.
- Person detail omits encounter context or collapses it into generic contact-only fields.
- Review screen hides processing/validation failure state.

## Requirements Proved By This UAT

- R001 — proves the user can create/review/save a person from quick add and scan-based entrypoints on iPhone.
- R002 — proves unfinished draft continuity across relaunch without relying on connectivity.
- R003 — proves encounter context survives as a visible separate part of the saved local record.

## Not Proven By This UAT

- R004 — contextual recall/search is not part of S01.
- R005 — circles are not part of S01.
- R006 — account-backed sync is not proved here.
- R007 — web companion continuity is not proved here.
- R010 — sync-attention visibility is not proved here beyond local draft confidence/validation surfaces.

## Notes for Tester

Use the People tab as the authoritative recovery surface for unfinished drafts. For scan flows in this slice, fixture-based extraction is intentional; the goal is to judge the draft-review-save loop, recovery trust, and clarity of validation/confidence messaging, not OCR quality against real camera input yet.
