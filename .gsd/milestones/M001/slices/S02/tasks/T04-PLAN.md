---
estimated_steps: 4
estimated_files: 6
---

# T04: Wire membership editing and finish full-slice verification

**Slice:** S02 — Relationship memory model and circles
**Milestone:** M001

## Description

Close the loop on S02 by making circle organization editable in the real app and proving the full slice alongside the existing S01 capture flow. This task wires manual membership editing through the store, ensures counts and detail surfaces refresh correctly, and runs both targeted and full-suite verification to confirm S02 integration without regression.

## Steps

1. Add manual circle-membership editing from person detail and/or circle detail using the store APIs introduced in T02, with deterministic update behavior and no fake placeholder actions.
2. Ensure circle detail, recent people, and person detail refresh membership counts and related labels immediately after edits through the organization boundary rather than ad hoc local state.
3. Preserve S01 recovery/detail anchors while extending the UI so existing capture tests continue to pass alongside the new S02 organization assertions.
4. Run the targeted S02 UI verification and the full AllMyCircles test suite, fixing any integration regressions until green.

## Must-Haves

- [ ] Manual membership editing changes persisted circle membership and is visible from both the circle flow and person detail flow.
- [ ] The full AllMyCircles suite passes, proving S02 did not break the verified S01 capture loop.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/CirclesAndHistoryUITests -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro'`

## Observability Impact

- Signals added/changed: Persisted membership edits, refreshed member counts, and stable UI editing/result identifiers.
- How a future agent inspects this: UI tests plus store-backed membership queries reveal whether failures are persistence, refresh, or rendering problems.
- Failure state exposed: Non-persisted edits, stale counts, and S01 regression surfaces are made explicit by combined targeted and full-suite verification.

## Inputs

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` and people/circle views — real organization surfaces from T03.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` and `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — regression and slice completion proof.

## Expected Output

- `AllMyCircles/Features/People/Views/CircleDetailView.swift` and/or `PersonDetailView.swift` — real manual membership editing UI.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` and `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — persisted edit wiring and refresh behavior.
- Green targeted S02 UI verification and green full-suite test results.
