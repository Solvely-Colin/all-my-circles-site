import SwiftUI

struct CirclesHomeView: View {
    @Bindable var organizationViewModel: PeopleOrganizationViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
                heroSection
                circlesSection
            }
            .padding(BentoTheme.Spacing.large)
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Circles")
        .task {
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    private var heroSection: some View {
        BentoCard(tone: .active, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text("Circles hold the living context")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)

                Text("Group saved relationships into circles without hiding member counts or seed rationale. The summary below still reflects the persisted organization layer.")
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(summaryLabel)
                    .accessibilityIdentifier("circlesSummaryCountLabel")
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
            }
        }
    }

    private var circlesSection: some View {
        BentoSection(title: "Circles", eyebrow: "Saved groups") {
            if organizationViewModel.circleSummaries.isEmpty {
                ContentUnavailableView(
                    "No circles yet",
                    systemImage: "person.3.sequence",
                    description: Text("Create or seed a circle to organize saved relationships.")
                )
            } else {
                VStack(spacing: BentoTheme.Spacing.medium) {
                    ForEach(organizationViewModel.circleSummaries) { circle in
                        NavigationLink {
                            CircleDetailView(circleID: circle.id, organizationViewModel: organizationViewModel)
                        } label: {
                            VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                                Text([circle.emoji, circle.name].filter { !$0.isEmpty }.joined(separator: " "))
                                    .font(.headline)
                                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                                Text(memberLabel(for: circle.memberCount))
                                    .font(.subheadline)
                                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                if !circle.smartRuleSeedSummary.isEmpty {
                                    Text(circle.smartRuleSeedSummary)
                                        .font(.caption)
                                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(BentoTheme.Spacing.medium)
                            .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: BentoTheme.Radius.medium, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("circleRow_\(circle.name.replacingOccurrences(of: " ", with: "-").lowercased())")
                    }
                }
            }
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
