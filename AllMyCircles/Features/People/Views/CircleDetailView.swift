import SwiftUI

struct CircleDetailView: View {
    let circleID: UUID
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    @State private var showingEdit = false
    @State private var memberToMove: RecentPersonSummary? = nil

    var body: some View {
        List {
            Section("Overview") {
                Text(memberCountLabel)
                    .accessibilityIdentifier("circleDetailMemberCountLabel")
                if !circle.smartRuleSeedSummary.isEmpty {
                    detailRow("Type", value: circle.smartRuleSeedSummary)
                }
                if !circle.notes.isEmpty {
                    detailRow("Notes", value: circle.notes)
                }
            }

            Section("Members") {
                let members = (try? organizationViewModel.members(forCircleID: circleID)) ?? []
                if members.isEmpty {
                    Text("No members yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(members) { member in
                        if let detail = organizationViewModel.personDetail(for: member.id) {
                            NavigationLink {
                                PersonDetailView(detail: detail, organizationViewModel: organizationViewModel)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(member.fullName)
                                        .foregroundStyle(BentoTheme.primaryText)
                                    if !member.organizationName.isEmpty {
                                        Text(member.organizationName)
                                            .font(.caption)
                                            .foregroundStyle(BentoTheme.secondaryText)
                                    }
                                }
                            }
                            .accessibilityIdentifier("circleMemberRow_\(member.fullName)")
                            .draggable(member.id.uuidString)
                            .contextMenu {
                                moveToCircleMenu(for: member)
                                Divider()
                                Button(role: .destructive) {
                                    try? organizationViewModel.toggleMembership(contactID: member.id, circleID: circleID)
                                } label: {
                                    Label("Remove from Circle", systemImage: "person.badge.minus")
                                }
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .navigationTitle(circle.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    showingEdit = true
                }
                .accessibilityIdentifier("circleEditButton")
            }
        }
        .sheet(isPresented: $showingEdit) {
            CircleCreateEditView(
                mode: .edit(circle),
                organizationViewModel: organizationViewModel,
                onDismiss: { showingEdit = false }
            )
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    @ViewBuilder
    private func moveToCircleMenu(for member: RecentPersonSummary) -> some View {
        let otherCircles = organizationViewModel.circleSummaries.filter { $0.id != circleID }
        if !otherCircles.isEmpty {
            Menu {
                ForEach(otherCircles) { targetCircle in
                    Button {
                        try? organizationViewModel.toggleMembership(contactID: member.id, circleID: targetCircle.id)
                    } label: {
                        Label(
                            [targetCircle.emoji, targetCircle.name].filter { !$0.isEmpty }.joined(separator: " "),
                            systemImage: "person.3"
                        )
                    }
                }
            } label: {
                Label("Also Add to Circle", systemImage: "person.badge.plus")
            }
        }
    }

    private var circle: CircleSummary {
        organizationViewModel.circleSummaries.first(where: { $0.id == circleID })
            ?? CircleSummary(id: circleID, name: "Circle", emoji: "", notes: "", memberCount: 0, smartRuleSeedSummary: "")
    }

    private var memberCountLabel: String {
        circle.memberCount == 1 ? "1 member" : "\(circle.memberCount) members"
    }

    private func detailRow(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(BentoTheme.secondaryText)
            Text(value)
                .font(.body)
                .foregroundStyle(BentoTheme.primaryText)
        }
        .padding(.vertical, 2)
    }
}
