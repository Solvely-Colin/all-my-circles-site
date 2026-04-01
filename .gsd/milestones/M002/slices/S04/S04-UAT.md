# S04 UAT — Bento refresh and assembled milestone proof

**Milestone:** M002  
**Slice:** S04  
**Last updated:** 2026-03-13

## Preconditions

- iOS simulator destination `iPhone 17` is available.
- Local repo dependencies are installed for the app and `web-companion/`.
- If manually reviewing the web companion, run `cd web-companion && PORT=3001 npm run dev`.

## Automated Gate

Run these before or alongside manual review:

- `bash scripts/verify-m002-mobile-surfaces.sh`
- `bash scripts/verify-m002-assembled.sh`
- `bash scripts/verify-s01-live-continuity.sh`

**Expected:** all three commands pass, mobile phases report real executed-test counts, and no phase passes with `Executed 0 tests`.

## Human Checks

### 1. Capture surfaces feel premium without hiding trust cues
1. Launch the app in the simulator.
2. Open Capture.
3. Confirm the screen uses the Bento hero/card hierarchy rather than a stock grouped list.
4. Enter the quick-add or scan-import review flow.
5. Confirm review trust, validation blockers, and finalize state are still visible inside the refreshed layout.
6. **Expected:** calmer premium hierarchy, with diagnostics still explicit and readable.

### 2. Relaunch recovery remains truthful
1. Start a fixture-backed scan import.
2. Reach the review screen.
3. Terminate and relaunch the app.
4. Go to People and open the recovered draft row.
5. **Expected:** the unfinished draft is recoverable after relaunch and lands back on Review Draft.

### 3. Recall and saved detail share the same system
1. Open People.
2. Search for `founder`.
3. Open Jordan Lee.
4. **Expected:** recall hero, saved detail hero, circles, and encounter timeline all render as one composed Bento surface instead of mixed stock rows.

### 4. Sync attention stays visible in the premium shell
1. Launch the seeded `syncNeedsAttention` state if running manually through tests, or use the verified UI-test path.
2. Open Sync.
3. **Expected:** status badge, failure phase, failure code, and retry action remain visible inside the refreshed hero/attention layout.

### 5. Web companion matches the product language
1. Open `http://127.0.0.1:3001/people`.
2. Confirm the page shows the premium workspace shell with recent relationships, continuity, recall, and organization sections.
3. Open `http://127.0.0.1:3001/people/person-jordan`.
4. **Expected:** the detail page shows Jordan Lee, organization, circles, and encounter timeline inside the same calm Bento shell.

## Edge Cases

### Simulator contention
1. If the first mobile proof phase fails before test execution with a Busy / preflight error, rerun `bash scripts/verify-m002-mobile-surfaces.sh`.
2. **Expected:** the script recycles and waits for the target simulator so the capture phase executes for real.

### False-green regression
1. Watch the wrapper output for executed-test summaries.
2. **Expected:** any `Executed 0 tests` result fails the wrapper instead of being treated as green.

## Failure Signals

- `scripts/verify-m002-mobile-surfaces.sh` passes without reporting executed-test counts.
- The People or Sync refreshed screens regress into stock list/form presentation.
- Relaunch recovery no longer returns to the draft review flow.
- `/people` or `/people/person-jordan` renders without the shell/section/detail structure the tests assert.
- Hosted continuity regression fails after a visual-only change.

## Notes for Tester

- The authoritative milestone-close proof boundary is the named wrapper scripts, not the old subgroup selector shapes.
- A favicon 404 in the local web preview is currently benign and does not affect the verified people/circles/detail routes.