# M002/S02 — Research

**Date:** 2026-03-11

## Summary

S02 directly owns R011 and R012, and supports R021, R024, and the future trust work in R008. The current codebase already has the right high-level seam for this slice: every capture path creates a `ContactDraft`, review happens in `DraftReviewView`, and finalization normalizes into the existing `Contact` / `Encounter` / `SourceCapture` model through `RelationshipMemoryStore.finalizeDraft`. That means S02 should not invent a parallel import subsystem. It should add new ingestion entrypoints that all end by creating or updating the same draft-first pipeline.

The most important implementation constraint is that the current draft model and source metadata are still shaped around three capture kinds only: business card, badge, and manual quick add. Email signature paste, LinkedIn URL import, and phone contact import can fit the current contact fields, but not cleanly enough if we keep pretending they are just `manualQuickAdd`. S02 should therefore extend provenance and entrypoint enums first, then add lightweight source-specific parsing/import helpers that normalize into the draft model while preserving source type, confidence, and import diagnostics. That is the cleanest path to deliver R011/R012 now without undermining S03’s review-quality and conservative-matching work.

## Recommendation

Implement S02 as a thin normalization layer on top of the existing draft-first architecture:

1. extend capture/source enums and draft/source metadata for the three new input types
2. add source-specific import services that map raw input into normalized draft fields plus provenance/diagnostics
3. expose new capture entrypoints in the mobile capture UI and, if needed for continuity/workspace visibility, in the web companion read model only after the mobile draft path is solid
4. prove the slice mostly at unit/store/view-model level first, because S01 still leaves one unrelated red iOS relaunch UI regression in place

This approach reuses the tested `createDraft -> review -> finalizeDraft -> sync/web continuity` seam instead of hand-rolling a second ingestion pipeline. It also sets up S03 cleanly: better enrichment, confidence presentation, and conservative repeat-contact handling can consume normalized source metadata rather than reverse-engineering raw text later.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| New ingestion flows need persistence, review, and save behavior | `CaptureFlowViewModel` + `RelationshipMemoryStore.createDraft/updateDraft/finalizeDraft` | This is already the verified draft-first boundary for every capture path and preserves local-first behavior. |
| Review UI for imperfect imports | `DraftReviewView` + `ValidationStatusCard` + current diagnostics surface | The app already has a review/edit/save screen with confidence and validation affordances; S02 should extend it, not replace it. |
| Web continuity of saved normalized contacts | `web-companion/lib/data/live-people.ts` and `web-companion/lib/data/people.ts` | S01 already established the truthful live/seed seam and structured failure surfaces; S02 should plug normalized saved data into that existing boundary. |
| SwiftData persistence and draft/finalized schema flow | Existing `ContactDraft`, `SourceCaptureDraft`, `Contact`, `SourceCapture` models | Adding source-aware fields to the current models is safer than introducing separate import-only records. |

## Existing Code and Patterns

- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — current orchestration seam for quick add and scan imports. New source types should land here or in small helpers called from here.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative normalization/finalization boundary. It already turns drafts into `Contact`, `Encounter`, and `SourceCapture` plus sync metadata.
- `AllMyCircles/Features/Capture/Models/ContactDraft.swift` — current normalized draft shape already has the identity fields needed for email signature, LinkedIn, and phone contact imports.
- `AllMyCircles/Features/Capture/Models/SourceCaptureDraft.swift` — currently only preserves `captureKind`, filename/reference, extracted text, confidence, and import error code. This is the most obvious place to extend provenance for source-specific imports.
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — current save rules are intentionally broad: identity can be name, company, email, phone, or LinkedIn; encounter context is still required. This is compatible with the PRD’s new sources, but phone-contact imports may surface friction if the imported contact lacks real encounter context.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — current mobile entry menu only exposes Quick Add, Business Card, and Event Badge. S02 needs new entrypoints here.
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — simplest existing import UI to reuse for text/URL-based flows, especially email signature paste and LinkedIn URL import.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — current review screen is field-based and already includes LinkedIn, notes, source, diagnostics, and validation blockers. It is the right extension point for source-aware confidence and provenance.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — reads finalized contacts and source captures into person detail snapshots. Useful for proving normalized imported sources remain visible after save.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already shows LinkedIn and source-capture file labels. S02 can extend this to surface imported-source provenance without a new detail architecture.
- `backend/schema/sync-schema.sql` — hosted continuity schema already has generic `contacts` and `source_captures` tables with `capture_kind`, `extracted_text`, and confidence. Good news: S02 likely fits the current backend contract unless richer provenance fields are needed.
- `web-companion/lib/data/live-people.ts` — structured live-read seam introduced in S01. Important constraint: S02 should not assume new backend payload fields exist unless mobile/backend/web mapping is updated together.

