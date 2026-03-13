import SwiftUI

struct DraftReviewView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    @State private var fullName = ""
    @State private var givenName = ""
    @State private var familyName = ""
    @State private var organizationName = ""
    @State private var roleTitle = ""
    @State private var emailAddress = ""
    @State private var phoneNumber = ""
    @State private var linkedInURL = ""
    @State private var personNotes = ""
    @State private var eventName = ""
    @State private var locationName = ""
    @State private var encounterNotes = ""
    @State private var occurredAt = Date()
    @State private var usesOccurredAt = false
    @State private var inlineError: String?

    var body: some View {
        Group {
            if let draft = viewModel.currentDraft {
                ScrollView {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
=======
                    VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
                    VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
                    VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
                    VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
                        header(for: draft)

                        VStack(alignment: .leading, spacing: 18) {
                            ValidationStatusCard(
                                processingState: draft.processingState,
                                validationResult: viewModel.draftValidationResult ?? DraftValidationResult(failures: []),
                                lastProcessingErrorCode: draft.lastProcessingErrorCode,
                                lastProcessingErrorMessage: draft.lastProcessingErrorMessage,
                                lastProcessingErrorAt: draft.lastProcessingErrorAt
                            )
                            BentoCard(tone: .support) {
                                sourceSection(draft: draft)
                            }
                            BentoCard(tone: draft.matchReviewState == .needsDecision ? .warning : .accent) {
                                matchSection(draft: draft)
                            }
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityIdentifier("draftReviewTrustStack")

                        BentoCard(tone: .neutral) {
                            identitySection(draft: draft)
                        }

                        BentoCard(tone: .support) {
                            encounterSection(draft: draft)
                        }

                        BentoCard(tone: .support) {
                            diagnosticsSection
                        }

                        BentoCard(tone: draft.matchReviewState == .needsDecision ? .warning : .accent) {
                            finalizeSection(draft: draft)
                        }
                        .accessibilityIdentifier("draftFinalizeCard")
                    }
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                    .padding(BentoTheme.Spacing.large)
                }
                .background(BentoTheme.Palette.canvas.ignoresSafeArea())
=======
                    .padding(20)
                }
                .background(BentoTheme.canvas)
                .bentoScreenBackground()
                .tint(BentoTheme.accent)
>>>>>>> gsd/M002/S04
=======
                    .padding(20)
                }
                .background(BentoTheme.canvas)
                .bentoScreenBackground()
                .tint(BentoTheme.accent)
>>>>>>> gsd/M002/S04
=======
                    .padding(20)
                }
                .background(BentoTheme.canvas)
                .bentoScreenBackground()
                .tint(BentoTheme.accent)
>>>>>>> gsd/M002/S04
=======
                    .padding(20)
                }
                .background(BentoTheme.canvas)
                .bentoScreenBackground()
                .tint(BentoTheme.accent)
