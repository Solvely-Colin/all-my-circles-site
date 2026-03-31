# S03: Bulk edit, CSV export, and premium workspace actions — Research

**Date:** 2026-03-15

## Summary

S03 primarily advances **R022** and supports **R009** by turning the workspace’s still-theoretical premium actions into real desktop workflows. After S02, the repo now has truthful all-contacts reads, stable workspace row IDs, selected-person timeline context, and honest premium feature-gate labels — but it still does **not** have any real workspace actions. The web companion can tell the user that export and bulk operations are premium, yet the runnable truth remains read-only: `web-companion/server.mjs` only serves GET HTML for `/people`, `/circles`, and `/people/:id`; there are no mutation routes, no CSV download surface, and no bulk-selection model. The strongest path is to extend the existing shared workspace loader and S01 entitlement contract into explicit action contracts instead of inventing a second web-only mutation layer.

The biggest surprise is that the **live continuity seam is still query-blind**. `getCompanionWorkspaceData()` accepts `q`, `circle`, `event`, `sort`, `page`, and `selected`, but `web-companion/lib/data/live-people.ts` fetches one configured URL with auth headers only; it does not send workspace query state to the backend. Seeded/local route filtering is truthful in-repo, but live filtered bulk/export actions would drift unless S03 either makes the live endpoint query-aware or re-projects action targets from a guaranteed full snapshot. A second surprise is the data-shape mismatch: `WorkspaceRow` is intentionally thin, while curated export wants richer fields, and current web `PersonDetail` still omits email/phone/LinkedIn even though sync payloads and the backend schema already carry them.

S03 also quietly supports future **R014**. The current repo strongly favors a relationship-first workspace model — circles, encounter context, source continuity, and entitlement-aware gating — so the slice should keep bulk edit scoped to relationship-memory semantics rather than drifting into generic CRM-parity field editing that would make later HubSpot work harder.

## Recommendation

1. **Introduce a first-class workspace action contract at the shared loader boundary.**
   - Extend `getCompanionWorkspaceData()` to return explicit action descriptors for bulk edit and export, such as `canBulkEdit`, `canExport`, `upgradeLabel`, `reasonCode`, `selectionMode`, and action-specific CTA copy.
   - Keep these derived from S01 entitlement truth / feature gates instead of raw tier checks inside page components or server templates.
   - Why: S01 already normalized premium gates; S03 needs action-specific semantics, not a second gating vocabulary.

2. **Scope the first bulk edit narrowly to circle membership add/remove.**
   - Reuse `RelationshipMemoryStore.setMembership(contactID:circleID:isMember:)` as the authoritative mutation seam.
   - Avoid first-pass generic edits to organization, notes, or role because there is no general contact-update API yet on the store side, and broad field editing pushes the slice toward CRM parity.
   - Why: circle assignment is meaningful desktop work, matches R022, and preserves the relationship-first model that also supports future R014 without inventing CRM tables.

3. **Add an explicit multi-select model based on stable workspace row IDs.**
   - Reuse `workspaceRows[].id` as the action target identity.
   - Add multi-select state to the web surface; keep first pass explicit-ID based, not “select all filtered across all pages,” unless the live query/action contract is also upgraded.
   - Why: S02 only proves one `selectedPersonId`; bulk actions need multiple stable IDs, and the current live seam does not yet carry query state.

4. **Ship CSV as a dedicated curated export projection, not a dump of existing snapshot objects.**
   - Source columns from an explicit export mapper, not `selectedPersonContinuity` or raw sync payloads.
   - Safe first columns: full name, organization, role, notes, circles, last encounter date/event/location, interests, and only optionally email/phone/LinkedIn after the companion types are widened and verified.
   - Why: the backend schema and sync payload already carry sensitive/internal fields like source capture references and asset IDs that must stay out of the first export contract per D061.

