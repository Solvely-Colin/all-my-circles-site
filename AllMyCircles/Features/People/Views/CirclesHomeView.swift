import SwiftUI

struct CirclesHomeView: View {
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

    var body: some View {
        List {
            Section {
                Text(summaryLabel)
                    .accessibilityIdentifier("circlesSummaryCountLabel")
                    .foregroundStyle(.secondary)
            }

            Section("Circles") {
                if organizationViewModel.circleSummaries.isEmpty {
                    ContentUnavailableView(
                        "No circles yet",
                        systemImage: "person.3.sequence",
                        description: Text("Create or seed a circle to organize saved relationships.")
                    )
                } else {
                    ForEach(organizationViewModel.circleSummaries) { circle in
                        NavigationLink {
                            CircleDetailView(circleID: circle.id, organizationViewModel: organizationViewModel)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text([circle.emoji, circle.name].filter { !$0.isEmpty }.joined(separator: " "))
                                    .font(.headline)
                                Text(memberLabel(for: circle.memberCount))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                if !circle.smartRuleSeedSummary.isEmpty {
                                    Text(circle.smartRuleSeedSummary)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .accessibilityIdentifier("circleRow_\(circle.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                    }
                }
            }
        }
        .navigationTitle("Circles")
        .task {
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    private var summaryLabel: String {
        let count = organizationViewModel.circleSummaries.count
        return count == 1 ? "1 circle" : "\(count) circles"
    }

    private func memberLabel(for count: Int) -> String {
        count == 1 ? "1 member" : "\(count) members"
    }
}
