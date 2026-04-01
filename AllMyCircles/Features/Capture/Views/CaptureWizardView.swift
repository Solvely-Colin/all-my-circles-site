import SwiftUI
import UIKit

// MARK: - CaptureWizardView

/// The 3-step capture wizard presented as a bottom sheet.
///
/// Flow:
///   Step 0 — source picker (Scan Card / Scan Badge / Quick Add)
///   Step 1 — inline-edit extracted/entered fields
///   Step 2 — encounter context (where, when, notes)
///   Save   — haptic confirmation + dismiss
struct CaptureWizardView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    let launchConfiguration: AppLaunchConfiguration
    @Binding var isPresented: Bool

    @State private var step: WizardStep = .sourcePicker
    @State private var showCamera = false
    @State private var cameraEntryPoint: CaptureEntryPoint = .businessCard
    @State private var isProcessing = false
    @State private var processingError: String?

    // Quick-add / field-edit local state
    @State private var fullName = ""
    @State private var organizationName = ""
    @State private var roleTitle = ""
    @State private var emailAddress = ""
    @State private var phoneNumber = ""

    // Encounter step state
    @State private var eventName = ""
    @State private var locationName = ""
    @State private var encounterNotes = ""
    @State private var occurredAt = Date()
    @State private var usesDate = false

    enum WizardStep {
        case sourcePicker
        case fields
        case encounter
    }

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .sourcePicker:
                    sourcePickerStep
                case .fields:
                    fieldsStep
                case .encounter:
                    encounterStep
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(BentoTheme.secondaryText)
                }
                if step != .sourcePicker {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: goBack) {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(BentoTheme.accent)
                        }
                    }
                }
            }
        }
        .presentationDetents(step == .sourcePicker ? [.medium] : [.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(BentoTheme.canvas)
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCameraView(
                onScan: { images in
                    showCamera = false
                    handleScannedImages(images, entryPoint: cameraEntryPoint)
                },
                onCancel: { showCamera = false }
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Step 0: Source Picker

    private var sourcePickerStep: some View {
        VStack(spacing: 0) {
            Text("Add Contact")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
                .padding(.bottom, 20)

            VStack(spacing: 12) {
                sourceButton(
                    title: "Scan Card",
                    subtitle: "Business card → extracted draft",
                    icon: "camera.viewfinder",
                    tone: .accent
                ) {
                    cameraEntryPoint = .businessCard
                    if launchConfiguration.useFixtureCaptureData {
                        startFixtureScan(entryPoint: .businessCard)
                    } else {
                        showCamera = true
                    }
                }
                .accessibilityIdentifier("wizardScanCardButton")

                sourceButton(
                    title: "Scan Badge",
                    subtitle: "Event badge → keep event context",
                    icon: "person.text.rectangle",
                    tone: .support
                ) {
                    cameraEntryPoint = .eventBadge
                    if launchConfiguration.useFixtureCaptureData {
                        startFixtureScan(entryPoint: .eventBadge)
                    } else {
                        showCamera = true
                    }
                }
                .accessibilityIdentifier("wizardScanBadgeButton")

                sourceButton(
                    title: "Quick Add",
                    subtitle: "Manual entry — fast, no scan needed",
                    icon: "square.and.pencil",
                    tone: .neutral
                ) {
                    step = .fields
                }
                .accessibilityIdentifier("wizardQuickAddButton")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .bentoScreenBackground()
    }

    private func sourceButton(
        title: String,
        subtitle: String,
        icon: String,
        tone: BentoTone,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(BentoTheme.toneColor(tone))
                    .frame(width: 36, height: 36)
                    .background(BentoTheme.toneFill(tone), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.tertiaryText)
            }
            .padding(16)
            .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Step 1: Fields (inline edit)

    private var fieldsStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isProcessing {
                    processingIndicator
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                } else {
                    if let error = processingError {
                        errorBanner(error)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        inlineField("Name", placeholder: "Full name", text: $fullName, contentType: .name)
                            .accessibilityIdentifier("wizardFullNameField")
                        fieldDivider
                        inlineField("Company", placeholder: "Organization", text: $organizationName, contentType: .organizationName)
                            .accessibilityIdentifier("wizardOrganizationField")
                        fieldDivider
                        inlineField("Role", placeholder: "Title", text: $roleTitle)
                            .accessibilityIdentifier("wizardRoleField")
                        fieldDivider
                        inlineField("Email", placeholder: "name@example.com", text: $emailAddress, contentType: .emailAddress, keyboardType: .emailAddress)
                            .accessibilityIdentifier("wizardEmailField")
                        fieldDivider
                        inlineField("Phone", placeholder: "Phone number", text: $phoneNumber, contentType: .telephoneNumber, keyboardType: .phonePad)
                            .accessibilityIdentifier("wizardPhoneField")
                    }
                    .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(BentoTheme.border, lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }

                Spacer(minLength: 20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            nextButton(title: "Next: Context →") {
                step = .encounter
            }
            .disabled(isProcessing || fullName.trimmingCharacters(in: .whitespaces).isEmpty)
            .padding(20)
        }
        .navigationTitle("Who did you meet?")
        .bentoScreenBackground()
    }

    private var processingIndicator: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(BentoTheme.accent)
            Text("Extracting fields…")
                .font(.subheadline)
                .foregroundStyle(BentoTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(BentoTheme.warning)
            Text(message)
                .font(.footnote)
                .foregroundStyle(BentoTheme.primaryText)
        }
        .padding(14)
        .background(BentoTheme.toneFill(.warning), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(BentoTheme.toneStroke(.warning), lineWidth: 1)
        )
    }

    // MARK: - Step 2: Encounter context

    private var encounterStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 1) {
                    inlineField("Event", placeholder: "Conference, meetup…", text: $eventName)
                        .accessibilityIdentifier("wizardEventField")
                    fieldDivider
                    inlineField("Location", placeholder: "City or venue", text: $locationName)
                        .accessibilityIdentifier("wizardLocationField")
                    fieldDivider
                    inlineMultilineField("Notes", placeholder: "Why this person matters", text: $encounterNotes)
                        .accessibilityIdentifier("wizardEncounterNotesField")
                    fieldDivider
                    Toggle(isOn: $usesDate) {
                        Text("When")
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
                            .frame(width: 72, alignment: .leading)
                    }
                    .tint(BentoTheme.accent)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .accessibilityIdentifier("wizardDateToggle")

                    if usesDate {
                        fieldDivider
                        DatePicker(
                            "Date",
                            selection: $occurredAt,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .tint(BentoTheme.accent)
                        .accessibilityIdentifier("wizardDatePicker")
                    }
                }
                .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(BentoTheme.border, lineWidth: 1)
                )
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
        }
        .safeAreaInset(edge: .bottom) {
            saveButton
                .padding(20)
        }
        .navigationTitle("When & where?")
        .bentoScreenBackground()
    }

    private var saveButton: some View {
        Button {
            saveAndDismiss()
        } label: {
            Text("Save Contact")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(BentoPrimaryButtonStyle())
        .accessibilityIdentifier("wizardSaveButton")
    }

    // MARK: - Shared components

    private var fieldDivider: some View {
        Divider()
            .padding(.leading, 16)
    }

    private func inlineField(
        _ label: String,
        placeholder: String,
        text: Binding<String>,
        contentType: UITextContentType? = nil,
        keyboardType: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(BentoTheme.secondaryText)
                .frame(width: 72, alignment: .leading)

            TextField(placeholder, text: text)
                .font(.subheadline)
                .textContentType(contentType)
                .keyboardType(keyboardType)
                .autocorrectionDisabled(contentType == .emailAddress || contentType == .telephoneNumber)
                .textInputAutocapitalization(contentType == .emailAddress ? .never : .words)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func inlineMultilineField(
        _ label: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(BentoTheme.secondaryText)
                .frame(width: 72, alignment: .leading)
                .padding(.top, 2)

            TextField(placeholder, text: text, axis: .vertical)
                .font(.subheadline)
                .lineLimit(3...6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func nextButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(BentoPrimaryButtonStyle())
    }

    // MARK: - Actions

    private func goBack() {
        switch step {
        case .sourcePicker: break
        case .fields: step = .sourcePicker
        case .encounter: step = .fields
        }
    }

    private func dismiss() {
        isPresented = false
    }

    private func startFixtureScan(entryPoint: CaptureEntryPoint) {
        isProcessing = true
        processingError = nil
        step = .fields

        Task {
            do {
                try await viewModel.startScanImport(entryPoint: entryPoint)
                if let draft = viewModel.currentDraft {
                    fullName = draft.fullName
                    organizationName = draft.organizationName
                    roleTitle = draft.roleTitle
                    emailAddress = draft.emailAddress
                    phoneNumber = draft.phoneNumber
                }
            } catch {
                processingError = "Extraction failed — fill in manually."
            }
            isProcessing = false
        }
    }

    private func handleScannedImages(_ images: [UIImage], entryPoint: CaptureEntryPoint) {
        guard let image = images.first else {
            step = .fields
            return
        }

        isProcessing = true
        processingError = nil
        step = .fields

        Task {
            do {
                guard let data = image.jpegData(compressionQuality: 0.85) else {
                    throw CaptureWizardError.imageConversionFailed
                }
                let filename = "\(entryPoint.rawValue)-\(UUID().uuidString).jpg"
                let assetURL = try persistImageData(data, filename: filename)
                try await viewModel.startScanImport(entryPoint: entryPoint, suggestedFilename: assetURL.lastPathComponent)
                if let draft = viewModel.currentDraft {
                    fullName = draft.fullName
                    organizationName = draft.organizationName
                    roleTitle = draft.roleTitle
                    emailAddress = draft.emailAddress
                    phoneNumber = draft.phoneNumber
                }
            } catch {
                processingError = "Extraction failed — fill in manually."
            }
            isProcessing = false
        }
    }

    private func persistImageData(_ data: Data, filename: String) throws -> URL {
        let dir = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AllMyCircles/CaptureAssets", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent(filename)
        try data.write(to: url)
        return url
    }

    private func saveAndDismiss() {
        do {
            // Update identity from wizard fields
            try viewModel.updateDraftIdentity(
                fullName: fullName,
                givenName: "",
                familyName: "",
                organizationName: organizationName,
                roleTitle: roleTitle,
                emailAddress: emailAddress,
                phoneNumber: phoneNumber,
                linkedInURL: "",
                notes: ""
            )

            // Update encounter
            try viewModel.updateEncounter(
                occurredAt: usesDate ? occurredAt : nil,
                eventName: eventName,
                locationName: locationName,
                notes: encounterNotes
            )

            // Finalize if valid, otherwise leave as draft
            if viewModel.draftValidationResult?.isValid == true {
                try viewModel.finalizeCurrentDraft()
            }

            // Haptic confirmation
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            isPresented = false
        } catch {
            processingError = String(describing: error)
        }
    }
}

// MARK: - Errors

private enum CaptureWizardError: Error {
    case imageConversionFailed
}
