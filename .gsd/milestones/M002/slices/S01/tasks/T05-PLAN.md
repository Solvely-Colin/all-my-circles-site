---
estimated_steps: 5
estimated_files: 5
---

# T05: Prove live mobile-to-backend-to-web continuity end to end

**Slice:** S01 — Live backend continuity and proof hardening
**Milestone:** M002

## Description

Assemble the mobile live sync path, hosted persistence, and web live read path into one repeatable proof command that demonstrates real continuity plus diagnosable failure visibility. This is the task that closes the slice at integration level rather than leaving separate green subsystems.

## Steps

1. Finalize `scripts/verify-s01-live-continuity.sh` so it prepares the required runtime configuration and invokes the mobile and web proof surfaces in the correct order.
2. Exercise a supported mobile sync write through the live adapter and verify the expected hosted persistence state against the S01-supported entity boundary.
3. Verify the synced record is visible through the web live read path and matches the expected continuity contract.
4. Add at least one failure-path assertion proving sync diagnostics remain inspectable when auth or backend connectivity is intentionally invalid.
5. Record any explicit supported-entity boundary notes in the slice summary so the proof is truthful about what S01 does and does not yet cover.

## Must-Haves

- [ ] One repeatable command proves the claimed live continuity demo across mobile, backend, and web.
- [ ] The proof includes at least one diagnosable failure-path check, not just a happy-path sync.

## Verification

- `bash scripts/verify-s01-live-continuity.sh`
- Re-run the full slice verification list from `.gsd/milestones/M002/slices/S01/S01-PLAN.md`

## Observability Impact

- Signals added/changed: Unified continuity verification phases and failure-path reporting across mobile sync, hosted persistence, and web reads.
- How a future agent inspects this: `bash scripts/verify-s01-live-continuity.sh` plus slice summary notes on supported entity scope.
- Failure state exposed: End-to-end continuity breakpoints become localizable to mobile sync, backend persistence, or web read stages with explicit script output.

## Inputs

- Outputs from T02, T03, and T04 — live mobile adapter, live web read path, and stable UI proof surfaces.
- `backend/schema/sync-schema.sql` — authoritative persistence contract for the end-to-end continuity assertions.

## Expected Output

- `scripts/verify-s01-live-continuity.sh` — final executable integration proof for S01.
- `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md` — truthful note of the proven live continuity boundary and any explicit S01 scope limits.
