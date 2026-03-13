import SwiftUI

struct PeopleHomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

    var body: some View {
<<<<<<< HEAD
        ScrollView {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
                heroSection
=======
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

            if let draft = viewModel.currentDraft {
                recoverySection(draft)
            }
>>>>>>> gsd/M002/S04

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
            .padding(BentoTheme.Spacing.large)
        }
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
        .scrollContentBackground(.hidden)
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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

    private var heroSection: some View {
        BentoCard(tone: heroTone, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text(heroTitle)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)

                Text(heroSummary)
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: BentoTheme.Spacing.small) {
                    statPill(title: recentCountLabel, tone: .active)
                    if organizationViewModel.isRecallActive {
                        statPill(title: recallCountLabel, tone: organizationViewModel.recallResults.isEmpty ? .warning : .success)
                    }
                    if viewModel.currentDraft != nil {
                        statPill(title: "Recovery waiting", tone: .warning)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func recoverySection(_ draft: ContactDraft) -> some View {
        BentoSection(title: "Recovery", eyebrow: "Unfinished draft") {
            NavigationLink {
                DraftReviewView(viewModel: viewModel)
            } label: {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                HStack(alignment: .top, spacing: BentoTheme.Spacing.medium) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(recoveryTitle(for: draft))
                            .font(.headline)
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        Text("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        Text("State: \(draft.processingState.rawValue)")
                            .font(.caption)
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundStyle(BentoTheme.Palette.inkTertiary)
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                }
                .padding(BentoTheme.Spacing.medium)
                .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("recoveredDraftRow")
            .accessibilityLabel("Resume unfinished \(draft.captureEntryPoint.rawValue) draft")
        }
    }

    private var recallSection: some View {
<<<<<<< HEAD
        BentoSection(title: "Recall", eyebrow: "Search memory") {
            Text("Recall people by company, event, location, notes, or interests.")
                .font(.footnote)
                .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
        Section {
            BentoCard(tone: .support, prominence: 18) {
                Text("Recall people by company, event, location, notes, or interests.")
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04

            BentoFieldSurface {
                TextField(
                    "Search people memories",
                    text: Binding(
                        get: { organizationViewModel.recallQuery },
                        set: { try? organizationViewModel.updateRecallQuery($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(BentoTheme.Palette.inkPrimary)
                .accessibilityIdentifier("peopleRecallQueryField")
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
                                    .background(selected ? BentoTheme.Palette.evergreen : BentoTheme.Palette.subtle)
                                    .foregroundStyle(selected ? Color.white : BentoTheme.Palette.inkPrimary)
                                    .clipShape(Capsule())
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                .bentoFieldBackground(tone: .support)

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
>>>>>>> gsd/M002/S04
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("peopleRecallFilter_\(slug(circle.name))")
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var recentPeopleSection: some View {
        BentoSection(title: "Recent people", eyebrow: "Saved detail") {
            if organizationViewModel.recentPeople.isEmpty {
                ContentUnavailableView(
                    "No saved people yet",
                    systemImage: "person.crop.circle.badge.plus",
                    description: Text("Finalize a draft to create the first local relationship record.")
                )
            } else {
                Text("Recent People")
                    .font(.headline)
                    .foregroundStyle(.clear)
                    .frame(height: 0)
                    .accessibilityIdentifier("recentPeopleSectionHeader")

                VStack(spacing: BentoTheme.Spacing.medium) {
                    ForEach(organizationViewModel.recentPeople) { person in
                        personRow(person, identifierPrefix: "recentPersonRow")
                    }
                }
            }
        }
    }

    private var recallResultsSection: some View {
<<<<<<< HEAD
        BentoSection(title: "Recall results", eyebrow: "Matches") {
=======
        Section {
            ForEach(organizationViewModel.recallResults) { result in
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
>>>>>>> gsd/M002/S04
            Text("Recall Results")
                .font(.headline)
                .foregroundStyle(.clear)
                .frame(height: 0)
                .accessibilityIdentifier("peopleRecallResultsHeader")

            VStack(spacing: BentoTheme.Spacing.medium) {
                ForEach(organizationViewModel.recallResults) { result in
                    NavigationLink {
                        PersonDetailView(
                            detail: result.personDetailSnapshot,
                            organizationViewModel: organizationViewModel
                        )
                        .onAppear { viewModel.selectSavedContact(result.personDetailSnapshot.contact) }
                    } label: {
                        VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                            Text(result.fullName)
                                .font(.headline)
                                .foregroundStyle(BentoTheme.Palette.inkPrimary)
                            if !result.organizationName.isEmpty {
                                Text(result.organizationName)
                                    .font(.subheadline)
                                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                            }
                            if let reasons = recallReasonText(for: result), !reasons.isEmpty {
                                Text(reasons)
                                    .font(.caption)
                                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                    .accessibilityIdentifier("peopleRecallResultReason_\(result.fullName)")
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(BentoTheme.Spacing.medium)
                        .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("peopleRecallResultRow_\(result.fullName)")
                }
            }
        }
    }

    private var recallEmptySection: some View {
        BentoSection(title: "Recall results", eyebrow: "No matches") {
            Text("Recall Results")
                .font(.headline)
                .foregroundStyle(.clear)
                .frame(height: 0)
                .accessibilityIdentifier("peopleRecallResultsHeader")

            if let state = organizationViewModel.emptyRecallState {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
=======
                BentoCard(tone: .support, prominence: 16) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .support, prominence: 16) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .support, prominence: 16) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .support, prominence: 16) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
                        .accessibilityIdentifier("peopleRecallEmptyTitle")
                    if !state.message.isEmpty {
                        Text(state.message)
                            .font(.subheadline)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
                            .accessibilityIdentifier("peopleRecallEmptyMessage")
                    }
                    if !state.appliedFiltersSummary.isEmpty {
                        Text(state.appliedFiltersSummary)
                            .font(.caption)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
                            .accessibilityIdentifier("peopleRecallEmptyFilters")
                    }
                }
            }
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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
                BentoCard(tone: .neutral, prominence: 16) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .neutral, prominence: 16) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .neutral, prominence: 16) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                BentoCard(tone: .neutral, prominence: 16) {
                    Text(person.fullName)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.primaryText)
                    if !person.organizationName.isEmpty {
                        Text(person.organizationName)
                            .font(.subheadline)
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
                    }
                    if !person.lastEncounterSummary.isEmpty {
                        Text(person.lastEncounterSummary)
                            .font(.caption)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
=======
                            .foregroundStyle(BentoTheme.secondaryText)
>>>>>>> gsd/M002/S04
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(BentoTheme.Spacing.medium)
                .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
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

    private var heroTitle: String {
        organizationViewModel.isRecallActive ? "Recall grounded in saved truth" : "Recent people, ready to resume"
    }

    private var heroSummary: String {
        if organizationViewModel.isRecallActive {
            return organizationViewModel.recallResults.isEmpty
                ? "Recall is active, but nothing matched yet. Keep filters honest and inspect the empty-state guidance below."
                : "Recall is using the same saved detail snapshots you rely on in person detail, not a parallel summary layer."
        }
        return viewModel.currentDraft == nil
            ? "Browse recent people and circles from the same persisted memory store that powers detail and sync surfaces."
            : "A draft still needs attention. Resume it when you are ready, then continue exploring saved people below."
    }

    private var recentCountLabel: String {
        let count = organizationViewModel.recentPeople.count
        return count == 1 ? "1 recent person" : "\(count) recent people"
    }

    private var recallCountLabel: String {
        let count = organizationViewModel.recallResults.count
        return count == 1 ? "1 recall result" : "\(count) recall results"
    }

    private var heroTone: BentoTheme.StatusTone {
        if viewModel.currentDraft != nil { return .warning }
        if organizationViewModel.isRecallActive {
            return organizationViewModel.recallResults.isEmpty ? .warning : .success
        }
        return .active
    }

    private func statPill(title: String, tone: BentoTheme.StatusTone) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tone.fill, in: Capsule())
    }
}
