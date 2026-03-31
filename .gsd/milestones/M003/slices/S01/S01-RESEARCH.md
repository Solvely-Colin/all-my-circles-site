# M003/S01 — Research

**Date:** 2026-03-12

## Summary

S01 should establish a **single backend-authenticated entitlement snapshot and over-limit contract** before adding real billing-provider flows or broader workspace depth. This slice owns the highest-risk launch boundary for M003: a free user must be blocked from creating the 21st contact without losing read/search access to the first 20+, and both web and iOS need to render the same plan state, limit usage, and attention diagnostics from one backend truth source. The current codebase already has the right patterns for this: store-owned truth in `RelationshipMemoryStore`, projection-oriented view models, explicit validation failures, structured live-web errors, and durable status surfaces like Sync.

The repo does **not** yet contain entitlement, subscription, or contact-limit runtime code. The backend schema is sync-only today, the mobile store has no concept of plan or quota, and the web snapshot contract has no entitlement payload. That means S01 is not a UI-polish slice. It is a contract slice: additive schema, backend entitlement projection, store/runtime enforcement seam for contact creation/finalize, and mirrored diagnostics surfaces on iOS/web. The safest recommendation is to model entitlement state exactly like sync state: authoritative backend snapshot, stable codes, refresh metadata, visible attention surface, and no silent fallback to local/provider-specific guesses.

## Requirement Targeting

This slice directly targets these **Active** requirements from `REQUIREMENTS.md`:

- **R022 — Web workspace for management, export, and bulk operations** *(primary owner: M003/S01)*
  - S01 does not need to deliver full workspace depth yet, but it must deliver the access contract that later workspace routes depend on: what free users can still read/search while over limit, what actions are blocked, and which fields the web workspace receives to render plan/gate state truthfully.
- **R009 — Pricing foundation with free habit loop and paid expansion** *(supporting slice)*
  - S01 must prove the free-tier habit loop survives limit enforcement: existing contacts remain visible/searchable, blocked-create is explicit, and the upgrade boundary is coherent rather than punitive.
- **R013 — Follow-up reminders and inbox workflow** *(supporting slice)*
  - S01 should not implement follow-up, but it must produce the entitlement/gate contract that later premium follow-up flows consume, including stable attention/error semantics.
- **R023 — Shared billing and entitlement model across iOS and web** *(future primary owner M003/S03, but contract dependency begins here)*
  - S01 needs to define the backend-authoritative entitlement snapshot shape, refresh semantics, and failure visibility so later Stripe/StoreKit work plugs into one shared surface instead of each platform inventing its own truth.

## Recommendation

Take S01 in this order:

1. **Add a backend entitlement schema and snapshot contract first.**
   Introduce additive backend tables/views for plan state, entitlement source, contact usage counts, last refresh metadata, and stable attention/error codes. Do not couple the product surfaces directly to Stripe or StoreKit payloads.
2. **Add a store-owned over-limit enforcement seam second.**
   `RelationshipMemoryStore.finalizeDraft` is the existing authoritative save boundary. That is the right place to enforce “free can’t create contact 21” for local/mobile flows, with a stable validation or store error that the UI can project. Avoid button-only gating.
3. **Project the same snapshot into iOS and web status surfaces.**
   Reuse the `SyncStatusViewModel` / `SyncStatusView` pattern on iOS and the structured `CompanionSnapshot` / `LivePeopleDataError` pattern on web. The product needs plan badge, usage count, last entitlement refresh, source-of-truth label, and attention state.
4. **Define action semantics explicitly now.**
   S01 needs a written contract for these cases: draft creation vs finalize while over limit, recall/search while over limit, detail reads, circle browsing, and whether premium-only UI should show locked/upgrade state or stay hidden.

