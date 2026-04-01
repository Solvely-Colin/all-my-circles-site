import SwiftUI

struct CircleDetailView: View {
    let circleID: UUID
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @State private var showingAddMembers = false

    var body: some View {
        List {
            Section("Members") {
                let members = (try? organizationViewModel.members(forCircleID: circleID)) ?? []
                if members.isEmpty {
                    Text("No members yet — tap Add Members to get started.")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("circleDetailEmptyMembers")
                } else {
                    ForEach(members) { member in
                        if let detail = organizationViewModel.personDetail(for: member.id) {
                            NavigationLink {
                                PersonDetailView(detail: detail, organizationViewModel: organizationViewModel)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(member.fullName)
                                    if !member.organizationName.isEmpty {
                                        Text(member.organizationName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .accessibilityIdentifier("circleMemberRow_\(member.fullName)")
                        }
                    }
                    .onDelete { offsets in
                        let members = (try? organizationViewModel.members(forCircleID: circleID)) ?? []
                        for index in offsets {
                            try? organizationViewModel.toggleMembership(contactID: members[index].id, circleID: circleID)
                        }
                    }
                }
            }

            if !circle.notes.isEmpty {
                Section("Notes") {
                    Text(circle.notes)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(circle.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddMembers = true
                } label: {
                    Label("Add Members", systemImage: "person.badge.plus")
                }
                .accessibilityIdentifier("addMembersButton")
            }
        }
        .sheet(isPresented: $showingAddMembers) {
            AddMembersSheet(circleID: circleID, organizationViewModel: organizationViewModel)
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    private var circle: CircleSummary {
        organizationViewModel.circleSummaries.first(where: { $0.id == circleID })
            ?? CircleSummary(id: circleID, name: "Circle", emoji: "", notes: "", memberCount: 0, smartRuleSeedSummary: "")
    }
}

struct AddMembersSheet: View {
    let circleID: UUID
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredPeople) { person in
                    let isMember = organizationViewModel.personDetail(for: person.id)?
                        .membershipOptions.first(where: { $0.id == circleID })?.isMember ?? false
                    Button {
                        try? organizationViewModel.toggleMembership(contactID: person.id, circleID: circleID)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(person.fullName)
                                    .foregroundStyle(.primary)
                                if !person.organizationName.isEmpty {
                                    Text(person.organizationName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if isMember {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.accentColor)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("addMemberRow_\(person.fullName)")
                }
            }
            .searchable(text: $searchText, prompt: "Search people")
            .navigationTitle("Add Members")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var filteredPeople: [RecentPersonSummary] {
        let all = organizationViewModel.recentPeople
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return all }
        let query = searchText.lowercased()
        return all.filter {
            $0.fullName.lowercased().contains(query) || $0.organizationName.lowercased().contains(query)
        }
    }
}
