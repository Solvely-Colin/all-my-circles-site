import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @Bindable var entitlementStatusViewModel: EntitlementStatusViewModel

    var body: some View {
        List {
            // In-flight draft recovery banner
            if let draft = viewModel.currentDraft {
                Section {
                    draftRecoveryRow(draft)
                }
            }

            // Blocked create warning
            if let blockedCreateReasonCode = organizationViewModel.blockedCreateReasonCode,
               let blockedCreateMessage = organizationViewModel.entitlementSummary?.blockedCreateMessage {
                Section {
                    blockedCreateRow(
                        code: blockedCreateReasonCode,
                        message: blockedCreateMessage,
                        usageLabel: organizationViewModel.contactUsageSummary?.usageLabel,
                        upgradeMessage: organizationViewModel.entitlementSummary?.upgradeMessage
                    )
                }
            }

            // Search + circle filters
            searchSection

            // Contact results
            switch organizationViewModel.visiblePeopleSection {
            case .recent:
                recentPeopleSection
            case .results:
                recallResultsSection
            case .empty:
                recallEmptySection
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .navigationTitle("People")
        .navigationBarTitleDisplayMode(.large)
        .task {
            try? organizationViewModel.refresh()
            try? viewModel.refreshState()
            await entitlementStatusViewModel.refresh()
        }
        .refreshable {
            try? viewModel.refreshState()
            try? organizationViewModel.refresh()
            await entitlementStatusViewModel.refresh()
        }
    }

    // MARK: - Search section

    private var searchSection: some View {
        Section {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(BentoTheme.tertiaryText)
                    .font(.subheadline)
                TextField("Name, company, event, location…", text: Binding(
                    get: { organizationViewModel.recallQuery },
                    set: { try? organizationViewModel.updateRecallQuery($0) }
                ))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("peopleRecallQueryField")
                if !organizationViewModel.recallQuery.isEmpty {
                    Button {
                        try? organizationViewModel.updateRecallQuery("")
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(BentoTheme.tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)

            if !organizationViewModel.availableCircles.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(organizationViewModel.availableCircles) { circle in
                            let selected = selectedCircleIDs.contains(circle.id)
                            Button {
                                toggleCircleFilter(circle.id)
                            } label: {
                                HStack(spacing: 4) {
                                    if !circle.emoji.isEmpty {
                                        Text(circle.emoji).font(.caption)
                                    }
                                    Text(circle.name)
                                        .font(.footnote.weight(.medium))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    selected ? BentoTheme.accentSoft : BentoTheme.elevated,
                                    in: Capsule()
                                )
                                .foregroundStyle(selected ? BentoTheme.accent : BentoTheme.primaryText)
                                .overlay(
                                    Capsule()
                                        .stroke(selected ? BentoTheme.toneStroke(.accent) : BentoTheme.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("peopleRecallFilter_\(slug(circle.name))")
                        }
                    }
                    .padding(.vertical, 2)
                    .padding(.horizontal, 2)
                }
                .listRowInsets(EdgeInsets(top: 0, leading: 12, bottom: 8, trailing: 12))
            }
        }
    }

    // MARK: - Contact list sections

    private var recentPeopleSection: some View {
        Section {
            if organizationViewModel.recentPeople.isEmpty {
                ContentUnavailableView(
                    "No contacts yet",
                    systemImage: "person.crop.circle.badge.plus",
                    description: Text("Finalize a draft to create the first relationship record.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(organizationViewModel.recentPeople) { person in
                    personRow(person, identifierPrefix: "recentPersonRow")
                }
            }
        } header: {
            Text("Recent")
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
                    recallResultRow(result)
                }
                .accessibilityIdentifier("peopleRecallResultRow_\(result.fullName)")
            }
        } header: {
            Text("Results")
                .accessibilityIdentifier("peopleRecallResultsHeader")
        }
    }

    private var recallEmptySection: some View {
        Section {
            if let state = organizationViewModel.emptyRecallState {
                VStack(alignment: .leading, spacing: 6) {
                    Text(state.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BentoTheme.primaryText)
                        .accessibilityIdentifier("peopleRecallEmptyTitle")
                    if !state.message.isEmpty {
                        Text(state.message)
                            .font(.footnote)
                            .foregroundStyle(BentoTheme.secondaryText)
                            .accessibilityIdentifier("peopleRecallEmptyMessage")
                    }
                    if !state.appliedFiltersSummary.isEmpty {
                        Text(state.appliedFiltersSummary)
                            .font(.caption)
                            .foregroundStyle(BentoTheme.tertiaryText)
                            .accessibilityIdentifier("peopleRecallEmptyFilters")
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("Results")
                .accessibilityIdentifier("peopleRecallResultsHeader")
        }
    }

    // MARK: - Row views

    @ViewBuilder
    private func personRow(_ person: RecentPersonSummary, identifierPrefix: String) -> some View {
        if let contact = organizationViewModel.contact(for: person.id) {
            NavigationLink {
                PersonDetailView(
                    detail: organizationViewModel.personDetail(for: person.id) ?? PersonDetailSnapshot(
                        contact: contact,
                        circleNames: [],
                        encounterTimeline: [],
                        sourceCaptures: [],
                        sourceCaptureSummaries: [],
                        mergeOutcomeSummary: nil,
                        membershipOptions: []
                    ),
                    organizationViewModel: organizationViewModel
                )
                .onAppear { viewModel.selectSavedContact(contact) }
            } label: {
                contactRowLabel(
                    name: person.fullName,
                    organization: person.organizationName,
                    encounterSummary: person.lastEncounterSummary
                )
            }
            .accessibilityIdentifier("\(identifierPrefix)_\(person.fullName)")
        }
    }

    private func recallResultRow(_ result: RecallResultSummary) -> some View {
        HStack(spacing: 12) {
            avatarView(name: result.fullName, size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(result.fullName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                if !result.organizationName.isEmpty {
                    Text(result.organizationName)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }
                if let reasons = recallReasonText(for: result) {
                    Text(reasons)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.accent)
                        .lineLimit(1)
                        .accessibilityIdentifier("peopleRecallResultReason_\(result.fullName)")
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }

    private func contactRowLabel(name: String, organization: String, encounterSummary: String) -> some View {
        HStack(spacing: 12) {
            avatarView(name: name, size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                if !organization.isEmpty {
                    Text(organization)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }
            }

            Spacer(minLength: 0)

            if !encounterSummary.isEmpty {
                Text(encounterSummary)
                    .font(.caption2)
                    .foregroundStyle(BentoTheme.tertiaryText)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                    .frame(maxWidth: 80, alignment: .trailing)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Utility rows

    private func draftRecoveryRow(_ draft: ContactDraft) -> some View {
        NavigationLink {
            DraftReviewView(viewModel: viewModel)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.warm)
                    .frame(width: 20)
                VStack(alignment: .leading, spacing: 2) {
                    Text(recoveryTitle(for: draft))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BentoTheme.primaryText)
                    Text("Draft in progress — tap to review")
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }
            }
            .padding(.vertical, 2)
        }
        .accessibilityIdentifier("recoveredDraftRow")
    }

    private func blockedCreateRow(
        code: String,
        message: String,
        usageLabel: String?,
        upgradeMessage: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Contact limit reached", systemImage: "exclamationmark.circle")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BentoTheme.danger)

            Text(message)
                .font(.footnote)
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("peopleCreateBlockedMessage")

            if let usageLabel, !usageLabel.isEmpty {
                Text(usageLabel)
                    .font(.caption)
                    .foregroundStyle(BentoTheme.tertiaryText)
                    .accessibilityIdentifier("peopleContactUsageSummary")
            }

            if let upgradeMessage, !upgradeMessage.isEmpty {
                Text(upgradeMessage)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(BentoTheme.accent)
                    .accessibilityIdentifier("peopleUpgradeMessage")
            }

            Text(code)
                .font(.caption.monospaced())
                .foregroundStyle(BentoTheme.danger.opacity(0.7))
                .accessibilityIdentifier("peopleCreateBlockedCode")
        }
        .padding(.vertical, 4)
        .accessibilityIdentifier("peopleCreateBlockedCard")
    }

    // MARK: - Avatar

    private func avatarView(name: String, size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(BentoTheme.accentSoft)
                .frame(width: size, height: size)
            Text(initials(for: name))
                .font(size >= 48 ? .headline : .footnote.weight(.semibold))
                .foregroundStyle(BentoTheme.accent)
        }
    }

    private func initials(for name: String) -> String {
        let words = name.split(separator: " ").prefix(2)
        return words.compactMap { $0.first.map(String.init) }.joined().uppercased()
    }

    // MARK: - Helpers

    private var selectedCircleIDs: [UUID] {
        organizationViewModel.recallFilters.flatMap { filter in
            switch filter {
            case .circleIDs(let ids): return ids
            case .eventIDs: return []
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
        if !ids.isEmpty { filters.append(.circleIDs(ids)) }
        try? organizationViewModel.setRecallFilters(filters)
    }

    private func recallReasonText(for result: RecallResultSummary) -> String? {
        let labels = result.matchReasons.map(\.label)
        return labels.isEmpty ? nil : labels.joined(separator: " · ")
    }

    private func slug(_ value: String) -> String {
        value.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
    }

    private func recoveryTitle(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return "Unfinished Draft"
    }
}
