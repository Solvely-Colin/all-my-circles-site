# S03: Review quality, conservative matching, and memory enrichment — UAT

**Milestone:** M002
**Written:** 2026-03-11

## UAT Type

- UAT mode: artifact-driven
- Why this mode is sufficient: S03 closed with automated integration proof across persisted matching, review-state projection, saved-detail continuity, and hosted continuity regression; the slice plan explicitly did not require human/UAT runtime signoff.

## Preconditions

- The repository builds with the shipped S03 code.
- iPhone simulator test runtime is available.
- Hosted continuity test configuration used by `scripts/verify-s01-live-continuity.sh` remains valid.

## Smoke Test

Run `bash scripts/verify-s01-live-continuity.sh` and confirm the hosted mobile/backend/web continuity regression passes without regressing the contact/source-capture boundary that S03 depends on.

## Test Cases

### 1. Ambiguous repeat encounter requires an explicit review decision

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`.
2. Inspect the review-draft scenario seeded for ambiguous matching.
3. **Expected:** The review flow exposes match candidate cards, ambiguous guidance, and explicit merge/keep-separate controls; finalize does not silently proceed without a decision.

### 2. High-confidence merge preserves history on the surviving person

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`.
2. Inspect the merge-path assertions in the persistence and matching tests.
3. **Expected:** A single high-confidence candidate can auto-merge, and finalization appends encounter/source history onto the existing contact instead of replacing it.

### 3. Saved person detail exposes merged source continuity and merge diagnostics

1. Run `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`.
2. Inspect the saved-detail snapshot assertions.
3. **Expected:** Person detail projection includes multi-source summaries, encounter source labels, and merge outcome summaries that remain inspectable after save.

## Edge Cases

### Explicit keep-separate on a plausible duplicate

1. Use the ambiguous review scenario and select the keep-separate action.
2. **Expected:** Finalize becomes the save-as-new path, the draft no longer stays blocked, and the resulting saved contact still carries durable reviewed-match context rather than silently discarding it.

## Failure Signals

- `DraftValidationFailure.ambiguousMatchDecisionRequired` is missing when an ambiguous draft is finalized without an explicit decision.
- Review UI lacks `draftMatchSectionTitle`, candidate card identifiers, keep-separate action, or ambiguous guidance text.
- Saved person detail collapses merged history back to a single source label or omits merge outcome summary.
- `scripts/verify-s01-live-continuity.sh` fails, which means S03 no longer stays within the supported hosted continuity boundary it depends on.

## Requirements Proved By This UAT

- R008 — Proves conservative repeat-encounter matching remains confirmation-first outside high-confidence cases and preserves merged history.
- R021 — Proves clearer review-state handling, stronger draft diagnostics, explicit trust separation, and richer saved-memory detail after finalize.

## Not Proven By This UAT

- R024 — This does not prove the Bento-guided premium refresh; that belongs to S04.
- R020 — This does not resolve the broader targeted `xcodebuild -only-testing` discovery quirk or prove full-surface mobile UI reliability beyond the slice’s artifact-driven verification.
- Human-perceived quality or friction judgment for the refreshed flows.

## Notes for Tester

Use the persisted draft and person-detail diagnostics as the source of truth. In this repo configuration, some targeted `xcodebuild -only-testing` invocations can still succeed while reporting `Executed 0 tests`; pair those commands with the hosted continuity script and the authored test files when localizing regressions.