>>>>>>> gsd/M002/S04
                .navigationTitle("Review Draft")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { loadForm(from: draft) }
                .onChange(of: draft.updatedAt) { _, _ in loadForm(from: draft) }
            } else {
                ContentUnavailableView("No draft to review", systemImage: "square.and.pencil", description: Text("Start a capture or recover an unfinished draft."))
                    .navigationTitle("Review Draft")
            }
        }
    }

    private func header(for draft: ContactDraft) -> some View {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        BentoCard(tone: headerTone(for: draft), emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text(displayName(for: draft))
                    .font(.title2.bold())
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier("draftReviewTitle")

                Text(displayName(for: draft))
                    .font(.headline)
                    .hidden()
                    .accessibilityIdentifier("draftReviewResolvedName")

                Text("Keep import trust, match trust, and finalize readiness separate while you review this draft.")
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)

                HStack(spacing: BentoTheme.Spacing.small) {
                    capsuleLabel(title: draft.captureEntryPoint.rawValue, tone: .active)
                    capsuleLabel(title: draft.processingState.rawValue, tone: headerTone(for: draft))
                    if let confidence = draft.confidenceScore {
                        Text("Confidence: \(confidence.formatted(.percent.precision(.fractionLength(0))))")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                            .accessibilityIdentifier("draftReviewOverallConfidence")
                    }
                }

                Text("State: \(draft.processingState.rawValue)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .accessibilityIdentifier("draftReviewProcessingState")
                    .accessibilityLabel("State: \(draft.processingState.rawValue)")
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
        BentoCard(tone: .accent, prominence: 24) {
            BentoSectionHeader(
                eyebrow: "Review draft",
                title: displayName(for: draft),
                detail: "Edit identity, preserve source trust cues, and keep merge decisions visible before anything is saved."
            )

            Text(displayName(for: draft))
                .font(.headline)
                .hidden()
                .accessibilityIdentifier("draftReviewResolvedName")

            Text(displayName(for: draft))
                .font(.title2.bold())
                .foregroundStyle(BentoTheme.primaryText)
                .accessibilityIdentifier("draftReviewTitle")

            HStack(spacing: 10) {
                BentoPill(text: "\(draft.captureEntryPoint.rawValue)", tone: .accent)
                Text("State: \(draft.processingState.rawValue)")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("draftReviewProcessingState")
                    .accessibilityLabel("State: \(draft.processingState.rawValue)")
                if let confidence = draft.confidenceScore {
                    Text("Confidence: \(confidence.formatted(.percent.precision(.fractionLength(0))))")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(BentoTheme.secondaryText)
                        .accessibilityIdentifier("draftReviewOverallConfidence")
                }
>>>>>>> gsd/M002/S04
            }
        }
        .accessibilityIdentifier("draftReviewHeroCard")
    }

    private func identitySection(draft: ContactDraft) -> some View {
        BentoSection(title: "Identity", eyebrow: "Person") {
            ConfidenceFieldRow(
                title: "Full name",
                text: $fullName,
                confidence: draft.confidenceScore,
                prompt: "Add full name",
                accessibilityIdentifier: "draftFullNameField"
            )
            .onChange(of: fullName) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Given name",
                text: $givenName,
                confidence: draft.confidenceScore,
                prompt: "Add given name",
                accessibilityIdentifier: "draftGivenNameField"
            )
            .onChange(of: givenName) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Family name",
                text: $familyName,
                confidence: draft.confidenceScore,
                prompt: "Add family name",
                accessibilityIdentifier: "draftFamilyNameField"
            )
            .onChange(of: familyName) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Organization",
                text: $organizationName,
                confidence: draft.confidenceScore,
                prompt: "Company or team",
                accessibilityIdentifier: "draftOrganizationField"
            )
            .onChange(of: organizationName) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Role",
                text: $roleTitle,
                confidence: draft.confidenceScore,
                prompt: "Role or title",
                accessibilityIdentifier: "draftRoleField"
            )
            .onChange(of: roleTitle) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Email",
                text: $emailAddress,
                confidence: draft.confidenceScore,
                prompt: "name@example.com",
                keyboardType: .emailAddress,
                textInputAutocapitalization: .never,
                textContentType: .emailAddress,
                accessibilityIdentifier: "draftEmailField"
            )
            .onChange(of: emailAddress) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Phone",
                text: $phoneNumber,
                confidence: draft.confidenceScore,
                prompt: "Phone number",
                keyboardType: .phonePad,
                textInputAutocapitalization: .never,
                textContentType: .telephoneNumber,
                accessibilityIdentifier: "draftPhoneField"
            )
            .onChange(of: phoneNumber) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "LinkedIn",
                text: $linkedInURL,
                confidence: draft.confidenceScore,
                prompt: "linkedin.com/in/...",
                keyboardType: .URL,
                textInputAutocapitalization: .never,
                textContentType: .URL,
                accessibilityIdentifier: "draftLinkedInField"
            )
            .onChange(of: linkedInURL) { _, _ in saveIdentity() }

            ConfidenceFieldRow(
                title: "Notes",
                text: $personNotes,
                confidence: nil,
                prompt: "Add person notes",
                axis: .vertical,
                accessibilityIdentifier: "draftNotesField"
            )
            .onChange(of: personNotes) { _, _ in saveIdentity() }
        }
    }

    private func encounterSection(draft: ContactDraft) -> some View {
        BentoSection(title: "Encounter context", eyebrow: "Required before save") {
            ConfidenceFieldRow(
                title: "Event",
                text: $eventName,
                confidence: draft.encounterDrafts.first?.confidenceScore,
                prompt: "Where did you meet?",
                accessibilityIdentifier: "draftEventField"
            )
            .onChange(of: eventName) { _, _ in saveEncounter() }

            ConfidenceFieldRow(
                title: "Location",
                text: $locationName,
                confidence: draft.encounterDrafts.first?.confidenceScore,
                prompt: "Venue or city",
                accessibilityIdentifier: "draftLocationField"
            )
            .onChange(of: locationName) { _, _ in saveEncounter() }

            ConfidenceFieldRow(
                title: "Encounter notes",
                text: $encounterNotes,
                confidence: draft.encounterDrafts.first?.confidenceScore,
                prompt: "Why this matters",
                axis: .vertical,
                accessibilityIdentifier: "draftEncounterNotesField"
            )
            .onChange(of: encounterNotes) { _, _ in saveEncounter() }

            BentoFieldSurface {
                VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                    Toggle("Remember when you met", isOn: $usesOccurredAt)
                        .tint(BentoTheme.Palette.evergreen)
                        .accessibilityIdentifier("draftOccurredAtToggle")
                        .onChange(of: usesOccurredAt) { _, enabled in
                            if !enabled { occurredAt = Date() }
                            saveEncounter()
                        }

                    if usesOccurredAt {
                        DatePicker("Met on", selection: $occurredAt, displayedComponents: .date)
                            .accessibilityIdentifier("draftOccurredAtPicker")
                            .onChange(of: occurredAt) { _, _ in saveEncounter() }
                    }
                }
            }
        }
    }

    private func sourceSection(draft: ContactDraft) -> some View {
        BentoSection(title: "Capture source", eyebrow: "Import trust") {
            if let provenance = draft.importProvenance {
                BentoCard(tone: sourceTone(for: draft)) {
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                        Text("Imported from")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                            .accessibilityIdentifier("draftSourceProvenanceTitle")
                        Text(importProvenanceLabel(for: provenance))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                            .accessibilityIdentifier("draftSourceProvenanceValue")

                        if let confidence = draft.importConfidenceScore {
                            Text("Import confidence: \(confidence.formatted(.percent.precision(.fractionLength(0))))")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(importConfidenceColor(confidence))
                                .accessibilityIdentifier("draftSourceConfidenceValue")
                        }

                        Text(importGuidance(for: draft))
                            .font(.footnote)
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                            .accessibilityIdentifier("draftSourceGuidanceText")
                    }
<<<<<<< HEAD
                }
            }

            if !draft.importRawSourceReference.isEmpty {
                BentoFieldSurface {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Source reference")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        Text(draft.importRawSourceReference)
                            .font(.caption.monospaced())
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                            .accessibilityIdentifier("draftSourceReferenceValue")
                    }
=======

                    Text(importGuidance(for: draft))
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.secondaryText)
                        .accessibilityIdentifier("draftSourceGuidanceText")
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BentoTheme.toneStroke(.support), lineWidth: 1)
                )
            }

            if !draft.importRawSourceReference.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Source reference")
                        .font(.subheadline.weight(.semibold))
                    Text(draft.importRawSourceReference)
                        .font(.caption.monospaced())
                        .foregroundStyle(BentoTheme.secondaryText)
                        .accessibilityIdentifier("draftSourceReferenceValue")
