# M002/S03 — Research

**Date:** 2026-03-11

## Summary

S03 owns **R008 (conservative repeat-encounter matching)** and **R021 (higher-quality capture review, enrichment, and draft confidence handling)**, while also materially supporting **R010 (failure visibility)**, **R012** follow-through on imported-source trust, and **R024** for the touched review/detail surfaces. The codebase coming out of S01 and S02 is in a good position for this slice: live continuity is already proven for the supported contact/source-capture boundary, and imported-source provenance, diagnostics, and confidence now flow end-to-end through draft state, review UI, persistence, and people detail surfaces.

The main gap is that the product still has **no real duplicate/match decision boundary** between “normalize/import draft” and “finalize into a saved contact.” Today every draft is finalized into a new `Contact` with the draft UUID, and encounter history is attached only to that newly created record. That means S03 cannot satisfy R008 by tweaking copy or confidence badges alone; it needs a real review-time decision model for: (1) high-confidence auto-merge, (2) ambiguous confirmation-first behavior, and (3) explicit preserve-as-new behavior. The safest implementation path is to add a **store-backed candidate matching contract plus merge decision state on the draft review flow**, then extend persistence/finalization to either create a new contact or append a new encounter/source capture to an existing contact while preserving inspectable diagnostics.

## Recommendation

Take a **review-first, persistence-backed matching approach**.

Specifically:
- add a dedicated match-candidate contract at the `RelationshipMemoryStore` boundary
- compute conservative candidate matches from identity/contact fields plus imported-source provenance and recent encounter context
- surface those candidates in `CaptureFlowViewModel` and `DraftReviewView` with explicit trust cues
- only auto-merge at genuinely high confidence; otherwise require confirmation
- persist the merge decision outcome and attention state so future agents and users can inspect what happened

Why this approach:
- It matches existing architecture decisions from M001/M002: keep durable truth in the store, keep UI thin, preserve failure visibility, and bias toward conservative/reversible behavior.
- It avoids a dangerous anti-pattern where the view invents its own duplicate heuristics separate from persistence.
- It uses the exact S02 data already available: imported-source confidence, diagnostics, raw source reference, and saved source-capture continuity.
- It creates a reusable seam for later web workspace and enrichment work instead of baking one-off match logic into `DraftReviewView`.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Draft lifecycle and review orchestration | `CaptureFlowViewModel` + `RelationshipMemoryStore` | S03 should extend the existing draft-first pipeline, not create a parallel import/matching save path. |
| Imported-source provenance and trust cues | `ImportedSourceModels.swift`, `ContactDraft` import fields, `DraftReviewView` source section | S02 already established the trustworthy fields S03 needs for confidence, diagnostics, and provenance. |
| Persisted continuity/inspection surfaces | `Contact`, `SourceCapture`, sync metadata, `PeopleOrganizationViewModel` detail snapshots | These give S03 durable post-save proof surfaces for merged/new-contact outcomes and later continuity verification. |
| Recall-style candidate ranking patterns | `RelationshipMemoryStore.fetchContacts(matching:)` + `ContactRecallMatchReason` | The store already has a tested pattern for deterministic matching/ranking metadata. Reuse that shape conceptually for duplicate-candidate output rather than inventing opaque scoring in the UI. |

