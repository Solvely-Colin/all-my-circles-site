import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: CaptureFlowViewModel
    @Bindable var organizationViewModel: PeopleOrganizationViewModel
    let launchConfiguration: AppLaunchConfiguration

    @State private var searchText = ""

    var body: some View {
        List {
            let timeline = filteredTimeline
            if timeline.isEmpty {
                Section {
                    if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        emptyState
                    } else {
                        noResultsRow
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            } else {
                ForEach(timeline) { entry in
                    encounterRow(entry)
                }
            }
        }
        .navigationTitle("Home")
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search encounters"
        )
        .task {
            try? organizationViewModel.refresh()
        }
        .refreshable {
            try? organizationViewModel.refresh()
        }
    }

    // MARK: - Filtered data

    private var filteredTimeline: [RecentEncounterSummary] {
        let all = organizationViewModel.recentEncounterTimeline
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return all }
        let lower = q.lowercased()
        return all.filter {
            $0.contactName.lowercased().contains(lower)
                || $0.locationName.lowercased().contains(lower)
                || $0.eventName.lowercased().contains(lower)
                || $0.noteSnippet.lowercased().contains(lower)
        }
    }

    // MARK: - Empty states

    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.badge.plus")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(AppTheme.accent)

            VStack(spacing: 6) {
                Text("No encounters yet")
                    .font(.title3.bold())
                Text("Start tracking connections by scanning a business card or adding someone manually.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            NavigationLink {
                CaptureHomeView(viewModel: viewModel, launchConfiguration: launchConfiguration)
            } label: {
                Label("Scan your first business card", systemImage: "camera")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }

    private var noResultsRow: some View {
        VStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("No encounters match \"\(searchText)\"")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Encounter row

    @ViewBuilder
    private func encounterRow(_ entry: RecentEncounterSummary) -> some View {
        if let detail = organizationViewModel.personDetail(for: entry.contactID) {
            NavigationLink {
                PersonDetailView(detail: detail, organizationViewModel: organizationViewModel)
            } label: {
                encounterRowLabel(entry)
            }
        } else {
            encounterRowLabel(entry)
        }
    }

    private func encounterRowLabel(_ entry: RecentEncounterSummary) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.contactName)
                .font(.body.weight(.semibold))

            let contextParts: [String] = [
                entry.eventName.isEmpty ? nil : entry.eventName,
                entry.locationName.isEmpty ? nil : entry.locationName,
                entry.occurredAt.map { $0.formatted(date: .abbreviated, time: .omitted) }
            ].compactMap { $0 }

            if !contextParts.isEmpty {
                Text(contextParts.joined(separator: " • "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if !entry.noteSnippet.isEmpty {
                Text(entry.noteSnippet)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }
}