>>>>>>> gsd/M002/S04
                }
            }

            if !draft.importDiagnostics.isEmpty {
<<<<<<< HEAD
                BentoCard(tone: .warning) {
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                        Text("Import diagnostics")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        ForEach(draft.importDiagnostics, id: \.rawValue) { diagnostic in
                            Label(importDiagnosticMessage(for: diagnostic), systemImage: "exclamationmark.triangle")
                                .font(.footnote)
                                .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        }
=======
                VStack(alignment: .leading, spacing: 6) {
                    Text("Import diagnostics")
                        .font(.subheadline.weight(.semibold))
                    ForEach(draft.importDiagnostics, id: \.rawValue) { diagnostic in
                        Label(importDiagnosticMessage(for: diagnostic), systemImage: "exclamationmark.triangle")
                            .font(.footnote)
                            .foregroundStyle(BentoTheme.warning)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                    }
                    .accessibilityIdentifier("draftImportDiagnosticsCard")
                }
            }

            if let source = draft.sourceCaptures.first {
<<<<<<< HEAD
                BentoFieldSurface {
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.xSmall) {
                        Text(source.originalFilename.isEmpty ? source.captureKind.rawValue : source.originalFilename)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        if !source.assetReference.isEmpty {
                            Text(source.assetReference)
                                .font(.caption.monospaced())
                                .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        }
                        if !source.extractedText.isEmpty {
                            Text(source.extractedText)
                                .font(.caption)
                                .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                .lineLimit(4)
                        }
=======
                VStack(alignment: .leading, spacing: 6) {
                    Text(source.originalFilename.isEmpty ? source.captureKind.rawValue : source.originalFilename)
                        .font(.subheadline.weight(.medium))
                    if !source.assetReference.isEmpty {
                        Text(source.assetReference)
                            .font(.caption.monospaced())
                            .foregroundStyle(BentoTheme.secondaryText)
                    }
                    if !source.extractedText.isEmpty {
                        Text(source.extractedText)
                            .font(.caption)
                            .foregroundStyle(BentoTheme.secondaryText)
                            .lineLimit(4)
>>>>>>> gsd/M002/S04
                    }
                }
            }
        }
    }

    private func matchSection(draft: ContactDraft) -> some View {
        BentoSection(title: "Possible existing matches", eyebrow: "Match trust") {
            Text("Possible existing matches")
                .font(.headline)
                .foregroundStyle(.clear)
                .frame(height: 0)
                .accessibilityIdentifier("draftMatchSectionTitle")

            matchTrustCard(draft: draft)

            if viewModel.matchCandidates.isEmpty {
                Text("No existing people look close enough to merge automatically.")
                    .font(.footnote)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .accessibilityIdentifier("draftMatchNoCandidatesMessage")
            } else {
                ForEach(Array(viewModel.matchCandidates.enumerated()), id: \.element.contactID) { index, candidate in
                    BentoCard(tone: matchTone(for: candidate)) {
                        VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(candidate.contactFullName)
                                        .font(.headline)
                                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                                    if !candidate.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        Text(candidate.organizationName)
                                            .font(.footnote)
                                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                    }
                                }
                                Spacer()
                                BentoConfidenceBadge(
                                    label: matchConfidenceLabel(candidate.confidenceBand),
                                    confidence: confidenceTone(for: candidate.confidenceBand)
                                )
                            }

                            if !candidate.reasons.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(candidate.reasons, id: \.label) { reason in
                                        Text("• \(reason.label)")
                                            .font(.caption)
                                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                    }
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("draftMatchNoCandidatesMessage")
            } else {
                ForEach(Array(viewModel.matchCandidates.enumerated()), id: \.element.contactID) { index, candidate in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(candidate.contactFullName)
                                    .font(.subheadline.weight(.semibold))
                                if !candidate.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text(candidate.organizationName)
                                        .font(.footnote)
                                        .foregroundStyle(BentoTheme.secondaryText)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                                }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                matchDecisionButton(
                                    title: candidate.autoMergeEligible ? "Merge with this person" : "Choose this merge",
                                    isSelected: isMergeDecisionSelected(candidate.contactID),
                                    identifier: "draftMatchMergeAction_\(index)",
                                    action: { selectMatchDecision(.mergeIntoExisting(contactID: candidate.contactID)) }
                                )

                                if candidate.autoMergeEligible {
                                    Text("High-confidence match. Save will append this encounter to the existing person unless you keep it separate.")
                                        .font(.caption)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                        .accessibilityIdentifier("draftMatchAutoMergeMessage_\(index)")
                                }
                            }
                        }
                    }
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                                        .foregroundStyle(BentoTheme.secondaryText)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            matchDecisionButton(
                                title: candidate.autoMergeEligible ? "Merge with this person" : "Choose this merge",
                                isSelected: isMergeDecisionSelected(candidate.contactID),
                                identifier: "draftMatchMergeAction_\(index)",
                                action: { selectMatchDecision(.mergeIntoExisting(contactID: candidate.contactID)) }
                            )

                            if candidate.autoMergeEligible {
                                Text("High-confidence match. Save will append this encounter to the existing person unless you keep it separate.")
                                    .font(.caption)
                                    .foregroundStyle(BentoTheme.secondaryText)
                                    .accessibilityIdentifier("draftMatchAutoMergeMessage_\(index)")
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(BentoTheme.toneStroke(candidate.autoMergeEligible ? .accent : .support), lineWidth: 1)
                    )
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                    .accessibilityIdentifier("draftMatchCandidateCard_\(index)")
                }
            }

            matchDecisionButton(
                title: "Keep as new person",
                isSelected: viewModel.selectedMatchDecision == .keepSeparate,
                identifier: "draftMatchKeepSeparateAction",
                action: { selectMatchDecision(.keepSeparate) }
            )

            if draft.matchReviewState == .needsDecision && viewModel.selectedMatchDecision == .undecided {
                Text(DraftValidationFailure.ambiguousMatchDecisionRequired.description)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.Palette.warning)
                    .accessibilityIdentifier("draftMatchAmbiguousMessage")
            }
        }
    }

    private func matchTrustCard(draft: ContactDraft) -> some View {
<<<<<<< HEAD
        BentoCard(tone: matchAttentionTone(draft.matchAttentionState)) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                Text("Matching confidence")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier("draftMatchTrustTitle")
                Text(matchGuidance(for: draft))
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .accessibilityIdentifier("draftMatchGuidanceText")
                Text("Review state: \(draft.matchReviewState.rawValue)")
                    .font(.caption.monospaced())
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .accessibilityIdentifier("draftMatchReviewStateValue")
            }
        }
