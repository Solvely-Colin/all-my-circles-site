# S01: Live backend continuity and proof hardening — UAT

**Milestone:** M002
**Written:** 2026-03-11

## UAT Type

- UAT mode: artifact-driven
- Why this mode is sufficient: S01’s main claim is backend continuity and proof hardening, and the highest-signal evidence is executable mobile/web verification plus durable diagnostics. Human-feel validation is not required for this slice.

## Preconditions

- Hosted continuity env vars are available when exercising the live mobile/web path:
  - `AMC_SYNC_RUNTIME=live`
  - `AMC_HOSTED_SYNC_BASE_URL`
  - `AMC_HOSTED_SYNC_USER_ID`
  - `AMC_HOSTED_SYNC_BEARER_TOKEN`
  - `AMC_WEB_CONTINUITY_URL`
- Xcode simulator `iPhone 17` is available.
- Node dependencies for `web-companion` are installed.

## Smoke Test

Run `bash scripts/verify-s01-live-continuity.sh` and confirm the mobile hosted contract phase, web continuity phase, and smoke phase all complete successfully.

## Test Cases

### 1. Hosted mobile-to-web continuity proof

1. Run `bash scripts/verify-s01-live-continuity.sh`.
2. Observe the phase output for mobile contract, web live continuity, and smoke checks.
3. **Expected:** all three phases pass; failures would be reported with phase-specific diagnostics instead of one opaque error.

### 2. Web live continuity path and explicit failure surfacing

1. Run `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`.
2. Run `cd web-companion && npm run test:e2e -- live-continuity`.
3. **Expected:** both commands pass, and the live path uses structured continuity errors rather than silent empty states when config/auth/payload problems occur.

## Edge Cases

### Hosted auth/config failure remains inspectable

1. Run the mobile hosted contract tests that cover missing or invalid auth/config.
2. Inspect sync diagnostics through the existing status metadata surfaces.
3. **Expected:** the app records stable failure code, phase, retry count, and last-attempt timestamp without exposing secrets.

## Failure Signals

- `scripts/verify-s01-live-continuity.sh` exits non-zero or shows a failing phase.
- Web continuity returns silent empty data instead of structured `sync.live.*` errors.
- Mobile sync metadata omits phase/code/timestamp/retry context for hosted failures.
- Broad iOS UI verification still fails on `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`.

## Requirements Proved By This UAT

- R019 — proves the product now has a real hosted mobile/backend/web continuity path with executable verification.
- R010 — proves hosted continuity failures are inspectable through stable mobile/web diagnostics on the supported S01 boundary.

## Not Proven By This UAT

- R020 — not fully proven because the capture relaunch UI regression still fails and one targeted class-path selector still reports 0 executed tests.
- Full hosted write/read continuity for circles, events, and encounters beyond the current contact/source-capture S01 boundary.
- Any Bento UI refresh or broader human-experience judgment, which belongs to later slices.

## Notes for Tester

Use `bash scripts/verify-s01-live-continuity.sh` as the primary truth source for S01. Do not treat the class-path targeted Xcode UI command as authoritative on this machine because it can report success with 0 executed tests. The remaining open blocker is the scanned-draft relaunch recovery path in the iOS UI suite.
