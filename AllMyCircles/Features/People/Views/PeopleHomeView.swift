import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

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

            Section {
                if organizationViewModel.recentPeople.isEmpty {
                    ContentUnavailableView(
                        "No saved people yet",
                        systemImage: "person.crop.circle.badge.plus",
                        description: Text("Finalize a draft to create the first local relationship record.")
                    )
                } else {
                    ForEach(organizationViewModel.recentPeople) { person in
                        if let contact = organizationViewModel.contact(for: person.id) {
                            NavigationLink {
                                PersonDetailView(
                                    detail: organizationViewModel.personDetail(for: person.id) ?? PersonDetailSnapshot(contact: contact, circleNames: [], encounterTimeline: [], sourceCaptures: [], membershipOptions: []),
                                    organizationViewModel: organizationViewModel
                                )
                                .onAppear { viewModel.selectSavedContact(contact) }
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(person.fullName)
                                        .font(.headline)
                                    if !person.organizationName.isEmpty {
                                        Text(person.organizationName)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                    if !person.lastEncounterSummary.isEmpty {
                                        Text(person.lastEncounterSummary)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .accessibilityIdentifier("recentPersonRow_\(person.fullName)")
                        }
                    }
                }
            } header: {
                Text("Recent People")
                    .accessibilityIdentifier("recentPeopleSectionHeader")
            }
        }
        .navigationTitle("People")
        .task {
            try? organizationViewModel.refresh()
            try? viewModel.refreshState()
        }
        .refreshable {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
        }
    }

    private func recoveryTitle(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Unfinished Draft"
    }
}
