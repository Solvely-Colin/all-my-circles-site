# S02: All-contacts workspace search, organization, and timeline — UAT

**Milestone:** M003
**Written:** 2026-03-15

## UAT Type

- UAT mode: live-runtime
- Why this mode is sufficient: S02 closes on the runnable web companion path, so the meaningful acceptance surface is the served people/circles workspace with real query routing, organization summaries, selected-person timeline context, and preserved S01 entitlement diagnostics.

## Preconditions

- `bash scripts/verify-m003-s02-workspace.sh` passes locally.
- Start the local companion with seeded synchronized workspace data:
  - `cd web-companion && WEB_COMPANION_SEED=synchronized-success-and-failure PORT=3311 node server.mjs`
- Open a desktop browser to `http://127.0.0.1:3311`.

## Smoke Test

Open `http://127.0.0.1:3311/people?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan`.

**Expected:** The page renders one filtered workspace row for Jordan Lee, shows the selected-person timeline/context panel, and keeps the S01 plan-status plus blocked-create panels visible on the same page.

## Test Cases

### 1. People workspace runs on all-contacts query state, not recent-only fallback

1. Open `/people?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan`.
2. Confirm the query summary shows all applied filters and route state:
   - `1 contacts matched`
   - `Page 1 of 1`
   - `Circle filters: Climate`
   - `Event filters: Climate Breakfast`
3. In the workspace rows area, confirm `Jordan Lee` appears as the selected row with `Studio North` and the context note `Climate and community operator`.
4. In the selected-person panel, confirm timeline entries are visible for both `Founder Dinner` and `Climate Breakfast`.
5. Confirm the continuity section shows at least one source row and the right-side column still includes the `Plan status` and `Create` panels.
6. **Expected:** The people route shows truthful all-contacts query state, stable selected-person timeline/context, and preserved entitlement diagnostics from one shared loader result.

### 2. Circles route reuses the same workspace projection and selected-person continuity

1. Open `/circles?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan`.
2. Confirm the circles page still shows the same query summary values for search, circle, event, sort, and page.
3. Confirm the organization summary includes a `Climate` circle card and that the filtered members list still includes `Jordan Lee`.
4. Confirm the selected-person panel still shows Jordan’s timeline/context rather than dropping selection when switching from People to Circles.
5. Confirm the plan panel and blocked-create panel remain visible on the page.
6. **Expected:** The circles route is using the same shared all-contacts workspace contract, not a second recent-only or circles-only data path.

### 3. Filtered empty states stay explicit and diagnosable

1. Open `/people?q=nonexistent&circle=Nope&event=Missing&sort=lastEncounterDesc&page=1&selected=person-jordan`.
2. Confirm the page shows an explicit empty-state message: `No contacts matched the current all-contacts workspace filters.`
3. Confirm the query summary still shows the applied filter values instead of clearing them.
4. Confirm no recent contacts are substituted into the list and the S01 `Plan status` panel is still visible.
5. **Expected:** Empty states remain truthful to the all-contacts query and expose the applied filters instead of silently falling back to `recentPeople`.

## Edge Cases

### Invalid selected person does not show stale timeline state

1. Open `/people?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=missing-person`.
2. Confirm the list header reads `Selected: Choose a person` and the selected-person panel prompts the user to choose a workspace row instead of showing Jordan’s timeline as if selection had succeeded.
3. **Expected:** A bad `selected` param does not leak stale timeline state; the workspace remains browsable and the page still renders rows and entitlement diagnostics.

## Failure Signals

- The page only shows recent contacts instead of the filtered all-contacts result.
- Query summary chips or counts disappear when filters are applied.
- The selected-person panel is blank, stale, or unrelated to the chosen row.
- The circles page loses the selected-person timeline/context that was present on the people page.
- Empty filters show a generic blank state or recent contacts instead of an explicit filtered-empty explanation.
- Plan status or blocked-create messaging disappears when workspace query state changes.
- Browser console errors or failed requests appear while loading the people/circles workspace routes.

## Requirements Proved By This UAT

- R022 — Proves the web workspace now supports meaningful desktop management flows over all synchronized contacts for search, organization, pagination, and timeline visibility on the runnable companion surface.

## Not Proven By This UAT

- Bulk edit and curated CSV export flows; those land in S03.
- Reminder inbox creation, snooze, or completion flows; those land in S04.
- Live Stripe or StoreKit entitlement transitions; those land in S05.

## Notes for Tester

Use the exact URLs above so the route-state wiring is exercised directly. If something looks wrong, compare the rendered page against the stable hooks used by the verifier (`workspaceQuerySummary`, `workspaceRows`, `workspacePagination`, `selectedPersonPanel`, `planPanel`, `blockedCreatePanel`). The pages are intentionally server-rendered and should load cleanly with no console or network errors.