5. **Repair the live action truth before claiming real premium workflow proof.**
   - Either make the live continuity HTTP contract query-aware for workspace/export requests, or re-project filtered/exportable targets from a guaranteed full snapshot in the web layer.
   - Keep continuity auth on the same `continuityBearerToken` + `x-amc-user-id` seam used by S02.
   - Why: S03 is about acting on “real contacts,” and query-blind live export/bulk flows would otherwise be locally convincing but operationally false.

6. **Close with the same proof shape as S01/S02.**
   - Add failing-first store tests for bulk circle mutations and curated export mapping.
   - Add web contract tests around action gating, selection contract, CSV content/headers, and live-auth/query behavior.
   - Add a named verifier script plus local server smoke that checks both UI hooks and a real downloaded CSV artifact.
   - Why: the repo’s trustworthy proof pattern is already wrapper-first and zero-test guarded.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Premium workspace gating | `featureGates`, `planPanel`, and `blockedCreate` derived from `getCompanionWorkspaceData()` and `EntitlementSnapshot` | S01 already made backend-authenticated entitlement truth coherent across surfaces; S03 should extend that vocabulary instead of inventing action-specific plan heuristics. |
| Bulk action targeting | `workspaceRows[].id` plus S02-selected-person row identity | Stable row IDs are already proven against pagination and off-page selection, so bulk selection should build on them rather than invent a second web-only identifier model. |
| First meaningful bulk mutation | `RelationshipMemoryStore.setMembership(contactID:circleID:isMember:)` | Circle membership is already authoritative, relationship-first, and testable; it delivers real desktop value without generic CRM-style field editing sprawl. |
| First export surface | File-based CSV export on the existing companion/server boundary | This matches the milestone’s chosen first export contract and fits the repo’s current lightweight Node runtime without building a reporting subsystem. |

## Existing Code and Patterns

