# GSD State

**Active Milestone:** M001 — Core relationship memory foundation
**Active Slice:** S02 — Relationship memory model and circles
**Active Task:** Slice closeout
**Phase:** S02 artifacts written and roadmap marked complete; targeted S02 verification is green, but full-scheme verification still fails in CaptureReviewFlow UITests outside the circles/history proof path.

## Recent Decisions
- M001 is iPhone-led with a meaningful secondary web companion.
- Local-first capture comes before signup; account-backed sync is part of M001.
- M001 launch capture scope is cards, badges, and quick add.
- S01 will start with a real iPhone app plus unit/UI test targets and failing slice-specific tests before implementation.
- S01 capture paths will share one draft-first pipeline with persisted diagnostics and separate Contact/Encounter/SourceCapture finalization.
- T02 save validation accepts a name or alternate identifying field set, but always requires at least one encounter-context field before finalization.
- T03 keeps business card, badge, and quick add on one draft-first pipeline with persisted source staging, fixture-backed OCR, and stable capture phase diagnostics.
- T04 routes manual circle membership edits through RelationshipMemoryStore.setMembership and a shared PeopleOrganizationViewModel instance so People and Circles refresh from the same store-backed snapshot.
- S02 uses a dedicated people/circles organization boundary instead of growing `CaptureFlowViewModel` into the long-term organization owner.
- S02 UI-test seeding is now stabilized by running the app with an in-memory store in UI-test mode and seeding before view-model creation.
- Fixture-backed extraction tests now inject the repository fixture directory explicitly in unit tests.

## Blockers
- Full-scheme verification is still red in `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests`:
  - `testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - `testQuickAddReviewBlocksFinalizeUntilRequirementsPass`
- The required S02 artifact outputs are present, but milestone-close verification still needs those capture UI regressions resolved.

## Next Action
Fix the two failing `CaptureReviewFlowUITests` so the full `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'` command goes green, then update requirements/project state if needed and finish commit/closeout.