## Existing Code and Patterns

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — authoritative draft orchestration boundary. Imported sources already flow through `startEmailSignatureImport`, `startLinkedInImport`, and `startPhoneContactImport`; this is the correct place to trigger candidate matching and expose review-time merge decisions.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — current review UI already shows confidence, provenance, diagnostics, and finalize blockers. It is the natural place to add candidate-match cards, confirmation controls, and visible trust cues.
- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — already stores import provenance, raw source text/reference, contact identifier, diagnostics, confidence, and error code. This is the right persistence seam for draft-level matching metadata and user merge decisions.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — currently creates drafts, updates drafts, and finalizes every draft into a brand-new `Contact`. S03 likely needs new APIs here for match candidate lookup and conditional finalize/merge behavior.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — existing person detail/timeline projection can verify whether encounter history and imported source labels survive a merge path. It may need richer source/encounter rendering once multiple captures or merged encounters exist.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current detail view only lightly surfaces source capture info. S03 may need better saved-memory enrichment/trust presentation here, especially if merge results should be visible after save.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — current truthful regression surface for imported-source draft creation and validation blockers. Extend this for candidate matching state and explicit merge/new-contact outcomes.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — current persistence proof for imported-source save paths. Extend this to prove ambiguous match confirmation, encounter preservation, and merged-source continuity.
- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` — fastest signal for conservative parsing quality. Matching quality should consume these outputs rather than weakening them with aggressive assumptions.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — executable UI surface for imported flows. This is the best starting point for S03 confirmation-flow UI tests.

## Constraints

- **Local-first must remain intact.** S03 cannot make duplicate evaluation or review completion depend on backend availability; matching must work against local persisted truth and sync later through the already-proven S01 seam.
- **Silent merges are unacceptable.** D005 and R008 make conservative, reversible behavior a hard product constraint.
- **S01’s live continuity proof boundary is narrow.** The trustworthy hosted seam is contact/source-capture continuity, not a broad all-entity claim. S03 verification should stay inside that proven boundary.
- **Current finalization path assumes new-contact creation.** `finalizeDraft(id:)` instantiates `Contact(id: draft.id, ...)`, so merge support requires explicit persistence changes rather than minor view tweaks.
- **Existing UI proof caveat still exists outside S02.** The older S01 relaunch UI regression is still red, so S03 should prefer extending already-green imported-source UI proof surfaces rather than leaning on the broader unstable capture relaunch path.
- **Imported-source heuristics are intentionally conservative.** S03 should not “improve” enrichment by backsliding into guessed identity/company/role data that S02 deliberately avoided.

## Common Pitfalls

- **Putting duplicate logic only in the view model** — avoid this by making `RelationshipMemoryStore` the authoritative candidate/merge boundary. The UI should display decisions, not own identity truth.
- **Overloading one confidence number to mean everything** — current code has `draft.confidenceScore`, `draft.importConfidenceScore`, per-source confidence, and encounter confidence. S03 should separate extraction confidence from match confidence so users understand what is uncertain.
- **Destroying encounter/source history on merge** — a correct S03 merge must append new encounter context and source capture provenance to the existing person record, not replace old memory.
- **Hiding ambiguous states behind disabled save buttons only** — R010 requires inspectable attention-state behavior. Ambiguous matches need an explicit visible explanation and durable diagnostic/match state, not just a blocked CTA.
- **Assuming one source capture per person forever** — `PersonDetailView` currently highlights only the first source capture section. Merge scenarios likely produce multiple captures and expose weak post-save UX if the view is not updated.
- **Using aggressive identity guesses from sparse imports** — phone contacts and sparse signatures intentionally emit diagnostics today; S03 should treat those diagnostics as reasons to lower match confidence or require confirmation, not as prompts to merge harder.

## Open Risks

- The current data model does not yet expose a stable persisted representation of “candidate matches,” “user chose merge,” or “merge was auto-confirmed.” Without this, post-failure inspection will be weak even if the behavior works.
- Merge behavior may complicate sync semantics because a draft no longer maps 1:1 to a new contact ID. S03 should confirm that the chosen merge path keeps sync metadata truthful for the surviving contact record.
- Existing people detail/timeline projection currently uses one derived `sourceLabel` from the first source capture for all encounter rows. After merges, this may become misleading.
- Confidence UI could become noisy or misleading if extraction confidence, import confidence, and match confidence are visually conflated.
- The Contacts-framework import path uses deterministic UI-test fixtures today; if S03 adds matching UI on top, the fixtures must be chosen carefully so tests cover both ambiguous and high-confidence cases.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed at `~/.gsd/agent/skills/swiftui/SKILL.md`) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available |
| SwiftData | `charleswiltgen/axiom@axiom-swiftdata` | available |
| Contacts framework | `dpearson2699/swift-ios-skills@contacts-framework` | available |

Install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add dpearson2699/swift-ios-skills@swiftdata`
- `npx skills add dpearson2699/swift-ios-skills@contacts-framework`

## Sources

- S03 owns R008 and R021, and supports R010/R024 via improved trust and review surfaces (source: preloaded `.gsd/REQUIREMENTS.md`)
- S01 proves live continuity only for the supported contact/source-capture boundary and leaves the broader relaunch UI caveat unresolved (source: preloaded `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`)
- S02 already established imported-source provenance, diagnostics, confidence, and saved-source continuity as the foundation S03 should reuse directly (source: preloaded `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md`)
- `CaptureFlowViewModel` currently normalizes imported sources into drafts and always routes final save through the existing finalize path, with no duplicate/match review step yet (source: `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`)
- `DraftReviewView` already exposes confidence, provenance, raw source reference, diagnostics, and finalize blockers, making it the correct S03 review surface (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- `ContactDraft` already persists imported-source provenance and diagnostics but has no persisted match-candidate or merge-decision fields yet (source: `AllMyCircles/Features/Capture/Models/ContactDraft.swift`)
- `RelationshipMemoryStore.finalizeDraft(id:)` currently always creates a new `Contact` from the draft UUID and appends encounter/source captures there, so merge support requires a new persistence branch (source: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- `PeopleOrganizationViewModel` and `PersonDetailView` provide the main post-save inspection surface, but current source rendering is still simplistic for multi-capture/merged histories (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Existing truthful tests already cover imported normalization, draft review blockers, persistence, and UI entrypoints, and should be extended rather than replaced for S03 (source: `AllMyCirclesTests/Capture/ImportNormalizationTests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
