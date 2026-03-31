import SwiftUI

struct SyncStatusView: View {
    @Bindable var viewModel: SyncStatusViewModel

    var body: some View {
        List {
            Section {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.status.badgeText)
                            .font(.title3.weight(.semibold))
                            .accessibilityIdentifier("syncStatusBadge")
                        Text(viewModel.statusSummary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("syncSummaryLabel")
                    }
                    Spacer()
                    Text(viewModel.accountModeLabel)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("syncAccountModeLabel")
                }
                .padding(.vertical, 4)
            } header: {
                Text("Continuity")
            }
            .accessibilityIdentifier("syncStatusHeroCard")

            Section("Details") {
                detailRow(title: "Pending", value: viewModel.pendingCountLabel, identifier: "syncPendingCountLabel")
                detailRow(title: "Last synced", value: viewModel.lastSyncedLabel, identifier: "syncLastSyncedLabel")
                if let account = viewModel.status.accountLabel {
                    detailRow(title: "Connected account", value: account, identifier: "syncConnectedAccountLabel")
                }
            }

            if viewModel.shouldShowFailureDetails {
                Section("Failure") {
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
                .accessibilityIdentifier("syncAttentionCard")
            }

            Section {
                Button {
                    Task { await viewModel.retrySync() }
                } label: {
                    Label(viewModel.retryButtonTitle, systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .disabled(viewModel.isRetryDisabled)
                .accessibilityIdentifier("syncRetryButton")
            } header: {
                Text("Recovery")
            } footer: {
                Text(viewModel.retryFootnote)
            }
        }
        .navigationTitle("Sync")
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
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
        .padding(.vertical, 2)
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