Why: the current codebase is already disciplined about one truth owner, inspectable state, and structured failure surfaces. If S01 starts with purchase UI or ad hoc paywalls, later slices will inherit drift between mobile/web/backend behavior. If S01 lands the snapshot + enforcement contract cleanly, S02-S04 can build on it safely.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface status/attention UI | `SyncStatusViewModel` + `SyncStatusView` | This is already the project’s best pattern for badge text, refresh state, failure details, retry affordance, and durable diagnostics. Entitlement status should mirror it instead of inventing a hidden debug path. |
| Web live-data contract validation | `getLiveCompanionSnapshot` / `LivePeopleDataError` | The web companion already uses explicit payload validation and stable structured error codes. Extending the snapshot is safer than adding page-local fetches with silent null/default fallbacks. |
| Save-time invariants | `RelationshipMemoryStore.finalizeDraft` + `DraftFinalizeValidator` | Finalize is already the authoritative boundary for identity/context validation and merge-decision enforcement. Contact-limit enforcement belongs here too, not just in controls. |
| Mobile/UI state projection | store-owned truth + projection view models (`CaptureFlowViewModel`, `PeopleOrganizationViewModel`) | The app consistently keeps persistence truth in the store and projects UI state through view models. Entitlement and over-limit state should follow the same seam. |
| Web subscription lifecycle | Stripe Checkout / Customer Portal / verified webhooks | Stripe already owns checkout, management UX, and subscription lifecycle events. S01 should define the backend entitlement store shape that later webhooks update, not invent custom billing state logic. |
| iOS subscription status | StoreKit 2 current entitlements / subscription status / App Store Server Notifications | Apple owns iOS purchase state. S01 should define how StoreKit observations feed backend truth later, not build local-only gating that will drift from web/backend. |
| Dynamic workspace route data | Next.js App Router server components + `searchParams` + `cache: 'no-store'` or request-driven dynamic rendering | The existing web companion is already server-data oriented. Entitlement-aware workspace reads should stay request-scoped and non-stale rather than static-cached. |

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — the strongest existing authority seam. `finalizeDraft(id:)` already blocks invalid saves through `DraftFinalizeValidator`, and all recent/recall/membership queries flow from here. S01 should add entitlement-aware create/finalize checks here rather than in individual views.
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — current validation failures are explicit, stable, and user-projectable. S01 can either extend this with a dedicated over-limit validation failure or add a parallel store error with similarly stable semantics; either way, the failure must be inspectable.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — already turns store failures into visible diagnostics and tracks phases. This is the right orchestration layer for blocked-create/finalize messaging on iOS capture flows.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — the main read-model/workspace seam for recent people, circles, detail snapshots, and recall results. S01 should extend projections here with entitlement usage/gate metadata rather than creating separate workspace-only truth.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — the pattern to copy for entitlement state: `badgeText`, account label, last successful refresh, failure code, retry count, and a summary string based on authoritative state.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — the best existing user-visible attention surface. S01 should produce an equivalent plan-status or entitlement-status view, not an invisible backend-only contract.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — current runtime selection is environment-driven and test-friendly. S01 can extend this pattern for fake-vs-live entitlement runtime selection or seeded entitlement scenarios in tests/UAT.
- `AllMyCircles/Features/People/Models/Contact.swift` — current saved contact model has sync metadata, merge diagnostics, circles, and encounter/source relationships, but no entitlement/plan counters. This suggests entitlement should remain a separate snapshot/model, not shoved into per-contact data.
- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — proves the codebase prefers structured enums and metadata payloads for operational state. Entitlement should adopt the same style: stable states, phases, and failure summaries.
- `backend/schema/sync-schema.sql` — currently has users, sync runs, contacts/circles/events/encounters/source captures, and sync attention view only. There are no entitlement/subscription/pricing tables yet, so S01 requires additive backend schema work.
- `web-companion/lib/data/people.ts` — current `CompanionSnapshot` contains session, recent people, circles, search results, peopleById, and sync panel. S01 should extend this snapshot with entitlement summary and gate metadata so the web workspace renders plan truth from the same payload.
- `web-companion/lib/data/live-people.ts` — already validates live payload shape and returns structured error codes like `sync.live.auth_missing` and `sync.live.invalid_payload`. S01 should keep this discipline for entitlement-aware live reads.
- `PRODUCT_PRD.md` — explicitly states free supports up to 20 contacts; after limit, users can still view existing contacts but cannot create additional contacts until upgrade; paid includes unlimited contacts and follow-up/advanced-search candidates. This is the behavioral contract S01 must encode, not reinterpret.
- `screens/bento-paywall-screen.svg` and other mockups — provide design direction for explicit over-limit and locked-plan language, but they are not runtime truth. Use them as UX cues only after the contract is defined.

## Constraints

- **Backend entitlement truth is mandatory.** D055 and R023 lock in backend-authoritative entitlements; neither web nor iOS should treat Stripe or StoreKit as direct runtime truth for feature gating.
- **Free recall/search must remain useful.** D004 and the PRD protect the free habit loop. Over-limit enforcement can block new contact creation, but S01 cannot hide existing contacts or cripple baseline recall.
- **Current backend schema has zero monetization primitives.** S01 must add tables/views for entitlements and usage; there is no existing billing substrate to “hook up.”
- **The authoritative save boundary already exists.** Because `finalizeDraft` is the real contact-creation seam, any over-limit enforcement that only disables buttons will be insufficient and bypassable.
- **Web payloads are shape-validated.** If S01 extends the live snapshot, the payload has to be explicit and version-safe; implicit optional fields with weak defaults will create silent drift.
- **Next.js route data should stay request-fresh.** Entitlement/usage state is inherently dynamic, so workspace routes reading it should use request-scoped data (`searchParams` on pages when needed, dynamic rendering, and `fetch(..., { cache: 'no-store' })` for backend calls).

## Common Pitfalls

- **Blocking the habit loop instead of blocking creation** — Do not disable reading/search/browsing after the limit. The PRD explicitly says users can still view existing contacts after hitting 20.
- **Gating only in UI controls** — If the limit is enforced only by hiding/disabling buttons, imports, finalize flows, or future API calls will bypass it. Enforce at the store/backend contract seam too.
- **Letting local iOS state become entitlement truth** — StoreKit observations are useful later, but S01 should not make the phone the source of truth for plan access.
- **Letting the web companion infer plan state from missing data** — The web snapshot should carry explicit entitlement fields; locked features should not be inferred from empty results or absent controls.
- **Mixing provider semantics into product semantics** — Keep Stripe/StoreKit-specific states out of most UI. Product surfaces should read normalized fields like tier, source, contactUsage, refresh freshness, and attention code.
- **Treating “20 contacts” as a display-only count** — S01 needs an exact rule for what counts toward the limit: finalized contacts only, not drafts; merged encounters should not inflate the count; over-limit checks need deterministic counting semantics.
- **Skipping stale/reconciliation diagnostics** — The painful support cases will be webhook lag, refresh lag, or mismatch between local/provider/backend state. S01 should define visible attention codes now, even if real provider wiring lands later.

