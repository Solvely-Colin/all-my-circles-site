import SwiftUI

struct QuickAddView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @State private var input = QuickAddDraftInput()
    @State private var errorMessage: String?
    @State private var shouldNavigateToReview = false

    var body: some View {
        Form {
            Section("Person") {
                TextField("Full name", text: $input.fullName)
                    .accessibilityIdentifier("quickAddFullNameField")
                TextField("Organization", text: $input.organizationName)
                    .accessibilityIdentifier("quickAddOrganizationField")
                TextField("Role", text: $input.roleTitle)
                    .accessibilityIdentifier("quickAddRoleField")
                TextField("Email", text: $input.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("quickAddEmailField")
                TextField("Phone", text: $input.phoneNumber)
                    .keyboardType(.phonePad)
                    .textInputAutocapitalization(.never)
                    .accessibilityIdentifier("quickAddPhoneField")
                TextField("LinkedIn", text: $input.linkedInURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("quickAddLinkedInField")
            }

            Section {
                TextField("Event", text: $input.eventName)
                    .accessibilityIdentifier("quickAddEventField")
                TextField("Location", text: $input.locationName)
                    .accessibilityIdentifier("quickAddLocationField")
                TextField("Notes — why this person matters", text: $input.encounterNotes, axis: .vertical)
                    .lineLimit(3...6)
                    .accessibilityIdentifier("quickAddEncounterNotesField")
            } header: {
                Text("Encounter context")
            } footer: {
                Text("Where and why matters — this is the context that makes the contact worth keeping.")
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }

            Section {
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
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .disabled(
                    input.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                    input.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
                .accessibilityIdentifier("quickAddCreateDraftButton")
            }
        }
        .navigationTitle("Quick Add")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $shouldNavigateToReview) {
            DraftReviewView(viewModel: viewModel, startStep: 1)
        }
    }
}
