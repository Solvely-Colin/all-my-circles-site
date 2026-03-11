# S04: Account-backed sync and web companion integration — Research

**Date:** 2026-03-11

## Summary

S04 owns **R006 Baseline account-backed sync without blocking local use** and **R007 Meaningful web companion for M001**, and it is the primary slice for **R010 Failure visibility for sync and data confidence**. The existing app is a strong local-first foundation for this work: `RelationshipMemoryStore` is already the authoritative local boundary for finalized contacts, encounters, circles, events, source captures, and recall queries; `PeopleOrganizationViewModel` already exposes reusable recent-people, circles, detail, and recall-ready read models. What does **not** exist yet is any backend client, auth/session handling, sync metadata, upload pipeline, or web app surface. That means S04 is not an incremental polish slice. It is the first slice that must introduce a full cross-surface architecture while preserving the hard constraint from D002: local use must stay valuable before signup.

The strongest implementation direction is to keep the iPhone app’s current SwiftData store as the **local working set and staging area**, while adding an explicit sync layer with durable per-record sync metadata, conservative outbound operations, and visible attention states. The backend should remain the system of record in Postgres as required by the milestone context, while the web companion should reuse the same conceptual list/detail/recall contract proven in S03 rather than inventing a second product model. For the web companion stack, a Next.js App Router app is the most straightforward fit for a meaningful but secondary management surface; for backend/auth/storage, a managed Postgres + auth + file storage platform such as Supabase is the most cohesive candidate if the project wants one vendor for auth, Postgres, storage, and a Swift client. If the project instead prefers Clerk for auth, that should be paired with a separate backend/Postgres layer rather than treated as the full sync backend.

## Recommendation

Take this approach:

1. **Do not sync drafts yet.** Treat unfinished `ContactDraft` records as local-only attention-state items for M001, and sync only finalized `Contact` / `Encounter` / `SourceCapture` / `Circle` / `Event` data plus explicit sync state. This keeps the first sync slice conservative and aligns with the roadmap language about visible draft and sync attention states instead of silently forcing incomplete work into the backend.
2. **Add sync metadata locally rather than overloading domain models.** Each syncable local entity needs stable remote identity mapping, pending/dirty markers, last successful sync timestamps, last failure code/message, and operation state. Keep these as explicit sync fields or companion sync records, not implicit heuristics on `updatedAt` alone.
3. **Preserve the current store/view-model seams.** `RelationshipMemoryStore` should remain the local truth boundary; add a sync service/repository above it. `PeopleOrganizationViewModel` remains the read model for the app. S04 should not smear networking into SwiftUI views or into `CaptureFlowViewModel`.
4. **Build the web companion around existing list/detail/recall contracts.** A minimal but meaningful web companion should support signed-in account access, recent people, contextual search, circles visibility, person detail with encounter history, and visible sync recency/attention state. It does not need full parity with capture flows.
5. **Make observability a first-class deliverable.** The slice is incomplete unless future agents and users can inspect sync state: pending uploads, failed record pushes, last sync attempt, per-record attention-needed surfaces, and whether the account session is active.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Local persistence and recall/list/detail composition | `RelationshipMemoryStore` + `PeopleOrganizationViewModel` | These seams are already proven in S01–S03 and are the cheapest stable base for S04. Replacing them would reopen earlier slice risk. |
| iPhone-side auth/session + Postgres/storage backend in one ecosystem | Supabase (`supabase-swift` + Postgres + Storage + Auth) | It gives one coherent stack for session handling, file uploads, and database-backed sync with a real Swift client. |
| Web companion shell | Next.js App Router | Good fit for a secondary authenticated dashboard/companion surface with server-side route protection and list/detail data fetching. |
| Web auth when Next.js-specific auth UX is the priority | Clerk with Next.js App Router | Strong protected-route and session helpers for the companion app, but only if paired with a separate backend/system-of-record strategy. |
| Binary/source asset storage | Managed object storage (e.g. Supabase Storage) | Avoids bloating relational rows and matches the existing `SourceCapture.assetReference` pattern better than stuffing blobs into Postgres. |

## Active Requirements This Slice Must Target

