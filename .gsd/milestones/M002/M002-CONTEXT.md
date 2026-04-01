# M002: Productionization, capture intelligence, and memory quality — Context

**Gathered:** 2026-03-11
**Status:** Ready for planning

## Project Description

M002 takes the verified but caveated M001 foundation and turns it into a more production-ready, higher-quality relationship-memory product. This milestone combines three kinds of work that the user wants treated together rather than split apart: fixing known proof and runtime gaps left at M001 closeout, wiring the real hosted backend continuity path behind the existing sync/web seams, and improving the intelligence and trustworthiness of capture/memory behavior so the product handles more real-world inputs with less friction. M002 also includes a Bento-guided refresh for the surfaces it touches so the product feels more premium and intentional while these workflows mature.

## Why This Milestone

M001 proved the product can exist; M002 must prove it can be trusted and feel materially better in real use. Right now the product still carries explicit caveats around live backend wiring, mobile UI-test reliability, and capture/recall proof quality. At the same time, the PRD's next wave of product value lives in smarter ingestion, repeat-encounter matching, additional input sources, and richer draft review quality. Doing only stabilization would leave product differentiation stalled; doing only new intelligence on top of unresolved proof gaps would compound risk. M002 exists to retire both classes of risk together.

## User-Visible Outcome

### When this milestone is complete, the user can:

- use the mobile and web product against a real backend-backed continuity path, with the known M001 sync/web caveats and verification gaps retired
- capture or enrich people from additional inputs such as email signatures, LinkedIn URLs, and phone contacts, review stronger extraction/enrichment output, and trust repeat-encounter matching behavior
- experience a more premium Bento-guided visual system across the updated M002 mobile and web surfaces

### Entry point / environment

- Entry point: iPhone app primary flow plus authenticated web companion/workspace surfaces touched by M002
- Environment: mobile app, browser, backend/auth/database runtime, simulator test environment, and local production-like verification flows
- Live dependencies involved: hosted backend adapter, auth/session path, sync transport, local persistence, device contacts permissions, imported source inputs, and web workspace routes

## Completion Class

- Contract complete means: the real backend continuity seam, additional ingestion inputs, smarter review/matching behavior, and updated M002 visual surfaces exist behind stable tests, artifacts, and contracts
- Integration complete means: mobile, backend, sync, and web continuity actually run through the real hosted adapter, and updated ingestion/matching flows operate end-to-end across the affected surfaces
- Operational complete means: known UI-test execution gaps are retired, failure/attention states remain inspectable, and the product behaves predictably through reconnect, enrichment, and ambiguous-match scenarios

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- a user can create or update relationship-memory data on mobile, synchronize through the real backend path, and observe truthful continuity in the web product without relying on deterministic seed stand-ins
- targeted and full-surface verification for capture, recall, and sync execute the intended UI tests reliably, with the known M001 red paths either fixed or explicitly replaced by stronger proof
- a user can ingest at least one additional non-scan source, encounter an ambiguous repeat-contact scenario, and see trustworthy review/confirmation behavior rather than silent bad merges
- the updated M002 surfaces visibly follow the Bento design direction rather than only preserving the M001 visual baseline

## Risks and Unknowns

- The live hosted backend adapter may expose schema, auth, or sync assumptions that were hidden by the deterministic seed seam — if this goes badly, M001 continuity proof does not survive contact with reality
- The current iOS UI-test instability may reflect deeper app-state, test-harness, or selector issues rather than just command syntax — if unresolved, future milestone proof remains unreliable
- Additional ingestion sources can create poor-quality or inconsistent data shapes that strain the draft-review and matching model — if quality is weak, capture becomes noisier instead of more useful
- Repeat-encounter matching is easy to get wrong in trust-damaging ways — silent false merges would harm the product more than conservative review friction
- A Bento-guided refresh can drift into cosmetic churn if it is not tied to the actual touched workflows and component system

## Existing Codebase / Prior Art

- `.gsd/milestones/M001/M001-SUMMARY.md` — authoritative closeout proof and caveats that M002 must retire
- `.gsd/REQUIREMENTS.md` — updated long-horizon capability contract spanning M002 through M006
- `AllMyCircles/App/AllMyCirclesApp.swift` — app root where session/coordinator wiring already exists
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — durable store/query boundary for capture, organization, and recall state
- `AllMyCircles/Features/Sync/` — existing sync coordinator/status/view-model seams to extend with the real backend path
- `web-companion/` — authenticated continuity/workspace runtime whose seeded adapters need replacement or extension
- `DESIGN_DIRECTION.md` and `screens/bento-*.svg` — Bento/premium design direction that must shape the M002 visual refresh
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, and `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — the current proof surfaces with known execution gaps or regressions

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions — it is an append-only register; read it during planning, append to it during execution.

## Relevant Requirements

- R008 — conservative repeat-encounter matching
- R011 — email signature ingestion
- R012 — LinkedIn URL and phone contact import
- R019 — production-ready backend continuity
- R020 — stable full-surface verification for capture, recall, and sync
- R021 — higher-quality capture review, enrichment, and draft confidence handling
- R024 — Bento-guided premium UI refresh for M002 surfaces
- R010 — preserve failure visibility while intelligence and integration grow

## Scope

### In Scope

- retire M001's live-backend continuity gap by wiring the real hosted backend adapter behind the existing sync/web seams
- fix the known full-suite UI regressions and targeted selector/0-executed test issues affecting capture, recall, and sync proof
- add the next-priority PRD ingestion sources needed for M002: email signature paste, LinkedIn URL import, and phone contact import
- improve draft review quality, enrichment clarity, and conservative repeat-encounter matching/confirmation behavior
- apply the Bento design direction to the mobile and web surfaces substantially touched by this milestone

### Out of Scope / Non-Goals

- billing, paywall enforcement, and cross-platform entitlements
- full HubSpot integration, field mapping, and conflict-resolution operations
- team sharing, analytics, and later large-event/team workflows
- broad AI enrichment beyond the specific capture/memory quality improvements needed in this milestone
- reducing the milestone to pure stabilization with no product capability advancement

## Technical Constraints

- The product must remain local-first; account or backend availability cannot become a prerequisite for first useful capture
- HubSpot remains out of scope for this milestone and must not quietly become part of the backend continuity work
- Matching must remain conservative and reversible when confidence is ambiguous
- Observability must improve or at least remain intact as new input sources and real backend flows are added
- Design refresh work must stay attached to real product surfaces and reusable components, not screenshot-only polish

## Integration Points

- hosted backend adapter and auth/session path — replaces deterministic continuity stand-ins with real runtime wiring
- `RelationshipMemoryStore` and capture/review flows — absorb additional ingestion sources and matching/enrichment behavior
- sync coordinator/status surfaces — carry real backend state while preserving failure visibility
- web companion/workspace routes — consume the real continuity path and updated read-model behavior
- iOS UI-test harness and seeded test environment — must become reliable enough to support future milestone proof
- Bento design assets and direction docs — guide the updated tokens, hierarchy, and touched surfaces

## Open Questions

- Which additional input sources should ship first inside the milestone if all three do not fit cleanly — current PRD priority suggests email signature before LinkedIn URL before phone-contact import
- How much of repeat-encounter matching should be fully automatic versus confirmation-first in M002 — current direction strongly favors conservative automation
- Whether the real backend continuity path should fully replace the seeded local adapter in M002 or coexist behind an explicit environment seam for local testability
- How far the Bento refresh should go in shared component extraction versus targeted screen-by-screen improvement during this milestone
