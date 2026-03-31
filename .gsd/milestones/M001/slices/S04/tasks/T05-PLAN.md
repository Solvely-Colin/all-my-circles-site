---
estimated_steps: 5
estimated_files: 6
---

# T05: Prove integrated mobile-to-backend-to-web continuity and failure visibility

**Slice:** S04 — Account-backed sync and web companion integration
**Milestone:** M001

## Description

Close the slice with honest end-to-end proof. This task seeds deterministic success and failure scenarios, exercises the real mobile-to-backend-to-web wiring, verifies user-visible diagnostics on both surfaces, and records the final proof boundary in the slice artifacts.

## Steps

1. Extend the seeded data path so success and recoverable failure scenarios can be launched deterministically for mobile and web verification.
2. Run the targeted iPhone sync tests and web continuity tests against the completed implementation and fix any remaining contract regressions.
3. Start the local web companion and use browser assertions to verify synchronized recent people, circles, contextual search, person detail, and sync recency on the real running app.
4. Exercise the seeded recoverable failure scenario and verify both the mobile app and web companion show attention-needed state, last failure phase, and retry affordance while local data remains intact.
5. Write the slice closeout artifacts with the actual proof, remaining caveats, and requirement advancement.

## Must-Haves

- [ ] One happy-path integrated continuity proof is executed across mobile, backend, and web.
- [ ] One failure-path diagnostic proof is executed and demonstrates visible attention-needed state.
- [ ] Slice artifacts truthfully describe the proof boundary and any remaining milestone caveats.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `pnpm --dir web-companion test -- --runInBand people-sync-continuity`
- Browser assertions against the local running companion for synced people/circles/detail and attention-needed failure state.

## Observability Impact

- Signals added/changed: Seeded success/failure scenarios become repeatable integration diagnostics for future agents.
- How a future agent inspects this: Re-run the targeted mobile tests, web tests, and browser assertions documented in S04 summary/artifacts.
- Failure state exposed: End-to-end regressions now localize to mobile sync, backend contract, web rendering, or diagnostics visibility.

## Inputs

- T03 output — real mobile sync/account surface.
- T04 output — real backend plus web companion wiring.
- Existing `.gsd` artifact conventions — summary, requirements, project, and state updates must stay truthful and current-state only.

## Expected Output

- `.gsd/milestones/M001/slices/S04/S04-SUMMARY.md` — truthful slice closeout with proof and caveats.
- `.gsd/PROJECT.md`, `.gsd/REQUIREMENTS.md`, and `.gsd/STATE.md` — updated current-state artifacts after integrated verification.
- Stable seeded sync scenarios that future agents can rerun for continuity and failure diagnostics.