- **R006 — Baseline account-backed sync without blocking local use**
  - Primary owner: M001/S04
  - Research implication: signup/auth cannot gate first capture; sync must attach to an already-valuable local app.
- **R007 — Meaningful web companion for M001**
  - Primary owner: M001/S04
  - Research implication: the web surface must be user-meaningful on synchronized relationship-memory data, not an empty admin shell.
- **R010 — Failure visibility for sync and data confidence**
  - Primary owner: M001/S04
  - Research implication: sync failures, pending state, session loss, and asset upload issues need durable inspection surfaces.
- **Supporting requirement from prior slices: R002 — Offline-first continuity**
  - S04 must extend the already-validated local continuity into reconnect + sync continuity without regressing offline value.

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative local persistence boundary. It already owns the full local schema (`ContactDraft`, `EncounterDraft`, `SourceCaptureDraft`, `Contact`, `Encounter`, `SourceCapture`, `Circle`, `Event`) plus recent-people and recall queries. S04 should extend around this boundary, not bypass it.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — existing read-model seam for recent people, circles, detail snapshots, and recall results. This is the clearest contract to reuse on the web companion side conceptually.
- `AllMyCircles/App/AllMyCirclesApp.swift` — app composition root. Right now it creates only a local `RelationshipMemoryStore`, fixture extraction service, and optional UI-test seeding. This is where account/session bootstrap and sync-service injection will eventually land.
- `AllMyCircles/App/RootView.swift` — current top-level tabs are Capture, People, and Circles. There is no account or sync status entrypoint yet. S04 will need a visible sync/account surface here or adjacent to it.
- `AllMyCircles/App/UITestSeeder.swift` — shows the project’s pattern for deterministic seeded integration state. S04 can follow this pattern for sync/web-related UI verification datasets.
- `AllMyCircles/Features/People/Models/Contact.swift` — finalized person entity with encoded `circleIDs` and `interestTags`. Important: there is currently **no remote identity, sync status, or server-version metadata**.
- `AllMyCircles/Features/People/Models/SourceCapture.swift` — finalized source asset metadata includes `assetReference`, `originalFilename`, `mimeType`, `extractedText`, and `confidenceScore`. This is the strongest clue that S04 needs a real asset upload/mapping strategy, not just JSON row sync.
- `project.yml` — repo currently defines only the iOS app and tests. There is no web target, backend package, or shared API client package yet.

## What The Current Codebase Implies For S04

### 1) There is currently no network/auth stack at all
Search across `AllMyCircles/`, tests, and UI tests found no `URLSession`, auth client, token, upload, backend, or sync-specific implementation. S04 must introduce:
- a backend client boundary
- a session/auth boundary
- sync orchestration
- durable sync metadata
- verification for reconnect/resume behavior

### 2) Sync metadata is currently missing from every persisted entity
The existing models have domain timestamps and IDs, but nothing like:
- remote/server ID mapping
- sync status (`pending`, `synced`, `failed`, `uploading`, etc.)
- last attempted sync
- last successful sync
- retry count
- failure code / failure message
- tombstone/delete tracking

Without that, S04 cannot honestly satisfy R010.

### 3) Source captures create a second sync channel
`SourceCapture.assetReference` means the product already models source assets separately from contact rows. That is good, but it means S04 must plan for:
- record sync and asset upload to proceed independently
- asset upload retry/failure state to be visible
- remote storage path generation and local-to-remote asset reference mapping
- the possibility that contact data syncs before a source asset finishes uploading

### 4) The web companion should reuse S03’s model, not invent a second one
The existing store and view model already prove useful slices of the product:
- recent people
- circle summaries and member lists
- person detail with encounter timeline
- contextual recall by company/circle/event/location/notes/interests

A meaningful M001 web companion can map directly onto those concepts. Trying to ship full capture parity on web would sprawl the slice and violate the milestone’s “secondary companion” constraint.

## Recommended Architecture Shape For S04

### iPhone app
- Keep `RelationshipMemoryStore` as the local working database.
- Add a `SyncEngine` / `SyncCoordinator` boundary responsible for:
  - observing local dirty state
  - authenticating/refreshing session
  - uploading source assets
  - upserting finalized records to backend
  - pulling remote changes after reconnect/sign-in
  - updating durable local sync diagnostics
