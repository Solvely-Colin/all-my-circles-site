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
                TextField("Email", text: $input.emailAddress)
                    .accessibilityIdentifier("quickAddEmailField")
            }

            Section("Encounter") {
                TextField("Event", text: $input.eventName)
                    .accessibilityIdentifier("quickAddEventField")
                TextField("Location", text: $input.locationName)
                    .accessibilityIdentifier("quickAddLocationField")
                TextField("Encounter notes", text: $input.encounterNotes)
                    .accessibilityIdentifier("quickAddEncounterNotesField")
            }

            Button("Create Draft") {
                do {
                    try viewModel.startQuickAdd(input: input)
                    errorMessage = nil
                    shouldNavigateToReview = true
                } catch {
                    errorMessage = String(describing: error)
                }
            }
            .accessibilityIdentifier("quickAddCreateDraftButton")

            NavigationLink(isActive: $shouldNavigateToReview) {
                DraftReviewView(viewModel: viewModel)
            } label: {
                EmptyView()
            }
            .hidden()

            if let draft = viewModel.currentDraft {
                Text("Draft: \(draft.id.uuidString)")
                    .font(.footnote.monospaced())
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .navigationTitle("Quick Add")
    }
}