=======
        VStack(alignment: .leading, spacing: 6) {
            Text("Matching confidence")
                .font(.subheadline.weight(.semibold))
                .accessibilityIdentifier("draftMatchTrustTitle")
            Text(matchGuidance(for: draft))
                .font(.footnote)
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("draftMatchGuidanceText")
            Text("Review state: \(draft.matchReviewState.rawValue)")
                .font(.caption.monospaced())
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("draftMatchReviewStateValue")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(matchAttentionColor(draft.matchAttentionState).opacity(0.28), lineWidth: 1)
        )
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
    }

    private var diagnosticsSection: some View {
        BentoSection(title: "Diagnostics", eyebrow: "Workflow trace") {
            Text(viewModel.diagnostics.phases.joined(separator: " → "))
                .font(.caption.monospaced())
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
                .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
                .accessibilityIdentifier("draftReviewDiagnosticsPhases")
        }
    }

    private func finalizeSection(draft: ContactDraft) -> some View {
<<<<<<< HEAD
        BentoCard(tone: finalizeTone(for: draft), emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text("Finalize")
                    .font(.headline)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
=======
        VStack(alignment: .leading, spacing: 12) {
            if draft.matchReviewState == .autoMergeEligible,
               case .mergeIntoExisting = viewModel.selectedMatchDecision {
                Text("This will merge into an existing person and preserve their history while appending this encounter.")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("draftFinalizeAutoMergeNotice")
            }
>>>>>>> gsd/M002/S04

                if draft.matchReviewState == .autoMergeEligible,
                   case .mergeIntoExisting = viewModel.selectedMatchDecision {
                    Text("This will merge into an existing person and preserve their history while appending this encounter.")
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        .accessibilityIdentifier("draftFinalizeAutoMergeNotice")
                }
<<<<<<< HEAD
=======
            } label: {
                Text(finalizeButtonTitle(for: draft))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(BentoPrimaryButtonStyle())
            .disabled(viewModel.draftValidationResult?.isValid != true)
            .accessibilityIdentifier("draftFinalizeButton")
>>>>>>> gsd/M002/S04

                Button {
                    do {
                        try viewModel.finalizeCurrentDraft()
                        inlineError = nil
                    } catch {
                        inlineError = String(describing: error)
                    }
                } label: {
                    Text(finalizeButtonTitle(for: draft))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(finalizeTone(for: draft).tint)
                .disabled(viewModel.draftValidationResult?.isValid != true)
                .accessibilityIdentifier("draftFinalizeButton")

<<<<<<< HEAD
                if let inlineError {
                    Text(inlineError)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.danger)
                }

                if draft.processingState == .blocked {
                    Text("This draft stays local until the missing requirements are filled in.")
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                }
=======
            if draft.processingState == .blocked {
                Text("This draft stays local until the missing requirements are filled in.")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
            }
        }
    }

    private func loadForm(from draft: ContactDraft) {
        guard fullName != draft.fullName || givenName != draft.givenName || familyName != draft.familyName || organizationName != draft.organizationName || roleTitle != draft.roleTitle || emailAddress != draft.emailAddress || phoneNumber != draft.phoneNumber || linkedInURL != draft.linkedInURL || personNotes != draft.notes || eventName != draft.encounterDrafts.first?.eventName ?? "" || locationName != draft.encounterDrafts.first?.locationName ?? "" || encounterNotes != draft.encounterDrafts.first?.notes ?? "" || usesOccurredAt != (draft.encounterDrafts.first?.occurredAt != nil) else {
            return
        }

        fullName = draft.fullName
        givenName = draft.givenName
        familyName = draft.familyName
        organizationName = draft.organizationName
        roleTitle = draft.roleTitle
        emailAddress = draft.emailAddress
        phoneNumber = draft.phoneNumber
        linkedInURL = draft.linkedInURL
        personNotes = draft.notes
        let encounter = draft.encounterDrafts.first
        eventName = encounter?.eventName ?? ""
        locationName = encounter?.locationName ?? ""
        encounterNotes = encounter?.notes ?? ""
        usesOccurredAt = encounter?.occurredAt != nil
        occurredAt = encounter?.occurredAt ?? Date()
    }

    private func saveIdentity() {
        do {
            try viewModel.updateDraftIdentity(
                fullName: fullName,
                givenName: givenName,
                familyName: familyName,
                organizationName: organizationName,
                roleTitle: roleTitle,
                emailAddress: emailAddress,
                phoneNumber: phoneNumber,
                linkedInURL: linkedInURL,
                notes: personNotes
            )
            inlineError = nil
        } catch {
            inlineError = String(describing: error)
        }
    }

    private func saveEncounter() {
        do {
            try viewModel.updateEncounter(
                occurredAt: usesOccurredAt ? occurredAt : nil,
                eventName: eventName,
                locationName: locationName,
                notes: encounterNotes
            )
            inlineError = nil
        } catch {
            inlineError = String(describing: error)
        }
    }

    private func selectMatchDecision(_ decision: DraftMatchDecision) {
        do {
            try viewModel.selectMatchDecision(decision)
            inlineError = nil
        } catch {
            inlineError = String(describing: error)
        }
    }

    private func matchDecisionButton(title: String, isSelected: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                Text(title)
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        .buttonStyle(.bordered)
        .tint(isSelected ? BentoTheme.Palette.evergreen : BentoTheme.Palette.inkSecondary)
=======
        .buttonStyle(BentoSecondaryButtonStyle(tone: isSelected ? .accent : .support))
>>>>>>> gsd/M002/S04
=======
        .buttonStyle(BentoSecondaryButtonStyle(tone: isSelected ? .accent : .support))
>>>>>>> gsd/M002/S04
=======
        .buttonStyle(BentoSecondaryButtonStyle(tone: isSelected ? .accent : .support))
>>>>>>> gsd/M002/S04
=======
        .buttonStyle(BentoSecondaryButtonStyle(tone: isSelected ? .accent : .support))
>>>>>>> gsd/M002/S04
        .accessibilityIdentifier(identifier)
    }

    private func isMergeDecisionSelected(_ contactID: UUID) -> Bool {
        if case .mergeIntoExisting(let selectedID) = viewModel.selectedMatchDecision {
            return selectedID == contactID
        }
        return false
    }

    private func finalizeButtonTitle(for draft: ContactDraft) -> String {
        if draft.matchReviewState == .autoMergeEligible,
           case .mergeIntoExisting = viewModel.selectedMatchDecision,
           viewModel.draftValidationResult?.isValid == true {
            return "Merge and Save Person"
        }

        if viewModel.selectedMatchDecision == .keepSeparate,
           viewModel.draftValidationResult?.isValid == true {
            return "Save as New Person"
        }

        return viewModel.draftValidationResult?.isValid == true ? "Save Person" : "Complete required fields to save"
    }

    private func matchGuidance(for draft: ContactDraft) -> String {
        switch draft.matchReviewState {
        case .noCandidates:
            return "Match review is separate from import confidence. No existing contact is strong enough to suggest a merge."
        case .autoMergeEligible:
            return "A single high-confidence match was found. Review the candidate before saving, or keep this as a new person."
        case .needsDecision:
            return "Several plausible matches were found. Review match cues separately from import trust and choose merge or keep separate before saving."
        }
    }

    private func matchConfidenceLabel(_ band: DraftMatchConfidenceBand) -> String {
        switch band {
        case .none: return "No match"
        case .low: return "Low match"
        case .medium: return "Medium match"
        case .high: return "High match"
        }
    }

    private func confidenceTone(for band: DraftMatchConfidenceBand) -> BentoTheme.FieldConfidence {
        switch band {
        case .high: return .strong
        case .medium: return .medium
        case .low, .none: return .manual
        }
    }

    private func matchAttentionTone(_ attention: DraftMatchAttentionState) -> BentoTheme.StatusTone {
        switch attention {
        case .none: return .neutral
        case .autoMergeReady: return .success
        case .ambiguousCandidates: return .warning
        }
    }

    private func matchTone(for candidate: ContactMatchCandidateSummary) -> BentoTheme.StatusTone {
        candidate.autoMergeEligible ? .success : .warning
    }

    private func displayName(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedGivenName.isEmpty || !draft.trimmedFamilyName.isEmpty {
            return [draft.trimmedGivenName, draft.trimmedFamilyName].filter { !$0.isEmpty }.joined(separator: " ")
        }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Draft Review"
    }

    private func importProvenanceLabel(for provenance: ImportedSourceProvenanceKind) -> String {
        switch provenance {
        case .emailSignature:
            return "Email Signature"
        case .linkedInURL:
            return "LinkedIn URL"
        case .phoneContact:
            return "Phone Contact"
        }
    }

    private func importGuidance(for draft: ContactDraft) -> String {
        if let errorCode = draft.importErrorCode, errorCode == "unsupported_linkedin_url" {
            return "Only LinkedIn profile URLs under /in/ can auto-fill a draft. You can still correct the URL or complete details manually before saving."
        }
        if draft.importDiagnostics.isEmpty {
            return "Imported fields stay editable here, but encounter context is still required before save."
        }
        return "This import was kept conservative. Review the flagged gaps below, then add encounter context before saving."
    }

    private func importDiagnosticMessage(for diagnostic: ImportDiagnostic) -> String {
        switch diagnostic {
        case .missingFullName:
            return "The import could not confirm a full name."
        case .missingCompanyOrRole:
            return "The import could not confirm a company or role."
        case .missingDirectContactMethod:
            return "The import did not include a direct contact method."
        case .unsupportedLinkedInPath:
            return "Use a LinkedIn profile URL under /in/."
        }
    }

    private func importConfidenceColor(_ confidence: Double) -> Color {
        switch confidence {
        case 0.85...:
            return BentoTheme.Palette.success
        case 0.6..<0.85:
            return BentoTheme.Palette.warning
        default:
            return BentoTheme.Palette.danger
        }
    }

    private func headerTone(for draft: ContactDraft) -> BentoTheme.StatusTone {
        switch draft.processingState {
        case .readyForReview:
            return viewModel.draftValidationResult?.isValid == true ? .success : .warning
        case .blocked, .failed:
            return .danger
        case .processing:
            return .active
        case .finalized:
            return .success
        case .idle:
            return .neutral
        }
    }

    private func sourceTone(for draft: ContactDraft) -> BentoTheme.StatusTone {
        draft.importDiagnostics.isEmpty ? .active : .warning
    }

    private func finalizeTone(for draft: ContactDraft) -> BentoTheme.StatusTone {
        if draft.processingState == .blocked { return .danger }
        return viewModel.draftValidationResult?.isValid == true ? .success : .warning
    }

    private func capsuleLabel(title: String, tone: BentoTheme.StatusTone) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tone.fill, in: Capsule())
    }
}