- Add a visible sync/account status surface in app UI:
  - signed out / local only
  - signed in / sync healthy
  - syncing
  - attention needed
  - last synced

### Backend / system of record
- Keep Postgres as the system of record, per milestone context and R017.
- Model remote tables around existing domain truth, not generic contacts-only flattening:
  - users/accounts
  - contacts
  - encounters
  - circles
  - circle_memberships (recommended server-side, even though local model currently uses `circleIDs`)
  - events
  - source_captures
  - sync metadata / updated-at / deleted-at columns
- Asset binaries should live in object storage, with Postgres rows storing metadata + storage path.

### Web companion
- Next.js App Router is the recommended web shell.
- Scope it to:
  - authenticated access
  - recent people view
  - contextual search / recall continuity
  - circles list/detail/member visibility
  - person detail with encounter history and source context summary
  - visible sync/account status
- Avoid capture-from-card parity or heavy editing workflows in M001 unless they fall out cheaply.

## Constraints

- **Local-first cannot be broken.** Account creation and network connectivity must remain optional for first meaningful use.
- **Postgres stays the system of record.** Do not let a client auth vendor or a web-only layer become the de facto data owner.
- **Drafts and finalized records are not the same trust level.** S01/S02/S03 established a draft-first boundary; S04 should not casually collapse it.
- **Asset sync is not optional.** S04’s roadmap explicitly includes assets/source context in the sync contract, so row-only sync is insufficient.
- **Observability is a product requirement.** Hidden retries and silent conflicts would fail R010 even if data eventually lands.
- **Current local schema is additive but migration-sensitive.** SwiftData docs confirm `ModelContainer` supports schema/migration planning and external storage, but schema evolution needs deliberate handling. S04 should prefer additive sync metadata rather than risky renames or structural rewrites in the local store.
- **Web companion should stay secondary.** The milestone context explicitly warns against turning M001 into a dual-primary-surface project.

## Common Pitfalls

- **Treating `updatedAt` as sufficient sync state** — It is not. You need durable per-entity sync diagnostics and operation state, otherwise reconnect and failure handling are opaque.
- **Trying to sync drafts exactly like finalized records** — This creates trust problems and multiplies conflict/state complexity. Keep drafts local attention-state in M001 unless the roadmap explicitly expands them.
- **Uploading assets inline with relational record writes** — Asset transfer can fail independently. Separate upload status from record upsert status.
- **Putting networking in SwiftUI views** — The repo already established store/view-model seams; keep sync orchestration in a dedicated service layer.
- **Inventing a web-only search model** — The current recall contract is already the app’s proven semantics. Divergence here would create inconsistent cross-surface behavior.
- **Choosing Clerk alone as “the backend”** — Clerk solves auth well, but not Postgres system-of-record persistence or source asset storage on its own.
- **Skipping explicit session-loss UX** — If auth expires or account link breaks, the app must clearly fall back to local-only mode and show what is unsynced.

## Open Risks

- **Schema evolution risk on iPhone:** adding sync metadata across existing SwiftData models can break on-disk stores if done carelessly.
- **Identity mapping risk:** local UUIDs may or may not be reused as remote primary keys; whichever choice is made must be consistent across web and mobile.
- **Asset ordering risk:** source asset uploads may lag behind row sync, creating partially synced records unless the UI exposes that state.
- **Conflict policy risk:** the milestone defers full conflict sophistication, but S04 still needs a conservative rule for remote vs local edits after account connect.
- **Auth architecture risk:** using one vendor for auth on web and a different auth/session story on iOS can create unnecessary cross-surface complexity.
- **Verification risk:** S03 already carries UI-test caveats; S04 should avoid claiming end-to-end sync/web proof without real executed integration checks.

## Skills Discovered

Installed skills already available in this environment:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS app lifecycle | `swiftui` | installed |
| SwiftData / persistence planning | none preinstalled; see discovered skills below | none preinstalled |
| Next.js / React performance | `vercel-react-best-practices` | installed |