- `web-companion/lib/data/people.ts` — the authoritative request-scoped loader for `workspaceRows`, `querySummary`, `pagination`, `selectedPerson*`, `planPanel`, `blockedCreate`, and `featureGates`. S03 should extend this one seam with action contracts rather than add route-local fetch logic.
- `web-companion/lib/data/live-people.ts` — the live continuity auth/error seam. Reuse its `continuityBearerToken` / `x-amc-user-id` auth path and structured `LivePeopleDataError` behavior, but note that it currently fetches a single snapshot URL without sending workspace query or action state.
- `web-companion/server.mjs` — the runnable truth for local web proof. It already has stable `data-testid` hooks for workspace panels, but it is GET-only and currently exposes no bulk mutation or CSV download route.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — a cheap contract-test seam over the shared loader. Good place to prove action gating and selection semantics without coupling immediately to full HTML rendering.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — already owns `fetchWorkspace(query:)`, `setMembership(contactID:circleID:isMember:)`, and sync payload projection. It has no batch mutation API and no general contact-update method yet, which strongly suggests a narrow first bulk-edit scope.
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` — already has a paid-workspace 25-contact fixture and stable workspace row IDs. Ideal foundation for S03 bulk-targeting and export-fixture tests.
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — proves hosted sync already carries organization, notes, interest tags, circle memberships, encounter context, and source-capture references. S03 can reuse these fields for export mapping, but must not leak the internal-only ones.
- `backend/schema/sync-schema.sql` — `contacts` already stores `organization_name`, `role_title`, `email_address`, `phone_number`, `linkedin_url`, `notes`, `interest_tags`, plus JSON workspace/timeline/source projections. Useful raw material for export, but it also exposes `source_capture_references` and search-document ingredients that should stay internal.
- `web-companion/package.json` — no runtime dependencies beyond the custom test/dev scripts. Adding a heavy export/mutation library would be a meaningful architecture change, not a small helper.

## Constraints

- The runnable web companion is still the plain Node server in `web-companion/server.mjs`; authored `.tsx` files must stay mirrored with runnable `.js` companions.
- `web-companion/lib/data/live-people.ts` does not send `q`, `circle`, `event`, `sort`, `page`, or `selected` to the live HTTP endpoint, so current live reads are not yet query-aware.
- The current workspace interaction model is singular (`selectedPersonId`), not multi-select; bulk selection must be introduced deliberately.
- `WorkspaceRow` is thin, and current web `PersonDetail` omits email, phone, and LinkedIn even though the backend schema and sync payload already contain them.
- The repo’s backend footprint is schema-only in `backend/schema/sync-schema.sql`; there is no in-repo action service implementation yet for bulk mutation or export download.
- Existing continuity/source surfaces expose `remoteAssetID` and source-capture references; S03 export must avoid accidentally serializing those internal fields.
- Verification in this repo must stay wrapper-first via named scripts and `web-companion/scripts/run-tests.mjs`, not ad hoc commands that can false-green.

## Common Pitfalls

- **Adding premium buttons without a real route, mutation, or download path** — the current workspace already proves that labels can look convincing while still being no-ops; S03 must make the action boundary real.
- **Turning “bulk edit” into a generic CRM editor** — reuse circle membership first; broad field editing has no authoritative batch/update seam yet and will sprawl beyond the milestone.
- **Assuming live filtered workspace state is already truthful** — route params are not currently sent to the live continuity endpoint, so filtered export/bulk targeting can drift unless the live contract is upgraded.
- **Dumping raw snapshot or sync fields into CSV** — `remote_asset_id`, source references, diagnostics, and search-document ingredients are all present nearby in the current data model and should remain internal.
- **Updating only the TS or only the JS companion files** — the runnable Node surface and contract tests will drift if S03 changes one side only.
- **Over-promising cross-page bulk selection** — the current contract proves stable IDs and one off-page selected person, but not “select all filtered results” across a live paginated dataset.

## Open Risks

- The biggest operational risk is action-target drift between seeded/local workspace projections and the live HTTP seam, because the live endpoint is snapshot-oriented today.
- If S03 widens export columns to include email, phone, or LinkedIn, it must also widen the companion detail/live normalization contract and fixtures; otherwise export truth will diverge between seeded and live paths.
- There is no in-repo backend service layer for bulk mutation or CSV generation, so the slice may need to put more action logic in the companion/runtime seam than the schema-first repo structure initially suggests.
- Cross-page “export filtered results” is much easier than cross-page “bulk edit selected results”; if both are attempted with the same selection story, scope could balloon.
- Future HubSpot work (R014) depends on S03 keeping bulk/export relationship-first and explicit; a CRM-style field/editor model here would make later integration harder, not easier.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| React / Next.js | `vercel-react-best-practices` | installed |
| PostgreSQL | `wshobson/agents@postgresql-table-design` | available — install with `npx skills add wshobson/agents@postgresql-table-design` |
| CSV export | none found | no strong repo-appropriate skill surfaced from `npx skills find "CSV export"` |

## Sources

- `web-companion/lib/data/people.ts` — current request-scoped workspace loader already owns entitlement projection, workspace rows, query summary, and pagination, but `WorkspaceRow` / `PersonDetail` are too thin for export-grade output.
- `web-companion/lib/data/live-people.ts` — live continuity uses the continuity auth seam and structured errors, but currently fetches one configured URL without carrying workspace query state.
- `web-companion/server.mjs` — runnable companion surface currently exposes only HTML GET routes and stable `data-testid` hooks; no bulk action or CSV route exists yet.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — `fetchWorkspace(query:)` and `setMembership(contactID:circleID:isMember:)` are the strongest existing authoritative seams for S03.
- `AllMyCirclesTests/Persistence/RelationshipMemoryWorkspaceProjectionTests.swift` — paid entitlement and 25-contact workspace fixture already prove stable workspace row identity and off-page selection semantics.
- `AllMyCirclesTests/Sync/WorkspaceSyncContractTests.swift` — hosted sync payload already includes organization, notes, interest tags, circle memberships, encounter context, and source-capture references that export mapping can selectively reuse.
- `backend/schema/sync-schema.sql` — backend projections already carry export-relevant contact/context fields plus internal-only source-reference data that must stay out of first CSV output.
- `web-companion/package.json` and `web-companion/scripts/run-tests.mjs` — the web slice still runs as lightweight Node + custom test wrappers, which constrains how much new tooling S03 should introduce.
