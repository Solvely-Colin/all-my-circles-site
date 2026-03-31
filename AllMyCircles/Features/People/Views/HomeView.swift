import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    let launchConfiguration: AppLaunchConfiguration

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                quickActionsSection
                recentPeopleSection
            }
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
        .task {
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        HStack(spacing: 10) {
            quickActionButton(
                title: "Scan Card",
                icon: "camera.fill",
                destination: ScanImportView(viewModel: viewModel, entryPoint: .businessCard)
            )
            quickActionButton(
                title: "Quick Add",
                icon: "person.badge.plus",
                destination: QuickAddView(viewModel: viewModel)
            )
            quickActionButton(
                title: "Import",
                icon: "square.and.arrow.down",
                destination: PhoneContactImportView(viewModel: viewModel, launchConfiguration: launchConfiguration)
            )
        }
        .padding(.horizontal, 16)
    }

    private func quickActionButton<Destination: View>(
        title: String,
        icon: String,
        destination: Destination
    ) -> some View {
        NavigationLink { destination } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppTheme.accent)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Recent People

    private var recentContactEntries: [RecentEncounterSummary] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        var seen = Set<UUID>()
        return organizationViewModel.recentEncounterTimeline.filter { entry in
            let withinRange = entry.occurredAt.map { $0 >= cutoff } ?? false
            guard withinRange else { return false }
            return seen.insert(entry.contactID).inserted
        }
    }

    private var recentPeopleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Recent", subtitle: "Last 7 days")

            if recentContactEntries.isEmpty {
                recentEmptyState
            } else {
                recentPeopleList
            }
        }
    }

    private var recentPeopleList: some View {
        VStack(spacing: 0) {
            ForEach(Array(recentContactEntries.enumerated()), id: \.element.id) { index, entry in
                Group {
                    if let detail = organizationViewModel.personDetail(for: entry.contactID) {
                        NavigationLink {
                            PersonDetailView(detail: detail, organizationViewModel: organizationViewModel)
                        } label: {
                            personRowContent(entry)
                        }
                        .buttonStyle(.plain)
                    } else {
                        personRowContent(entry)
                    }
                }

                if index < recentContactEntries.count - 1 {
                    Divider()
                        .padding(.leading, 60)
                }
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func personRowContent(_ entry: RecentEncounterSummary) -> some View {
        HStack(spacing: 12) {
            initialsAvatar(name: entry.contactName)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.contactName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)

                let context = contextLine(for: entry)
                if !context.isEmpty {
                    Text(context)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            if let date = entry.occurredAt {
                Text(relativeLabel(for: date))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    private func contextLine(for entry: RecentEncounterSummary) -> String {
        [entry.eventName, entry.locationName]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    private func relativeLabel(for date: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: date, to: .now).day ?? 0
        switch days {
        case 0: return "Today"
        case 1: return "Yesterday"
        default: return "\(days)d ago"
        }
    }

    private func initialsAvatar(name: String) -> some View {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
        return Text(initials.isEmpty ? "?" : initials)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppTheme.accent)
            .frame(width: 36, height: 36)
            .background(AppTheme.accent.opacity(0.12), in: SwiftUI.Circle())
    }

    private var recentEmptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.quaternary)
            Text("No recent people")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            Text("Contacts from encounters in the past 7 days appear here.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String, subtitle: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .kerning(0.4)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
    }
}
