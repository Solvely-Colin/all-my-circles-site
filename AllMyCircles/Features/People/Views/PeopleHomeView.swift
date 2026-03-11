import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

    var body: some View {
        List {
            if let draft = viewModel.currentDraft {
                recoverySection(draft)
            }

            recallSection

            switch organizationViewModel.visiblePeopleSection {
            case .recent:
                recentPeopleSection
            case .results:
                recallResultsSection
            case .empty:
                recallEmptySection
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

    @ViewBuilder
    private func recoverySection(_ draft: ContactDraft) -> some View {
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
            .accessibilityLabel("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
        }
    }

    private var recallSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recall people by company, event, location, notes, or interests.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                TextField(
                    "Search people memories",
                    text: Binding(
                        get: { organizationViewModel.recallQuery },
                        set: { try? organizationViewModel.updateRecallQuery($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("peopleRecallQueryField")

                if !organizationViewModel.availableCircles.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(organizationViewModel.availableCircles) { circle in
                                let selected = selectedCircleIDs.contains(circle.id)
                                Button {
                                    toggleCircleFilter(circle.id)
                                } label: {
                                    Text(circle.name)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selected ? Color.accentColor : Color.secondary.opacity(0.12))
                                        .foregroundStyle(selected ? Color.white : Color.primary)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("peopleRecallFilter_\(slug(circle.name))")
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("Recall")
        }
    }

    private var recentPeopleSection: some View {
        Section {
            if organizationViewModel.recentPeople.isEmpty {
                ContentUnavailableView(
                    "No saved people yet",
                    systemImage: "person.crop.circle.badge.plus",
                    description: Text("Finalize a draft to create the first local relationship record.")
                )
            } else {
                ForEach(organizationViewModel.recentPeople) { person in
                    personRow(person, identifierPrefix: "recentPersonRow")
                }
            }
        } header: {
            Text("Recent People")
                .accessibilityIdentifier("recentPeopleSectionHeader")
        }
    }

    private var recallResultsSection: some View {
        Section {
            ForEach(organizationViewModel.recallResults) { result in
                NavigationLink {
                    PersonDetailView(
                        detail: result.personDetailSnapshot,
                        organizationViewModel: organizationViewModel
                    )
                    .onAppear { viewModel.selectSavedContact(result.personDetailSnapshot.contact) }
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(result.fullName)
                            .font(.headline)
                        if !result.organizationName.isEmpty {
                            Text(result.organizationName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        if let reasons = recallReasonText(for: result), !reasons.isEmpty {
                            Text(reasons)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .accessibilityIdentifier("peopleRecallResultReason_\(result.fullName)")
                        }
                    }
                    .padding(.vertical, 4)
                }
                .accessibilityIdentifier("peopleRecallResultRow_\(result.fullName)")
            }
        } header: {
            Text("Recall Results")
                .accessibilityIdentifier("peopleRecallResultsHeader")
        }
    }

    private var recallEmptySection: some View {
        Section {
            if let state = organizationViewModel.emptyRecallState {
                VStack(alignment: .leading, spacing: 8) {
                    Text(state.title)
                        .font(.headline)
                        .accessibilityIdentifier("peopleRecallEmptyTitle")
                    if !state.message.isEmpty {
                        Text(state.message)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("peopleRecallEmptyMessage")
                    }
                    if !state.appliedFiltersSummary.isEmpty {
                        Text(state.appliedFiltersSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("peopleRecallEmptyFilters")
                    }
                }
                .padding(.vertical, 6)
            }
        } header: {
            Text("Recall Results")
                .accessibilityIdentifier("peopleRecallResultsHeader")
        }
    }

    @ViewBuilder
    private func personRow(_ person: RecentPersonSummary, identifierPrefix: String) -> some View {
        if let contact = organizationViewModel.contact(for: person.id) {
            NavigationLink {
                PersonDetailView(
                    detail: organizationViewModel.personDetail(for: person.id) ?? PersonDetailSnapshot(contact: contact, circleNames: [], encounterTimeline: [], sourceCaptures: [], sourceCaptureSummaries: [], mergeOutcomeSummary: nil, membershipOptions: []),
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
            .accessibilityIdentifier("\(identifierPrefix)_\(person.fullName)")
        }
    }

    private var selectedCircleIDs: [UUID] {
        organizationViewModel.recallFilters.flatMap { filter in
            switch filter {
            case .circleIDs(let ids):
                return ids
            case .eventIDs:
                return []
            }
        }
    }

    private func toggleCircleFilter(_ circleID: UUID) {
        var ids = selectedCircleIDs
        if let index = ids.firstIndex(of: circleID) {
            ids.remove(at: index)
        } else {
            ids.append(circleID)
        }

        var filters = organizationViewModel.recallFilters.filter {
            if case .circleIDs = $0 { return false }
            return true
        }
        if !ids.isEmpty {
            filters.append(.circleIDs(ids))
        }
        try? organizationViewModel.setRecallFilters(filters)
    }

    private func recallReasonText(for result: RecallResultSummary) -> String? {
        let labels = result.matchReasons.map(\.label)
        guard !labels.isEmpty else { return nil }
        return labels.joined(separator: " • ")
    }

    private func slug(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
    }

    private func recoveryTitle(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Unfinished Draft"
    }
}
