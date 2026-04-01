# S02: Relationship memory model and circles — UAT

**Milestone:** M001
**Written:** 2026-03-11

## UAT Type

- UAT mode: artifact-driven
- Why this mode is sufficient: S02 is specified as integration proof without human/UAT requirement in the slice plan, and the shipped circles/history behavior is exercised by deterministic simulator tests over the real app shell and local persistence layer

## Preconditions

- Xcode and the iPhone 15 Pro simulator are available
- The app builds with the current S02 code
- For the circles/history proof path, the app can launch with `-AMCUITestMode` and `-AMCUITestSeedScenario circlesAndHistory`
- For full-scheme close, note that `CaptureReviewFlowUITests` still fail on pre-existing saved-person/recovery UI expectations

## Smoke Test

Run:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/RelationshipMemoryModelPersistenceTests -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests`

Expected result: all three targeted S02 proofs pass.

## Test Cases

### 1. Seeded circles and history flow

1. Launch the app in UI-test mode with the `circlesAndHistory` seed scenario.
2. Open the Circles tab.
3. Open the `Product Friends` circle.
4. Switch to People and open `Morgan Diaz`.
5. **Expected:** the app shows `1 circle`, `2 members`, Morgan/Taylor as members, and Morgan detail shows multiple encounter history rows plus circle membership value `Product Friends`.

### 2. Persistence and organization query contract

1. Run `RelationshipMemoryModelPersistenceTests`.
2. Run `PeopleOrganizationViewModelTests`.
3. **Expected:** circle membership, smart-rule seed metadata, event linkage, recent ordering, circle summaries, member lookup, and detail-ready encounter history all pass against the real local store boundary.

## Edge Cases

### UI-test seed hydration

1. Launch the app in UI-test mode without the in-memory UI-test persistence path or without the seed scenario.
2. Open Circles.
3. **Expected:** this should not be treated as proof of S02; the authoritative UAT path depends on the deterministic seed configuration used by `CirclesAndHistoryUITests`.

### Existing capture UI regressions outside S02

1. Run the full scheme.
2. **Expected:** the build currently still fails in `CaptureReviewFlowUITests`; this is a blocker for full green verification, not evidence that the S02 circles/history organization flow is broken.

## Failure Signals

- `circlesSummaryCountLabel` shows `0 circles` in the seeded S02 scenario
- `circleDetailMemberCountLabel` does not match expected member count
- recent people rows do not appear after seeding or persisted saves
- person detail shows only one encounter when multiple persisted encounters exist
- `RelationshipMemoryStore` tests fail on membership, recent ordering, event linkage, or smart-rule seed metadata
- Full-scheme failure remains in `CaptureReviewFlowUITests` on `recoveredDraftRow` or `savedPersonRow_` anchors

## Requirements Proved By This UAT

- R005 — proves circles behave as a primary organizing layer through persisted circle summaries, members, person membership visibility, and first-class Circles navigation

## Not Proven By This UAT

- R004 — this slice sets up recent people and organization state but does not prove broader contextual search/recall behavior
- R006 — no account-backed sync or multi-device continuity is exercised here
- R007 — no web companion behavior is exercised here
- Full capture-flow regression closure — the current full scheme still fails in `CaptureReviewFlowUITests`, so this UAT does not prove the entire app suite is green end-to-end yet

## Notes for Tester

The authoritative S02 proof is the targeted persistence + organization + circles/history UI verification. If you need to continue milestone closeout work, start with the two failing `CaptureReviewFlowUITests` because they are now the main reason the full scheme is still red.
