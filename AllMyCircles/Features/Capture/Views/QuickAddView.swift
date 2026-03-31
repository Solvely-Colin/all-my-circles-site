import SwiftUI

struct QuickAddView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @State private var input = QuickAddDraftInput()
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BentoCard(tone: .accent, prominence: 24) {
                    BentoSectionHeader(
                        eyebrow: "Quick Add",
                        title: "Capture a new contact",
                        detail: "Fill in what you know now. The review step keeps everything editable and surfaces encounter context before anything is saved."
                    )
                    HStack(spacing: 10) {
                        BentoPill(text: "Manual entry", tone: .accent)
                        BentoPill(text: "Offline first", tone: .support)
                    }
                }

                BentoCard(tone: .neutral) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Person")
                            .font(.headline)
                            .foregroundStyle(BentoTheme.primaryText)

                        quickAddField("Full name", text: $input.fullName, prompt: "e.g. Alex Kim", identifier: "quickAddFullNameField")
                        quickAddField("Organization", text: $input.organizationName, prompt: "Company or team", identifier: "quickAddOrganizationField")
                        quickAddField("Role", text: $input.roleTitle, prompt: "Title or role", identifier: "quickAddRoleField")
                        quickAddField("Email", text: $input.emailAddress, prompt: "name@example.com",
                                      keyboard: .emailAddress, autocap: .never, identifier: "quickAddEmailField")
                        quickAddField("Phone", text: $input.phoneNumber, prompt: "Phone number",
                                      keyboard: .phonePad, autocap: .never, identifier: "quickAddPhoneField")
                        quickAddField("LinkedIn", text: $input.linkedInURL, prompt: "linkedin.com/in/...",
                                      keyboard: .URL, autocap: .never, identifier: "quickAddLinkedInField")
                    }
                }

                BentoCard(tone: .support) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Encounter context")
                            .font(.headline)
                            .foregroundStyle(BentoTheme.primaryText)

                        Text("Where and why matters — this is the context that makes the contact worth keeping.")
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)

                        quickAddField("Event", text: $input.eventName, prompt: "Where did you meet?", identifier: "quickAddEventField")
                        quickAddField("Location", text: $input.locationName, prompt: "Venue or city", identifier: "quickAddLocationField")
                        quickAddField("Notes", text: $input.encounterNotes, prompt: "Why this person matters",
                                      axis: .vertical, identifier: "quickAddEncounterNotesField")
                    }
                }

                if let errorMessage {
                    BentoCard(tone: .warning) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundStyle(BentoTheme.warning)
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundStyle(BentoTheme.primaryText)
                        }
                    }
                }

                Button {
                    do {
                        try viewModel.startQuickAdd(input: input)
                        errorMessage = nil
                        shouldNavigateToReview = true
                    } catch {
                        errorMessage = String(describing: error)
                    }
                } label: {
                    Text("Create Draft")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(BentoPrimaryButtonStyle())
                .accessibilityIdentifier("quickAddCreateDraftButton")
                .disabled(input.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                          input.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(20)
        }
        .navigationTitle("Quick Add")
        .navigationBarTitleDisplayMode(.inline)
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .navigationDestination(isPresented: $shouldNavigateToReview) {
            DraftReviewView(viewModel: viewModel, startStep: 1)
        }
    }

    private func quickAddField(
        _ title: String,
        text: Binding<String>,
        prompt: String,
        keyboard: UIKeyboardType = .default,
        autocap: TextInputAutocapitalization = .sentences,
        axis: Axis = .horizontal,
        identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(BentoTheme.secondaryText)
            TextField(prompt, text: text, axis: axis)
                .keyboardType(keyboard)
                .textInputAutocapitalization(autocap)
                .autocorrectionDisabled(keyboard == .URL || keyboard == .emailAddress)
                .font(.body)
                .foregroundStyle(BentoTheme.primaryText)
                .lineLimit(axis == .vertical ? 3...6 : 1...1)
                .padding(14)
                .background(BentoTheme.elevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            text.wrappedValue.isEmpty ? BentoTheme.border : BentoTheme.accent.opacity(0.35),
                            lineWidth: 1
                        )
                )
                .accessibilityIdentifier(identifier)
        }
    }
}
