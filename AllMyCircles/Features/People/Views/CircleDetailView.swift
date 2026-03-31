import SwiftUI

struct CircleDetailView: View {
    let circleID: UUID
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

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
                }
            }
        }
        .navigationTitle(circle.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    private var circle: CircleSummary {
        organizationViewModel.circleSummaries.first(where: { $0.id == circleID }) ?? CircleSummary(id: circleID, name: "Circle", emoji: "", notes: "", memberCount: 0, smartRuleSeedSummary: "")
    }

    private var memberCountLabel: String {
        circle.memberCount == 1 ? "1 member" : "\(circle.memberCount) members"
    }

    private func detailRow(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
        }
        .padding(.vertical, 2)
    }
}
