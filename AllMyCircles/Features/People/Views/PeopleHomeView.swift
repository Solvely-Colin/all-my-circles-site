import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel

    var body: some View {
        List {
            if let draft = viewModel.currentDraft {
                Section("Recovery") {
                    NavigationLink {
                        DraftReviewView(viewModel: viewModel)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recoveryTitle(for: draft))
                                .font(.headline)
                            Text("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("State: \(draft.processingState.rawValue)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityIdentifier("recoveredDraftRow")
                }
            }

            Section("People") {
                if viewModel.savedContacts.isEmpty {
                    ContentUnavailableView("No saved people yet", systemImage: "person.crop.circle.badge.plus", description: Text("Finalize a draft to create the first local relationship record."))
                } else {
                    ForEach(viewModel.savedContacts, id: \.id) { contact in
                        NavigationLink {
                            PersonDetailView(contact: contact)
                                .onAppear { viewModel.selectSavedContact(contact) }
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(contact.fullName)
                                    .font(.headline)
                                if let encounter = contact.encounters.first {
                                    Text([encounter.eventName, encounter.locationName].filter { !$0.isEmpty }.joined(separator: " • "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .accessibilityIdentifier("savedPersonRow_\(contact.id.uuidString)")
                    }
                }
            }
        }
        .navigationTitle("People")
    }

    private func recoveryTitle(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Unfinished Draft"
    }
}