Promising external skills discovered via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available |
| SwiftData migration | `charleswiltgen/axiom@axiom-swiftdata-migration` | available |
| SwiftData deep expertise | `twostraws/swiftdata-agent-skill@swiftdata-pro` | available |
| Supabase / Postgres backend | `supabase/agent-skills@supabase-postgres-best-practices` | available |
| Clerk + Next.js auth | `clerk/skills@clerk-nextjs-patterns` | available |
| XcodeGen | `zyuapp/agent-skills@xcodegen-cli` | available |

Install commands if later chosen by the user:
- `npx skills add dpearson2699/swift-ios-skills@swiftdata`
- `npx skills add charleswiltgen/axiom@axiom-swiftdata-migration`
- `npx skills add twostraws/swiftdata-agent-skill@swiftdata-pro`
- `npx skills add supabase/agent-skills@supabase-postgres-best-practices`
- `npx skills add clerk/skills@clerk-nextjs-patterns`
- `npx skills add zyuapp/agent-skills@xcodegen-cli`

## Library / Doc Notes

### SwiftData
Context7 docs confirm:
- `ModelContainer` supports explicit schema + configuration setup, which matches the current `RelationshipMemoryStore` container bootstrap.
- schema migration planning exists and should be treated seriously if S04 adds sync fields across persisted models.
- `.externalStorage` exists for binary-adjacent model values, reinforcing the earlier S01 guidance not to bloat the main store with raw assets.

Implication for S04: prefer additive sync metadata and keep heavy binary handling outside the hot relational object graph.

### Supabase Swift
Context7 docs confirm:
- `client.auth.session` and `authStateChanges` support active session inspection and refresh behavior.
- email/password, OTP, OAuth, and anonymous sign-in flows exist.
- Storage uploads are supported directly from Swift with path-based uploads and file/data APIs.

Implication for S04: if Supabase is chosen, the iPhone app can use one SDK for session handling and source asset upload, which reduces stack sprawl.

### Next.js App Router
Context7 docs confirm:
- App Router server components and route handlers fit authenticated dashboard-style data fetching well.
- server-side session verification before fetching user data is the expected pattern.

Implication for S04: the web companion should prefer server-rendered authenticated list/detail routes over a fully client-heavy dashboard.

### Clerk for Next.js
Context7 docs confirm:
- `auth()` and middleware route protection are strong App Router patterns for protected web routes.
- It is straightforward to protect companion routes and API handlers.

Implication for S04: Clerk is a strong auth choice for the web shell specifically, but it does not replace the need for a separate backend/system-of-record strategy.

## Slice Execution Guidance

1. Start S04 planning by deciding the backend/auth stack explicitly. The main architectural fork is:
   - **Option A:** Supabase for auth + Postgres + storage + Swift client + web data access
   - **Option B:** Clerk for auth plus separate backend/Postgres/storage implementation
2. Regardless of stack choice, add local sync metadata before wiring any network pushes.
3. Keep drafts local-only unless the user explicitly wants draft sync in M001.
4. Build failing tests first for:
   - local sync metadata transitions
   - reconnect/resume behavior
   - visible sync-attention state
   - web companion list/detail/search continuity on synchronized records
5. Add a deterministic seeded dataset and integration harness for S04 the same way S02/S03 used `UITestSeeder`.

## Sources

- Current local app architecture and absence of sync/auth/network stack (source: local repo `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, targeted repo search)
- Active requirement ownership and milestone constraints for sync/web/failure visibility (source: preloaded `.gsd/REQUIREMENTS.md`, `.gsd/milestones/M001/M001-ROADMAP.md`, `.gsd/milestones/M001/M001-CONTEXT.md`, `.gsd/DECISIONS.md`)
- SwiftData container/configuration and external storage guidance (source: Context7 `/websites/developer_apple_swiftdata`)
- Supabase Swift auth/session/storage capabilities (source: Context7 `/supabase/supabase-swift`)
- Next.js App Router authenticated data-fetching patterns (source: Context7 `/vercel/next.js`)
- Clerk Next.js App Router auth and middleware patterns (source: Context7 `/clerk/clerk-docs`)
- Skill discovery results for SwiftData, Supabase, Postgres, Next.js, Clerk, and XcodeGen (source: `npx skills find "SwiftData"`, `npx skills find "Supabase"`, `npx skills find "Postgres"`, `npx skills find "Next.js"`, `npx skills find "Clerk"`, `npx skills find "XcodeGen"`)