## Open Risks

- The biggest unresolved implementation choice is **where entitlement authority lives in the backend runtime**. The repo shows the schema seam, but not yet the server framework or auth middleware that will own entitlement refresh/read APIs.
- The exact **over-limit semantics for non-finalize paths** are still open: should users be allowed to start drafts/imports while already at 20 and only get blocked on finalize, or blocked earlier? The safest habit-loop choice is usually “allow draft/review, block finalize with explicit explanation,” but that needs a deliberate product call.
- S01 likely needs a **shared error/attention code taxonomy** for entitlements analogous to sync errors (for example: stale snapshot, backend unavailable, provider reconciliation pending, over-limit blocked). Without this, web and iOS will drift in messaging.
- If S01 extends the web snapshot and mobile view models simultaneously, there is risk of **duplicated gate logic** unless one shared entitlement model/type is introduced early.
- Because R020 is still open, mobile UI verification remains adjacent risk. S01 should prefer store/view-model tests plus truthful UI caveats rather than claiming broader iOS proof than the repo can currently execute.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI iOS entitlement/status surfaces | `swiftui` | installed |
| Frontend workspace/paywall/status UI | `frontend-design` | installed |
| React / Next.js route and rendering quality | `vercel-react-best-practices` | installed |
| Stripe subscriptions + checkout/webhooks | `wshobson/agents@stripe-integration` | available — promising; install with `npx skills add wshobson/agents@stripe-integration` |
| StoreKit 2 / iOS monetization | `dpearson2699/swift-ios-skills@storekit` | available from prior milestone research; still the most relevant dedicated StoreKit skill noted locally |
| Alternate Apple monetization guidance | `rshankras/claude-code-apple-skills@monetization` | available — lower confidence, 29 installs; install with `npx skills add rshankras/claude-code-apple-skills@monetization` |
| Postgres entitlement schema design | `neon-postgres` | installed |
| General Postgres schema design | `wshobson/agents@postgresql-table-design` | available — promising; install with `npx skills add wshobson/agents@postgresql-table-design` |

## Sources

- Free/paid packaging and over-limit behavior are explicitly defined as “up to 20 contacts,” with existing contacts still viewable after hitting the limit, and backend-shared entitlements named in the recommended stack. (source: local repo `PRODUCT_PRD.md`)
- `RelationshipMemoryStore` is the authoritative creation/finalize/query boundary, already enforcing finalize-time validation and owning recent/recalI/sync metadata seams. (source: local repo `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- `DraftFinalizeValidator` currently encodes explicit, stable finalize-block reasons, providing the pattern S01 should extend for over-limit behavior. (source: local repo `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift`)
- `CaptureFlowViewModel` shows how store failures become visible user diagnostics rather than hidden internal errors. (source: local repo `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`)
- `PeopleOrganizationViewModel` is the current workspace/read-model seam and should carry entitlement-aware read/search/gate projections instead of splitting web-only semantics. (source: local repo `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- `SyncStatusViewModel` and `SyncStatusView` provide the repo’s strongest operational-status pattern for badge text, failure details, retry surface, and durable diagnostics. (source: local repo `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- `AppLaunchConfiguration` proves environment-selected runtime seams already exist and can be extended for entitlement runtime/testing selection. (source: local repo `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`)
- The backend schema currently includes sync/user/contact data only and has no entitlement or subscription tables, confirming S01 requires additive schema work. (source: local repo `backend/schema/sync-schema.sql`)
- The web companion snapshot and live runtime already use explicit payload contracts and structured live error codes, making them the correct extension seam for entitlement summary and gate data. (source: local repo `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Stripe docs recommend backend-created customer sessions, verified webhook handling, and using Customer Portal / entitlements components rather than inventing custom subscription lifecycle logic. (source: Context7 `/websites/stripe`, query: `subscriptions checkout customer portal webhooks entitlements best practices for multi-platform web and iOS app access`)
- Apple StoreKit docs emphasize current entitlements / subscription status APIs and subscription status updates, reinforcing that StoreKit state should be observed and reconciled rather than hand-modeled locally. (source: Context7 `/websites/developer_apple_storekit`, query: `StoreKit 2 subscriptions currentEntitlements appAccountToken app store server notifications subscription status best practices`)
- Next.js App Router docs confirm search params in server pages opt routes into dynamic rendering and request-fresh data should use dynamic rendering / `cache: 'no-store'`, which matters for entitlement-aware workspace pages. (source: Context7 `/vercel/next.js`, query: `App Router route handlers server components search params dynamic rendering no-store patterns`)
