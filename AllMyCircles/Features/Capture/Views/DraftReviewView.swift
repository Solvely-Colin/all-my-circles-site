import SwiftUI

struct DraftReviewView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    @State private var currentStep = 0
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

    private let stepTitles = ["Who is this?", "When & where?", "Ready to save?"]

    var body: some View {
        Group {
            if let draft = viewModel.currentDraft {
                VStack(spacing: 0) {
                    stepIndicator
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 8)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            personHeader(for: draft)

                            switch currentStep {
                            case 0:
                                identityStep(draft: draft)
                            case 1:
                                encounterStep(draft: draft)
                            default:
                                saveStep(draft: draft)
                            }

                            stepNavigation(draft: draft)
                        }
                        .padding(20)
                    }
                }
                .background(BentoTheme.canvas)
                .bentoScreenBackground()
                .tint(BentoTheme.accent)
                .navigationTitle(stepTitles[currentStep])
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { loadForm(from: draft) }
                .onChange(of: draft.updatedAt) { _, _ in loadForm(from: draft) }
            } else {
                ContentUnavailableView(
                    "No draft to review",
                    systemImage: "square.and.pencil",
                    description: Text("Start a capture or recover an unfinished draft.")
                )
                .navigationTitle("Review Draft")
            }
        }
    }

    // MARK: - Step indicator

    private var stepIndicator: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { index in
                Capsule()
                    .fill(index == currentStep ? BentoTheme.accent : BentoTheme.border)
                    .frame(height: 4)
                    .frame(maxWidth: index == currentStep ? .infinity : 28)
                    .animation(.easeInOut(duration: 0.25), value: currentStep)
            }
        }
    }

    // MARK: - Person header (shared across steps)

    private func personHeader(for draft: ContactDraft) -> some View {
        BentoCard(tone: .accent, prominence: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(displayName(for: draft))
                        .font(.title3.bold())
                        .foregroundStyle(BentoTheme.primaryText)
                        .accessibilityIdentifier("draftReviewTitle")

                    HStack(spacing: 8) {
                        BentoPill(text: entryPointLabel(for: draft), tone: .accent)
                        if let confidence = draft.confidenceScore, confidence > 0 {
                            BentoPill(
                                text: "\(confidence.formatted(.percent.precision(.fractionLength(0)))) confidence",
                                tone: confidence >= 0.75 ? .success : .warm
                            )
                        }
                    }
                }
                Spacer()
            }
        }
        .accessibilityIdentifier("draftReviewHeroCard")
    }

    // MARK: - Step 0: Identity

    private func identityStep(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if draft.processingState == .processing || draft.processingState == .blocked || draft.processingState == .failed {
                ValidationStatusCard(
                    processingState: draft.processingState,
                    validationResult: viewModel.draftValidationResult ?? DraftValidationResult(failures: []),
                    lastProcessingErrorCode: draft.lastProcessingErrorCode,
                    lastProcessingErrorMessage: draft.lastProcessingErrorMessage,
                    lastProcessingErrorAt: draft.lastProcessingErrorAt
                )
            }

            if draft.importProvenance != nil || !draft.importRawSourceReference.isEmpty || !draft.importDiagnostics.isEmpty || draft.sourceCaptures.first != nil {
                BentoCard(tone: .support) {
                    sourceSection(draft: draft)
                }
            }

            BentoCard(tone: .neutral) {
                identitySection(draft: draft)
            }
        }
    }

    // MARK: - Step 1: Encounter context

    private func encounterStep(draft: ContactDraft) -> some View {
        BentoCard(tone: .support) {
            encounterSection(draft: draft)
        }
    }

    // MARK: - Step 2: Save

    private func saveStep(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if !viewModel.matchCandidates.isEmpty || draft.matchReviewState == .needsDecision {
                BentoCard(tone: draft.matchReviewState == .needsDecision ? .warning : .accent) {
                    matchSection(draft: draft)
                }
            }

            BentoCard(tone: draft.matchReviewState == .needsDecision ? .warning : .accent) {
                finalizeSection(draft: draft)
            }
            .accessibilityIdentifier("draftFinalizeCard")
        }
    }

    // MARK: - Step navigation buttons

    private func stepNavigation(draft: ContactDraft) -> some View {
        HStack(spacing: 12) {
            if currentStep > 0 {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        currentStep -= 1
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left")
                            .font(.subheadline.weight(.semibold))
                        Text("Back")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BentoSecondaryButtonStyle(tone: .support))
            }

            if currentStep < 2 {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        currentStep += 1
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(currentStep == 1 ? "Review & Save" : "Next")
                        Image(systemName: "chevron.right")
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BentoPrimaryButtonStyle())
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Identity section content

    private func identitySection(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Identity")
                .font(.headline)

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

    // MARK: - Encounter section content

    private func encounterSection(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Encounter context")
                .font(.headline)

            Text("Every save requires at least one context detail — where, when, what event, or a note.")
                .font(.footnote)
                .foregroundStyle(BentoTheme.secondaryText)

            ConfidenceFieldRow(
                title: "Event",
                text: $eventName,
                confidence: draft.encounterDrafts.first?.confidenceScore,
                prompt: "Conference, meetup, or occasion",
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
                title: "Notes",
                text: $encounterNotes,
                confidence: draft.encounterDrafts.first?.confidenceScore,
                prompt: "Why this person matters",
                axis: .vertical,
                accessibilityIdentifier: "draftEncounterNotesField"
            )
            .onChange(of: encounterNotes) { _, _ in saveEncounter() }

            Toggle("Remember when you met", isOn: $usesOccurredAt)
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

    // MARK: - Source section content

    private func sourceSection(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Capture source")
                .font(.headline)

            if let provenance = draft.importProvenance {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Imported from")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityIdentifier("draftSourceProvenanceTitle")
                    Text(importProvenanceLabel(for: provenance))
                        .accessibilityIdentifier("draftSourceProvenanceValue")

                    if let confidence = draft.importConfidenceScore {
                        Text("Import confidence: \(confidence.formatted(.percent.precision(.fractionLength(0))))")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(importConfidenceColor(confidence))
                            .accessibilityIdentifier("draftSourceConfidenceValue")
                    }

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

            if !draft.importDiagnostics.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Flagged gaps")
                        .font(.subheadline.weight(.semibold))
                    ForEach(draft.importDiagnostics, id: \.rawValue) { diagnostic in
                        Label(importDiagnosticMessage(for: diagnostic), systemImage: "exclamationmark.triangle")
                            .font(.footnote)
                            .foregroundStyle(BentoTheme.warning)
                    }
                }
                .accessibilityIdentifier("draftImportDiagnosticsCard")
            }

            if let source = draft.sourceCaptures.first, !source.extractedText.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text(source.originalFilename.isEmpty ? "Scanned text" : source.originalFilename)
                        .font(.subheadline.weight(.medium))
                    Text(source.extractedText)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                        .lineLimit(4)
                }
            }
        }
    }

    // MARK: - Match section content

    private func matchSection(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Possible existing matches")
                .font(.headline)
                .accessibilityIdentifier("draftMatchSectionTitle")

            Text(matchGuidance(for: draft))
                .font(.footnote)
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("draftMatchGuidanceText")

            if viewModel.matchCandidates.isEmpty {
                Text("No existing people look close enough to merge automatically.")
                    .font(.footnote)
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
                                }
                            }
                            Spacer()
                            Text(matchConfidenceLabel(candidate.confidenceBand))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(matchConfidenceColor(candidate.confidenceBand))
                        }

                        if !candidate.reasons.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(candidate.reasons, id: \.label) { reason in
                                    Text("• \(reason.label)")
                                        .font(.caption)
                                        .foregroundStyle(BentoTheme.secondaryText)
                                }
                            }
                        }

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
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(BentoTheme.toneStroke(candidate.autoMergeEligible ? .accent : .support), lineWidth: 1)
                    )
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
                    .foregroundStyle(.orange)
                    .accessibilityIdentifier("draftMatchAmbiguousMessage")
            }
        }
    }

    // MARK: - Finalize section content

    private func finalizeSection(draft: ContactDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if draft.matchReviewState == .autoMergeEligible,
               case .mergeIntoExisting = viewModel.selectedMatchDecision {
                Text("This will merge into an existing person and preserve their history while appending this encounter.")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("draftFinalizeAutoMergeNotice")
            }

            if let failures = viewModel.draftValidationResult?.failures, !failures.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(failures, id: \.rawValue) { failure in
                        Label(failure.description, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }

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
            .buttonStyle(BentoPrimaryButtonStyle())
            .disabled(viewModel.draftValidationResult?.isValid != true)
            .accessibilityIdentifier("draftFinalizeButton")

            if let inlineError {
                Text(inlineError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    // MARK: - Form state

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

    // MARK: - Button helpers

    private func matchDecisionButton(title: String, isSelected: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                Text(title)
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(BentoSecondaryButtonStyle(tone: isSelected ? .accent : .support))
        .accessibilityIdentifier(identifier)
    }

    private func isMergeDecisionSelected(_ contactID: UUID) -> Bool {
        if case .mergeIntoExisting(let selectedID) = viewModel.selectedMatchDecision {
            return selectedID == contactID
        }
        return false
    }

    // MARK: - Display helpers

    private func finalizeButtonTitle(for draft: ContactDraft) -> String {
        if draft.matchReviewState == .autoMergeEligible,
           case .mergeIntoExisting = viewModel.selectedMatchDecision,
           viewModel.draftValidationResult?.isValid == true {
            return "Merge and Save"
        }
        if viewModel.selectedMatchDecision == .keepSeparate,
           viewModel.draftValidationResult?.isValid == true {
            return "Save as New Person"
        }
        return viewModel.draftValidationResult?.isValid == true ? "Save Person" : "Fill in required fields above"
    }

    private func displayName(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedGivenName.isEmpty || !draft.trimmedFamilyName.isEmpty {
            return [draft.trimmedGivenName, draft.trimmedFamilyName].filter { !$0.isEmpty }.joined(separator: " ")
        }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "New Contact"
    }

    private func entryPointLabel(for draft: ContactDraft) -> String {
        switch draft.captureEntryPoint {
        case .businessCard: return "Business Card"
        case .eventBadge: return "Event Badge"
        case .quickAdd: return "Quick Add"
        case .emailSignature: return "Email Signature"
        case .linkedInURL: return "LinkedIn"
        case .phoneContact: return "Phone Contact"
        }
    }

    private func matchGuidance(for draft: ContactDraft) -> String {
        switch draft.matchReviewState {
        case .noCandidates:
            return "No existing contact is close enough to suggest a merge."
        case .autoMergeEligible:
            return "A high-confidence match was found. Review before saving, or keep as new."
        case .needsDecision:
            return "Multiple matches found — choose to merge or keep separate before saving."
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

    private func matchConfidenceColor(_ band: DraftMatchConfidenceBand) -> Color {
        switch band {
        case .high: return .green
        case .medium: return .orange
        case .low, .none: return .secondary
        }
    }

    private func importProvenanceLabel(for provenance: ImportedSourceProvenanceKind) -> String {
        switch provenance {
        case .emailSignature: return "Email Signature"
        case .linkedInURL: return "LinkedIn URL"
        case .phoneContact: return "Phone Contact"
        }
    }

    private func importGuidance(for draft: ContactDraft) -> String {
        if let errorCode = draft.importErrorCode, errorCode == "unsupported_linkedin_url" {
            return "Only LinkedIn profile URLs under /in/ can auto-fill a draft. You can correct the URL or complete details manually."
        }
        if draft.importDiagnostics.isEmpty {
            return "Imported fields stay editable. Encounter context is required before save."
        }
        return "This import was conservative. Review the flagged gaps, then add encounter context before saving."
    }

    private func importDiagnosticMessage(for diagnostic: ImportDiagnostic) -> String {
        switch diagnostic {
        case .missingFullName: return "Could not confirm a full name."
        case .missingCompanyOrRole: return "Could not confirm a company or role."
        case .missingDirectContactMethod: return "No direct contact method included."
        case .unsupportedLinkedInPath: return "Use a LinkedIn profile URL under /in/."
        }
    }

    private func importConfidenceColor(_ confidence: Double) -> Color {
        switch confidence {
        case 0.85...: return .green
        case 0.6..<0.85: return .orange
        default: return .red
        }
    }
}
