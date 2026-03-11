# GSD State

**Active Milestone:** M001 — Core relationship memory foundation
**Active Slice:** S03 — Contextual recall and recent-people experience
**Active Task:** Complete
**Phase:** S03 complete. People-tab contextual recall is shipped with passing targeted persistence/view-model verification, durable slice closeout artifacts, and an explicit caveat that the targeted xcodebuild UI-test selector still reports 0 executed UI tests in this environment.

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
- S03 will start with failing persistence, recall-view-model, and People-tab UI tests driven by a seeded recall scenario before implementation.
- S03 keeps contextual recall at the `RelationshipMemoryStore` plus People-side view-model boundary with deterministic match metadata instead of view-local filtering.
- T01 added recall contract tests directly into the Xcode test targets and typed UI-test seed scenarios so failure localizes to missing runtime recall APIs instead of fixture wiring.
- T02 introduced typed recall query/result/filter/diagnostic models plus persisted interest metadata on Contact and Encounter, keeping recall logic at the store boundary.
- T04 closes S03 with passing targeted persistence/view-model proof while explicitly treating the 0-executed targeted UI-test selector as a verification caveat rather than silently claiming full UI proof.

## Blockers
- Full-scheme verification is still red in `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests`:
  - `testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - `testQuickAddReviewBlocksFinalizeUntilRequirementsPass`
- Targeted S03 UI-test execution is still caveated:
  - `xcodebuild` returns success for `AllMyCirclesUITests/People/ContextualRecallUITests`, but the UI test bundle reports 0 executed tests in this environment/selector path

## Next Action
Plan and execute the next M001 slice (likely S04) while preserving the written S03 caveat; if milestone-close proof needs a fully exercised S03 UI run, reconcile the targeted UI-test selector/environment before claiming end-to-end recall UI proof.