## Constraints

- S02 owns R011 and R012, but must deliver them through the existing local-first draft pipeline; backend availability cannot become a prerequisite for import.
- S01’s proven hosted continuity boundary is intentionally narrow: contact plus source-capture continuity. S02 should build on that supported boundary, not assume full live entity coverage for every new related object.
- Current capture enums are too narrow: `CaptureEntryPoint` only has `.businessCard`, `.eventBadge`, `.quickAdd`; `SourceCaptureKind` only has `.businessCardImage`, `.eventBadgeImage`, `.manualQuickAdd`.
- `DraftFinalizeValidator` still requires encounter context. This preserves trust, but it means phone contact import cannot simply dump contacts straight into saved records without a review/context step.
- `CaptureFlowViewModel.refreshState()` only restores the most recent unfinished draft. If S02 introduces multi-step imports or imported-source retries, it should preserve that simple recovery model rather than creating multiple partially-restored drafts accidentally.
- The current web companion snapshot types (`PersonDetail`, `SourceCapture`) are generic and can likely absorb new capture kinds, but only if their string enums and display mapping are kept in sync with mobile/backend writes.

## Common Pitfalls

- **Treating new imports as “just quick add with prefilled fields”** — this hides provenance and makes S03 confidence/review work much harder. Extend `CaptureEntryPoint` and `SourceCaptureKind` first.
- **Overfitting validation to scanned-card assumptions** — email signature paste and LinkedIn URL imports may have sparse identity fields or no encounter data. Keep the shared finalize rules, but make source-specific review guidance explicit instead of silently weakening trust rules.
- **Making Contacts permission/state the center of the architecture** — device-contact import is one source, not the model. Normalize imported contacts into the same draft shape and keep Contacts-specific logic isolated in a service/adapter.
- **Losing raw source material too early** — email signature and LinkedIn imports benefit from keeping raw text/URL in `SourceCaptureDraft.extractedText` or equivalent provenance fields so review and later debugging remain inspectable.
- **Assuming web work is optional** — even if S02 is mobile-led, finalized imported contacts still have to survive the S01 continuity seam. At minimum, verify that the generic web read-model still renders imported records without breaking on new source kinds.
- **Coupling S02 to dedupe/merge automation** — conservative repeat-encounter matching belongs primarily to S03/R008. S02 should preserve enough normalized identity/source metadata for matching, not prematurely auto-merge imported people.

## Open Risks

- Phone contact import may create lots of low-context records that fail the current encounter-context rule, producing a poor first-run UX unless the flow scaffolds a minimal encounter step or clear prompt.
- LinkedIn URL import quality is only as good as the chosen normalization rule. If S02 just stores arbitrary pasted URLs, downstream enrichment/review may feel fake rather than helpful.
- Email signature parsing can look deceptively easy but real signatures vary wildly. A brittle regex-only parser could create more review friction than value unless the slice keeps parsing conservative and inspectable.
- If richer provenance fields are added to mobile SwiftData models but not to the backend/web contract, continuity proof may pass superficially while silently discarding source-specific detail.
- S01 still leaves one red capture relaunch UI regression, so S02 should avoid making its closeout proof depend entirely on broad iOS UI-suite green status.

## Requirement Targeting

### Primary slice-owned requirements
- **R011 — Email signature ingestion**
  - Need a paste-first flow that creates or enriches a draft contact.
  - Must preserve source provenance and imperfect parsing diagnostics.
  - Best fit: new capture entry + parser/normalizer + draft review.

- **R012 — LinkedIn URL and phone contact import**
  - LinkedIn URL import likely starts as normalization/validation of user-supplied URLs into draft identity fields plus source provenance.
  - Phone contact import needs device permission handling and a conservative mapping from `CNContact` fields into `ContactDraft` without bypassing review.

### Supported requirements
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S02 should preserve enough source metadata, raw source text, and confidence/import-error surfaces so S03 can present stronger review quality.

- **R024 — Bento-guided premium UI refresh for touched M002 surfaces**
  - S02 should avoid throwaway utilitarian import UI. Even if the full Bento refresh lands in S04, the new S02 capture entrypoints should be designed as touched surfaces, not temporary junk.

