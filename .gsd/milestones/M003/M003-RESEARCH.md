# M003 — Research

**Date:** 2026-03-11

## Summary

M003 should start by proving the **authoritative entitlement contract and limit enforcement path**, not by building broad workspace UI first. The biggest launch risk in this milestone is not whether the web companion can render more cards — it is whether free-vs-paid state, contact limits, and premium workflow gates stay coherent across backend, web, and iOS. The current codebase already has strong reusable seams for local truth, synced read models, visible failure state, and shared Bento UI. What it does **not** yet have is any billing, subscription, entitlement, export, reminder, or limit-enforcement runtime. That means slice ordering should first establish the backend/system contract for plan state and visible gating, then add follow-up/workspace capabilities on top of that contract rather than inventing premium-only UI before the access model exists.

The primary recommendation is: **reuse the existing store-owned truth + view-model projection + explicit diagnostic surfaces pattern everywhere in M003.** `RelationshipMemoryStore`, `PeopleOrganizationViewModel`, the live web snapshot seam, and the sync status surfaces already define how this product stays inspectable and agent-friendly. M003 should extend those seams with additive entitlement, follow-up, and workspace projections instead of creating page-local logic or separate web-only semantics. For monetization, the backend must be the source of entitlement truth; Stripe and StoreKit 2 should feed it, not compete with it. For workspace growth, the safest first proof is advanced search/filtering and bulk organization on the existing read model, followed by export and follow-up inbox workflows once the entitlement and limit contracts are stable.

## Recommendation

Take M003 in this order:

1. **Prove the entitlement boundary first**: backend-authenticated entitlement snapshot, free-tier 20-contact enforcement, visible blocked-create behavior, and premium gate surfaces on both web and iOS.
2. **Then add follow-up workflow on the existing people/timeline model**: a dedicated inbox/reminder projection that reuses contacts, encounters, circles, and recall context rather than inventing a generic CRM task model.
3. **Then expand the web workspace**: advanced search/filtering, bulk organization edits, and file export on the existing people read-model seam.
4. **Only after that, wire real purchase flows**: Stripe checkout/portal and StoreKit 2 purchase/entitlement refresh feeding the same backend entitlement store.

Why: the current repo is already optimized around authoritative model/store boundaries, cross-surface read-model reuse, and visible failure diagnostics. If M003 starts with flashy workspace UI or disconnected billing integrations, it will likely create entitlement drift, duplicated filtering logic, and hidden launch bugs. The safest path is contract-first, then projection/UI.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Web billing flows for subscriptions and management | Stripe Checkout + Customer Portal + verified webhooks | Stripe already provides subscription lifecycle, portal UX, and eventing; hand-rolling billing state or card flows would create avoidable security and operability risk. |
| iOS subscription purchase state | StoreKit 2 transactions, current entitlements, subscription status, and App Store Server Notifications | Apple owns the purchase ledger on iOS. Local-only receipt heuristics or custom polling will drift and break cross-platform trust. |
| Cross-platform premium access truth | Backend entitlement table/snapshot derived from Stripe + StoreKit events | R023 explicitly requires backend-authoritative entitlements. Let providers feed one canonical access model rather than gating features independently per surface. |
| Desktop workspace querying | Existing `PeopleOrganizationViewModel` + `RelationshipMemoryStore` read-model/search seams | The app already has a people/circles/detail/recall projection model. Reusing it avoids web-only search semantics and keeps iOS/web continuity coherent. |
| Live web data transport | Existing `getLiveCompanionSnapshot` / `buildPeopleSnapshot` seam | The web companion already expects an authenticated snapshot contract with structured failure codes. Extend that instead of inventing page-specific fetch shapes. |
| Export formats | Standard CSV/JSON file export | Export is a solved problem. A simple, explicit file export is more trustworthy and scope-safe than bespoke “reporting” systems in this milestone. |
| In-product follow-up workflow | Existing contact + encounter timeline model with additive reminder/follow-up records | Follow-up should attach to the current relationship-memory graph; a separate CRM-style tasks subsystem would dilute product semantics and add mapping overhead. |

