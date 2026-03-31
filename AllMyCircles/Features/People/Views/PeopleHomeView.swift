import SwiftUI

private extension ContactRecallMatchDimension {
    var sectionTitle: String {
        switch self {
        case .event: return "Event Connections"
        case .interest: return "Shared Interests"
        case .circle: return "Circle Members"
        case .company: return "Company"
        case .location: return "Location"
        case .notes: return "Notes"
        }
    }

    var sectionIcon: String {
        switch self {
        case .event: return "calendar"
        case .interest: return "star"
        case .circle: return "person.3"
        case .company: return "building.2"
        case .location: return "mappin"
        case .notes: return "note.text"
        }
    }
}

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @Bindable var entitlementStatusViewModel: EntitlementStatusViewModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        List {
            Section {
                BentoCard(tone: .accent, prominence: 22) {
                    BentoSectionHeader(
                        eyebrow: "People",
                        title: "Recall the relationships that matter",
                        detail: "Recent people, circle filters, and saved detail should feel calm and searchable without flattening the context you captured."
                    )
                    HStack(spacing: 10) {
                        BentoPill(text: "Recent memory", tone: .accent)
                        BentoPill(text: "Circle filters", tone: .support)
                        BentoPill(text: "Contextual recall", tone: .warm)
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .accessibilityIdentifier("peopleRecallHeroCard")
            }

            Section {
                EntitlementStatusView(
                    viewModel: entitlementStatusViewModel,
                    embedded: true,
                    showsDetailsCard: false,
                    showsBlockedCreateCard: false
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if let draft = viewModel.currentDraft {
                recoverySection(draft)
            }

            if let blockedCreateReasonCode = organizationViewModel.blockedCreateReasonCode,
               let blockedCreateMessage = organizationViewModel.entitlementSummary?.blockedCreateMessage {
                blockedCreateSection(
                    code: blockedCreateReasonCode,
                    message: blockedCreateMessage,
                    usageLabel: organizationViewModel.contactUsageSummary?.usageLabel,
                    upgradeMessage: organizationViewModel.entitlementSummary?.upgradeMessage
                )
            }

            recallSection

            if isSearchFocused
                && organizationViewModel.recallQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !organizationViewModel.recentSearches.isEmpty {
                recentSearchesSection
            }

            switch organizationViewModel.visiblePeopleSection {
            case .recent:
                recentPeopleSection
            case .results:
                recallResultsGroupedSections
            case .empty:
                recallEmptySection
            }
        }
        .scrollContentBackground(.hidden)
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .navigationTitle("People")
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

    @ViewBuilder
    private func recoverySection(_ draft: ContactDraft) -> some View {
        Section("Recovery") {
            NavigationLink {
                DraftReviewView(viewModel: viewModel)
            } label: {
                BentoCard(tone: .warm, prominence: 18) {
                    Text(recoveryTitle(for: draft))
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    Text("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
                        .font(.subheadline)
                        .foregroundStyle(BentoTheme.secondaryText)
                    Text("State: \(draft.processingState.rawValue)")
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("recoveredDraftRow")
            .accessibilityLabel("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
        }
    }

    @ViewBuilder
    private func blockedCreateSection(
        code: String,
        message: String,
        usageLabel: String?,
        upgradeMessage: String?
    ) -> some View {
        Section("Create") {
            BentoCard(tone: .danger, prominence: 18) {
                BentoSectionHeader(
                    eyebrow: "Blocked create",
                    title: "Add contact is blocked",
                    detail: "The People workspace stays readable while the free-tier creation limit is enforced at finalize time."
                )

                Text(code)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BentoTheme.danger)
                    .accessibilityIdentifier("peopleCreateBlockedCode")

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("peopleCreateBlockedMessage")

                if let usageLabel, !usageLabel.isEmpty {
                    Text(usageLabel)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.secondaryText)
                        .accessibilityIdentifier("peopleContactUsageSummary")
                }

                if let upgradeMessage, !upgradeMessage.isEmpty {
                    Text(upgradeMessage)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(BentoTheme.primaryText)
                        .accessibilityIdentifier("peopleUpgradeMessage")
                }
            }
            .accessibilityIdentifier("peopleCreateBlockedCard")
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    private var recallSection: some View {
        Section {
            BentoCard(tone: .support, prominence: 18) {
                Text("Recall people by company, event, location, notes, or interests.")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)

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
                .bentoFieldBackground(tone: .support)
                .focused($isSearchFocused)
                .onSubmit {
                    organizationViewModel.saveRecentSearch(organizationViewModel.recallQuery)
                }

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
                                        .background(selected ? BentoTheme.accentSoft : BentoTheme.elevated)
                                        .foregroundStyle(selected ? BentoTheme.accent : BentoTheme.primaryText)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule()
                                                .stroke(selected ? BentoTheme.accent.opacity(0.2) : BentoTheme.border, lineWidth: 1)
                                        )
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

    @ViewBuilder
    private var recallResultsGroupedSections: some View {
        ForEach(organizationViewModel.recallResultsByDimension) { group in
            recallDimensionSection(group)
        }
    }

    @ViewBuilder
    private func recallDimensionSection(_ group: RecallDimensionGroup) -> some View {
        Section {
            ForEach(group.results) { result in
                NavigationLink {
                    PersonDetailView(
                        detail: result.personDetailSnapshot,
                        organizationViewModel: organizationViewModel
                    )
                    .onAppear { viewModel.selectSavedContact(result.personDetailSnapshot.contact) }
                } label: {
                    BentoCard(tone: .neutral, prominence: 16) {
                        Text(result.fullName)
                            .font(.headline)
                            .foregroundStyle(BentoTheme.primaryText)
                        if !result.organizationName.isEmpty {
                            Text(result.organizationName)
                                .font(.subheadline)
                                .foregroundStyle(BentoTheme.secondaryText)
                        }
                        if let reasons = recallReasonText(for: result), !reasons.isEmpty {
                            Text(reasons)
                                .font(.caption)
                                .foregroundStyle(BentoTheme.secondaryText)
                                .accessibilityIdentifier("peopleRecallResultReason_\(result.fullName)")
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("peopleRecallResultRow_\(result.fullName)")
            }
        } header: {
            Label(group.dimension.sectionTitle, systemImage: group.dimension.sectionIcon)
                .accessibilityIdentifier("recallDimensionSection_\(group.dimension.rawValue)")
        }
    }

    private var recentSearchesSection: some View {
        Section {
            ForEach(organizationViewModel.recentSearches, id: \.self) { query in
                Button {
                    try? organizationViewModel.updateRecallQuery(query)
                    isSearchFocused = false
                } label: {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundStyle(BentoTheme.secondaryText)
                        Text(query)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.primaryText)
                        Spacer()
                        Image(systemName: "arrow.up.left")
                            .font(.caption)
                            .foregroundStyle(BentoTheme.tertiaryText)
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        organizationViewModel.removeRecentSearch(query)
                    } label: {
                        Label("Remove", systemImage: "xmark")
                    }
                }
                .accessibilityIdentifier("recentSearch_\(slug(query))")
            }
        } header: {
            Text("Recent Searches")
        }
    }

    private var recallEmptySection: some View {
        Section {
            if let state = organizationViewModel.emptyRecallState {
                BentoCard(tone: .support, prominence: 16) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                        .accessibilityIdentifier("peopleRecallEmptyTitle")
                    if !state.message.isEmpty {
                        Text(state.message)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
                            .accessibilityIdentifier("peopleRecallEmptyMessage")
                    }
                    if !state.appliedFiltersSummary.isEmpty {
                        Text(state.appliedFiltersSummary)
                            .font(.caption)
                            .foregroundStyle(BentoTheme.secondaryText)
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
                BentoCard(tone: .neutral, prominence: 16) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
                    }
                    if !person.lastEncounterSummary.isEmpty {
                        Text(person.lastEncounterSummary)
                            .font(.caption)
                            .foregroundStyle(BentoTheme.secondaryText)
                    }
                }
            }
            .buttonStyle(.plain)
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