- **R008 — Conservative repeat-encounter matching**
  - S02 should not implement aggressive merge behavior, but it should normalize stable identifiers (email, phone, LinkedIn, names, org) and provenance so S03 can compare imports conservatively.

## Technology and Skill Discovery

Key technologies directly relevant to this slice:
- SwiftUI
- SwiftData
- Apple Contacts / ContactsUI framework
- Next.js web companion runtime

Installed skills already available and directly relevant:
- `swiftui` — installed project/user skill; relevant for SwiftUI app flow design and implementation
- `frontend-design` — installed skill; relevant because S02 touches user-facing capture UI and should avoid throwaway design even before S04

Promising external skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftData | `charleswiltgen/axiom@axiom-swiftdata` | available via `npx skills add charleswiltgen/axiom@axiom-swiftdata` |
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available via `npx skills add dpearson2699/swift-ios-skills@swiftdata` |
| Contacts framework | `dpearson2699/swift-ios-skills@contacts-framework` | available via `npx skills add dpearson2699/swift-ios-skills@contacts-framework` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |

Notes:
- The Contacts-framework skill is the most directly relevant missing skill for phone contact import.
- The SwiftData skills are relevant if S02 expands persisted source metadata or needs model migration guidance.
- The Next.js skill is lower priority for S02 than the iOS-side skills because the slice’s core risk is normalization/import on mobile, not new App Router architecture.

## Library / Documentation Notes

Context7 was useful for SwiftUI/Contacts integration guidance:
- Apple SwiftUI docs expose `contactAccessPicker(isPresented:completionHandler:)`, which is specifically relevant when authorization is limited rather than full.
- This suggests S02 should treat permission state explicitly instead of assuming one happy-path picker flow for device contacts.
- If the implementation uses UIKit `CNContactPickerViewController` bridging instead, it should still preserve the same permission-state awareness.

## Implementation Guidance for the Plan Phase

Recommended execution order:
1. extend source enums and any persisted source metadata required for the new imports
2. add normalization/import helpers:
   - email signature text -> parsed identity/contact fields + raw signature provenance
   - LinkedIn URL -> canonicalized URL + optional inferred handle/name hints if available without brittle scraping
   - device contact -> selected `CNContact` fields -> `QuickAddDraftInput` or direct draft creation payload
3. add new UI entrypoints in `CaptureHomeView` and dedicated lightweight import screens where source-specific input is needed
4. route all three through `CaptureFlowViewModel` into the shared review screen
5. add unit tests first around normalization and draft creation
6. add store/view-model tests proving finalized imported contacts appear in people/detail/read-model surfaces
7. run `bash scripts/verify-s01-live-continuity.sh` as a regression guard once saved imported contacts hit the contact/source-capture boundary

Recommended test additions:
- parser tests for realistic email signatures, especially partial or noisy signatures
- canonicalization tests for LinkedIn URL variants
- phone-contact mapping tests for sparse contacts and multi-value fields
- `CaptureFlowViewModel` tests for each new source type creating drafts with correct `captureEntryPoint`, `sourceCapture.captureKind`, raw source text/reference, and validation diagnostics
- `RelationshipMemoryStore` tests proving normalized imports finalize into existing contact/source-capture structures without bypassing encounter requirements
- people/detail snapshot tests proving imported-source labels remain visible after save

## Sources

- Existing capture inputs and launch priority place email signature, LinkedIn URL, and phone contact import immediately after cards, badges, and manual entry (source: `PRODUCT_PRD.md`)
- Shared draft-first pipeline and draft diagnostics already exist in `CaptureFlowViewModel` and `DraftReviewView` (source: `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Current draft save rules already allow identity via organization/email/phone/LinkedIn but still require encounter context (source: `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift`)
- Finalized contacts and source captures normalize through `RelationshipMemoryStore.finalizeDraft` and already feed sync metadata (source: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- People detail/read-model surfaces already expose LinkedIn and source-capture summaries for saved contacts (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Hosted continuity schema already supports generic contact/source-capture persistence with `capture_kind`, `extracted_text`, and confidence fields (source: `backend/schema/sync-schema.sql`)
- S01 forward intelligence warns that hosted continuity is real but intentionally narrow and that later slices should build on the proven contact/source-capture boundary, not assume broader live coverage (source: `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`)