## Existing Code and Patterns

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — the authoritative local model boundary. It already owns draft creation/finalize, matching, sync metadata, recent contacts, and recall/search support. M003 should extend this store additively for contact-limit checks, follow-up records, export queries, and workspace bulk mutations.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — the current organization/read-model projection seam for recent people, circles, detail snapshots, recall state, and memberships. This is the right pattern to extend for advanced search filters, timeline visibility, follow-up inbox projections, and bulk selection state.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — shows the established pattern of store-owned truth with view-model orchestration and explicit diagnostics. Limit enforcement for free-tier creation should follow this model rather than being buried only in UI controls.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — the best existing example of a durable user-visible status surface with failure details, retry behavior, and consistent labels. Entitlement sync and billing attention states should copy this “visible failure, inspectable summary” approach.
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift` — current sequential, authoritative sync orchestration. The same orchestration mindset should apply to entitlement refresh/reconciliation: explicit phases, inspectable errors, and one owner of state transitions.
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` — proves the codebase already supports environment-selected live backend adapters and structured failure codes. Billing/entitlement and workspace APIs should preserve this explicit contract style instead of silent fallback behavior.
- `backend/schema/sync-schema.sql` — current backend schema includes app users, sync runs, contacts, circles, encounters, source captures, and attention views, but **no entitlement, subscription, pricing, reminder, or export tables yet**. M003 must therefore be additive at the schema layer.
- `web-companion/lib/data/people.ts` — defines the current web snapshot contract: recent people, circles, peopleById, search results, and sync panel. This is the natural expansion point for workspace snapshot fields like bulk-selection metadata, export eligibility, follow-up counts, and entitlement summary.
- `web-companion/lib/data/live-people.ts` — already enforces snapshot shape validation and structured live errors such as `sync.live.auth_missing`, `sync.live.config_missing`, and `sync.live.invalid_payload`. M003 should maintain this failure-code discipline for workspace and entitlement endpoints.
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` — current Bento web surfaces are still “companion” read views, not a true workspace. They already reuse shared primitives and the existing data seam, so M003 should expand these routes rather than forking a second shell.
- `web-companion/components/bento-primitives.tsx` and `AllMyCircles/Features/Shared/Bento/*` — shared premium UI vocabulary already exists. Workspace/paywall/billing/follow-up surfaces should use these instead of introducing a parallel visual system.
- `AllMyCircles/Core/Support/AppLaunchConfiguration.swift` — proves runtime env-driven feature/backend selection already exists. This is useful for staged entitlement runtimes, StoreKit test configuration, and local-vs-live billing verification.

## Constraints

- **Backend entitlement truth is mandatory.** Milestone context and R023 explicitly require backend-authoritative entitlement state across Stripe, StoreKit 2, and product surfaces.
- **Free-tier search stays useful.** D004 fixed core everyday search as free behavior. M003 can deepen search for paid tiers, but cannot cripple the foundational recall loop to force upgrades.
- **Current schema is sync-focused, not billing-ready.** `backend/schema/sync-schema.sql` has no subscription/entitlement/reminder/export tables, so M003 must introduce additive schema rather than overload sync tables.
- **The web companion still runs on a lightweight node/runtime seam.** The repo has authored Next.js-style TS/TSX files plus JS runtime companions; M003 plans should avoid assuming a full production Next.js toolchain already exists everywhere locally.
- **Verification honesty matters more than green-looking commands.** Prior milestones documented that some Xcode targeted selectors return false-green 0-executed runs. M003 proof should prefer actually executing commands and explicit caveats over plan fiction.
- **The product model must remain relationship-memory-first.** Follow-up, export, advanced search, and premium gating must extend contacts/encounters/circles/source captures rather than introduce CRM-parallel semantics.

## Common Pitfalls

- **Letting Stripe and StoreKit each become “truth.”** If web checks Stripe directly and iOS checks StoreKit directly, entitlement drift is inevitable. Always collapse provider events into one backend entitlement snapshot that surfaces consume.
- **Paywalling the habit loop instead of the expansion layer.** R009 and D004 lock in a useful free product. Blocking core recall/search or hiding existing contacts after limit reach would damage trust and break the launch contract.
- **Creating web-only workspace query logic.** The repo already has store/view-model/search seams. Re-deriving advanced search independently in the web layer will create mismatch with mobile and later export/follow-up behavior.
- **Turning follow-up into a generic task manager.** The requirement is relationship follow-through, not a broad CRM to-do product. Anchor reminders to contacts, encounter context, and circles; avoid standalone task semantics unless clearly necessary.
- **Making export a giant reporting subsystem.** File-based CSV/JSON export is table stakes; custom dashboards/reports are optional and should not block milestone proof.
- **Hiding free-tier blocks behind disabled buttons only.** Existing product patterns favor explicit visible attention states and diagnostics. When the user hits the 20-contact limit, the product should explain why creation is blocked and what remains available.
- **Skipping failure-path proof for billing/entitlements.** Successful upgrades matter, but launch support pain comes from edge cases: stale entitlements, webhook lag, StoreKit refresh delay, and limit mismatches. M003 slices should prove at least one diagnosable failure/lag path.
- **Overbuilding bulk-edit before proving selection/action semantics.** Start with a narrow but real batch operation set (e.g. circle assignment, reminder scheduling, export selection) before broader spreadsheet-like editing.

## Open Risks

- Billing/entitlement drift remains the highest trust and support risk in the milestone.
- The current backend schema and runtime do not yet reveal what auth provider or server framework owns billing webhooks and entitlement reconciliation; that architectural decision may dominate slice scope.
- Reminder delivery scope is still unresolved: in-product inbox only is much lower risk than email/push/calendar channels.
- Export may force schema or privacy decisions if source captures, diagnostics, or sync metadata are included naively.
- Existing R020 verification caveats remain adjacent risk: if M003 adds iOS billing/paywall surfaces, truthful mobile verification discipline must stay explicit.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| Frontend web workspace / Bento UI | `frontend-design` | installed |
| React / Next.js performance and App Router quality | `vercel-react-best-practices` | installed |
| SwiftUI iOS surfaces | `swiftui` | installed |
| Stripe subscriptions | `wshobson/agents@stripe-integration` | available — promising for checkout/subscriptions/webhook patterns; install with `npx skills add wshobson/agents@stripe-integration` |
| StoreKit 2 | `dpearson2699/swift-ios-skills@storekit` | available — promising for subscription and entitlement sync guidance; install with `npx skills add dpearson2699/swift-ios-skills@storekit` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available, but lower priority because current repo already has strong local patterns; install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Postgres schema design | `neon-postgres` | installed locally in available skills list |

## Requirement Notes

### Table stakes already implied by active requirements

- **Visible contact-limit enforcement with existing-data access preserved** should be treated as table stakes for R009, because the milestone context explicitly requires “hit the contact limit and still view existing data while correctly being blocked from creating more until upgrade.”
- **Shared entitlement snapshot and failure visibility** are table stakes for R023, because backend authority without a visible status surface would recreate the hidden-failure problems M001/M002 deliberately avoided.
- **Advanced search must build on the existing recall/search contract** rather than replace it, because R022 grows the workspace but D004 preserves foundational free recall.
- **Follow-up inbox needs to be relationship-aware** rather than generic, because R013’s wording ties follow-through to remembered relationships.

### Likely omissions / candidate requirements to consider explicitly

These are advisory only and should be promoted only if the user wants them bound:

- **Candidate requirement: entitlement diagnostics surface.** Users and future agents may need a visible “plan status / last entitlement refresh / billing source / pending sync issue” surface analogous to sync diagnostics. This feels strongly aligned with R023 and the project’s existing observability pattern.
- **Candidate requirement: explicit over-limit state behavior.** The repo should likely define whether imports/finalize fail exactly at save time, whether draft creation is still allowed, and whether follow-up/export remain usable while over limit. The milestone context implies some of this, but the exact product contract is not yet explicit.
- **Candidate requirement: export scope contract.** Clarify whether CSV/JSON exports include only contacts, or also encounters, circles, source-capture provenance, and follow-up state. This matters for launch expectations and privacy/trust.
- **Candidate requirement: reminder delivery boundary.** Decide whether M003 is in-product inbox + due dates only, or includes local notifications/email/calendar delivery. Current context leaves this open and it materially affects scope.

### Optional / likely advisory rather than binding

- Rich reporting dashboards paired with export.
- Multi-channel reminder delivery.
- Sophisticated spreadsheet-grade bulk editing beyond a few high-value batch actions.
- Pricing optimization details such as discounts or annual-plan tuning (already deferred as R026).

### Clearly out of scope for M003

- HubSpot sync/mapping/conflict workflows (owned by M004).
- Team sharing / analytics (later milestones).
- Broad AI enrichment expansion.
- Any move that makes HubSpot or another provider the system of record.

## Sources

- Existing milestone context, requirements, and decisions for M003/R009/R013/R022/R023 (source: local repo `.gsd/milestones/M003/M003-CONTEXT.md`, `.gsd/REQUIREMENTS.md`, `.gsd/DECISIONS.md`)
- Current mobile truth/model/query patterns (source: local repo `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`)
- Current sync/failure visibility and live-backend seams (source: local repo `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`, `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift`, `backend/schema/sync-schema.sql`)
- Current web companion snapshot and live runtime contract (source: local repo `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Stripe guidance for customer portal, customer sessions, webhooks, and mobile/digital-goods subscription management (source: Context7 `/websites/stripe`, query: `subscriptions checkout customer portal webhooks entitlements best practices for multi-platform web and iOS app access`)
- Apple StoreKit 2 guidance for subscription status, entitlements, and App Store Server Notifications (source: Context7 `/websites/developer_apple_storekit`, query: `StoreKit 2 subscriptions currentEntitlements appAccountToken app store server notifications subscription status best practices`)
- Next.js App Router guidance for search params and dynamic rendering behavior (source: Context7 `/vercel/next.js`, query: `App Router route handlers server components search params dynamic rendering no-store patterns`)
- Skill discovery results for Stripe, StoreKit, Next.js, React, SwiftUI, and Postgres via `npx skills find` (source: local command output)
