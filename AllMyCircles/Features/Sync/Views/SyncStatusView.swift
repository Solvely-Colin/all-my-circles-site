import SwiftUI

struct SyncStatusView: View {
    @Bindable var viewModel: SyncStatusViewModel

    var body: some View {
        List {
            statusHeroSection
            syncDetailsSection
            if viewModel.shouldShowFailureDetails {
                failureDetailsSection
            }
            retrySection
        }
        .navigationTitle("Sync")
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var statusHeroSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                Text(viewModel.status.badgeText)
                    .font(.title2.weight(.semibold))
                    .accessibilityIdentifier("syncStatusBadge")

                Text(viewModel.accountModeLabel)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("syncAccountModeLabel")

                Text(viewModel.statusSummary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("syncSummaryLabel")
            }
            .padding(.vertical, 8)
        } header: {
            Text("Account")
        }
    }

    private var syncDetailsSection: some View {
        Section("Sync details") {
            detailRow(title: "Pending", value: viewModel.pendingCountLabel, identifier: "syncPendingCountLabel")
            detailRow(title: "Last synced", value: viewModel.lastSyncedLabel, identifier: "syncLastSyncedLabel")
            if let account = viewModel.status.accountLabel {
                detailRow(title: "Connected account", value: account, identifier: "syncConnectedAccountLabel")
            }
        }
    }

    private var failureDetailsSection: some View {
        Section("Attention needed") {
            if let phase = viewModel.failurePhaseLabel {
                detailRow(title: "Failure phase", value: phase, identifier: "syncFailurePhaseLabel")
            }
            if let code = viewModel.failureCodeLabel {
                detailRow(title: "Failure code", value: code, identifier: "syncFailureCodeLabel")
            }
            if let summary = viewModel.failureSummary {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("syncFailureSummaryLabel")
            }
        }
    }

    private var retrySection: some View {
        Section {
            Button {
                Task {
                    await viewModel.retrySync()
                }
            } label: {
                Label(viewModel.retryButtonTitle, systemImage: "arrow.clockwise")
            }
            .disabled(viewModel.isRetryDisabled)
            .accessibilityIdentifier("syncRetryButton")
        } footer: {
            Text(viewModel.retryFootnote)
        }
    }

    private func detailRow(title: String, value: String, identifier: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier(identifier)
        }
    }
}

#Preview {
    let store = try! RelationshipMemoryStore(inMemory: true)
    let session = AuthSessionClient(session: AccountSession(status: .signedOut))
    let coordinator = SyncCoordinator(store: store, backend: SyncBackendClientFake())
    let viewModel = SyncStatusViewModel(session: session, store: store, coordinator: coordinator)

    return NavigationStack {
        SyncStatusView(viewModel: viewModel)
    }
}
