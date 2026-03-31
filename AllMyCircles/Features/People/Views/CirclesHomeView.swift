import SwiftUI

struct CirclesHomeView: View {
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @State private var showingCreate = false
    @State private var activeTagFilter: String? = nil

    var body: some View {
        List {
            if !availableTags.isEmpty {
                tagFilterSection
            }

            Section("Circles") {
                if filteredCircles.isEmpty && activeTagFilter != nil {
                    ContentUnavailableView(
                        "No circles match",
                        systemImage: "tag.slash",
                        description: Text("No circles have the \"\(activeTagFilter!)\" tag.")
                    )
                } else if organizationViewModel.circleSummaries.isEmpty {
                    ContentUnavailableView(
                        "No circles yet",
                        systemImage: "person.3.sequence",
                        description: Text("Tap + to create your first circle.")
                    )
                } else {
                    ForEach(filteredCircles) { circle in
                        NavigationLink {
                            CircleDetailView(circleID: circle.id, organizationViewModel: organizationViewModel)
                        } label: {
                            circleRow(circle)
                        }
                        .accessibilityIdentifier("circleRow_\(circle.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                        .dropDestination(for: String.self) { uuidStrings, _ in
                            let contactIDs = uuidStrings.compactMap(UUID.init(uuidString:))
                            guard !contactIDs.isEmpty else { return false }
                            var added = false
                            for contactID in contactIDs {
                                if (try? organizationViewModel.toggleMembership(contactID: contactID, circleID: circle.id)) != nil {
                                    added = true
                                }
                            }
                            return added
                        } isTargeted: { _ in }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let circle = filteredCircles[index]
                            try? organizationViewModel.deleteCircle(id: circle.id)
                        }
                    }
                }
            }
        }
        .navigationTitle("Circles")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingCreate = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("circlesCreateButton")
            }
        }
        .sheet(isPresented: $showingCreate) {
            CircleCreateEditView(
                mode: .create,
                organizationViewModel: organizationViewModel,
                onDismiss: { showingCreate = false }
            )
        }
        .task {
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    @ViewBuilder
    private func circleRow(_ circle: CircleSummary) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text([circle.emoji, circle.name].filter { !$0.isEmpty }.joined(separator: " "))
                .font(.body)
            Text(memberLabel(for: circle.memberCount))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if !circle.smartRuleSeedSummary.isEmpty {
                Text(circle.smartRuleSeedSummary)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 2)
    }

    private var tagFilterSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    tagChip(label: "All", isSelected: activeTagFilter == nil) {
                        activeTagFilter = nil
                    }
                    ForEach(availableTags, id: \.self) { tag in
                        tagChip(label: tag, isSelected: activeTagFilter == tag) {
                            activeTagFilter = (activeTagFilter == tag) ? nil : tag
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("Filter by Tag")
        }
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
        .listRowBackground(Color.clear)
    }

    @ViewBuilder
    private func tagChip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? AppTheme.accent.opacity(0.12) : Color(.tertiarySystemFill),
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? AppTheme.accent : Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("circleTagFilter_\(label.lowercased())")
    }

    private var availableTags: [String] {
        let rawTags = organizationViewModel.circleSummaries.flatMap { circle in
            circle.smartRuleSeedSummary
                .components(separatedBy: " • ")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
        }
        return Array(NSOrderedSet(array: rawTags)) as? [String] ?? []
    }

    private var filteredCircles: [CircleSummary] {
        guard let tag = activeTagFilter else {
            return organizationViewModel.circleSummaries
        }
        return organizationViewModel.circleSummaries.filter { circle in
            circle.smartRuleSeedSummary
                .components(separatedBy: " • ")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .contains(tag)
        }
    }

    private func memberLabel(for count: Int) -> String {
        count == 1 ? "1 member" : "\(count) members"
    }
}
