# Decisions Register

<!-- Append-only. Never edit or remove existing rows.
     To reverse a decision, add a new row that supersedes it.
     Read this file at the start of any planning or research phase. -->

| # | When | Scope | Decision | Choice | Rationale | Revisable? |
|---|------|-------|----------|--------|-----------|------------|
| D001 | M001 | arch | Launch surface priority | iPhone-led product with meaningful secondary web companion | User chose app-first while still wanting cross-surface continuity in M001 | Yes — if milestone scope changes materially |
| D002 | M001 | arch | Initial account model | Local-first before signup with later account-backed sync | Offline capture must not be blocked by account creation | No |
| D003 | M001 | scope | M001 capture inputs | Business cards, event badges, and quick add only | These are the highest-value launch capture paths and keep scope disciplined | Yes — if explicitly expanded later |
| D004 | M001 | scope | Free-tier search baseline | Core everyday contextual search remains free | Search is one of the top success features and cannot be stripped from the habit loop | No |
| D005 | M001 | pattern | Early merge strategy | Conservative auto-merge with user confirmation outside high-confidence cases | Incorrect silent merges damage trust more than duplicate review | No |
| D006 | M001 | scope | Follow-up workflow timing | Follow-up reminders are later paid-layer work, not M001 core | The first milestone must stay centered on capture, recall, and circles | Yes — if monetization strategy changes |
| D007 | M001 | scope | HubSpot sequencing | HubSpot is phased after core relationship-memory validation | The product must prove independent value before CRM integration | No |
| D008 | M001 | pattern | Event handling in M001 | Events are light but real contextual objects in M001 | Event context matters early, but a heavy event product would bloat the milestone | Yes — if user later promotes event depth |
| D009 | M001 | scope | AI enrichment timing | Broad AI enrichment is deferred beyond early milestones | Early roadmap should prove fundamentals before adding AI-heavy scope | Yes — if differentiation strategy changes |
| D010 | M001 | launchability | Packaging baseline | Free supports up to 20 contacts; paid unlocks unlimited contacts and premium capabilities | User accepted current packaging direction as the working launch contract | Yes — pricing values may be refined later |
| D011 | M001 | planning | Product milestone structure | Four milestones with web workspace merged into sync/billing and integrations phase | User wanted the roadmap collapsed from five milestones into four by merging web and launch-system work | Yes — roadmap reassessment may later split phases |
| D012 | M001/S01 | planning | Verification strategy | Start S01 with real iPhone app/unit/UI test targets and failing slice-specific tests before implementation | The slice is greenfield and needs executable proof for persistence, validation, and user-facing capture/review behavior rather than prose-only planning | No |
| D013 | M001/S01 | pattern | Capture architecture boundary | All capture entrypoints funnel through one draft-first pipeline with shared validation and finalize into separate Contact, Encounter, and SourceCapture records | This preserves offline trust, keeps quick add consistent with scan flows, and protects downstream slices from flattened encounter/context data | No |
| D014 | M001/S01 | observability | Capture diagnostics surface | Persist per-draft processing state, stable validation failure reasons, and redacted lifecycle events as the inspection surface for capture failures | Future agents need durable, non-secret diagnostics to localize draft/extraction/finalize problems without reproducing blind | Yes — if a better durable diagnostic surface emerges later |
| D015 | M001/S01/T03 | pattern | OCR fixture boundary | Fixture-backed OCR stays behind a replaceable `TextExtractionServicing` boundary while scan imports persist a source asset reference before extraction starts | This keeps card and badge flows on the same draft-first pipeline as future live OCR without coupling tests or the UI to one extraction implementation | Yes — when a production OCR service replaces the fixture implementation |
| D016 | M001/S01/T04 | persistence | Runtime local store location | Use a disk-backed SwiftData store under Application Support with launch-argument reset support | S01 must prove relaunch recovery for drafts and saved contacts while keeping tests deterministic from a clean state | No |
| D017 | M001/S01/T04 | ux | Recovery verification surface | Treat the People tab recovery row as the durable user-facing recovery entrypoint for unfinished drafts | This is the stable offline continuity surface that survives relaunch and is more trustworthy than timing-sensitive immediate post-scan navigation | Yes — if a later slice introduces a stronger primary recovery surface |
