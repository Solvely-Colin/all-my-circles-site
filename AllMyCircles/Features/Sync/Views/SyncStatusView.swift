import SwiftUI

struct SyncStatusView: View {
    @Bindable var viewModel: SyncStatusViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
                statusHeroSection
                syncDetailsSection
                if viewModel.shouldShowFailureDetails {
                    failureDetailsSection
                }
                retrySection
            }
            .padding(BentoTheme.Spacing.large)
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Sync")
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var statusHeroSection: some View {
        BentoCard(tone: heroTone, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text(viewModel.status.badgeText)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier("syncStatusBadge")

                Text(viewModel.accountModeLabel)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .accessibilityIdentifier("syncAccountModeLabel")

                Text(viewModel.statusSummary)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("syncSummaryLabel")

                HStack(spacing: BentoTheme.Spacing.small) {
                    statusPill(title: viewModel.pendingCountLabel, tone: .active)
                    if viewModel.shouldShowFailureDetails {
                        statusPill(title: "Attention needed", tone: .danger)
                    } else {
                        statusPill(title: "Status healthy", tone: .success)
                    }
                }
            }
        }
    }

    private var syncDetailsSection: some View {
        BentoSection(title: "Sync details", eyebrow: "Current state") {
            detailRow(title: "Pending", value: viewModel.pendingCountLabel, identifier: "syncPendingCountLabel")
            detailRow(title: "Last synced", value: viewModel.lastSyncedLabel, identifier: "syncLastSyncedLabel")
            if let account = viewModel.status.accountLabel {
                detailRow(title: "Connected account", value: account, identifier: "syncConnectedAccountLabel")
            }
        }
    }

    private var failureDetailsSection: some View {
        BentoSection(title: "Attention needed", eyebrow: "Failure summary") {
            if let phase = viewModel.failurePhaseLabel {
                detailRow(title: "Failure phase", value: phase, identifier: "syncFailurePhaseLabel")
            }
            if let code = viewModel.failureCodeLabel {
                detailRow(title: "Failure code", value: code, identifier: "syncFailureCodeLabel")
            }
            if let summary = viewModel.failureSummary {
                BentoFieldSurface {
                    Text(summary)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("syncFailureSummaryLabel")
                }
            }
        }
    }

    private var retrySection: some View {
        BentoCard(tone: viewModel.isRetryDisabled ? .neutral : .active) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text("Retry")
                    .font(.headline)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)

                Button {
                    Task {
                        await viewModel.retrySync()
                    }
                } label: {
                    Label(viewModel.retryButtonTitle, systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(BentoTheme.Palette.support)
                .disabled(viewModel.isRetryDisabled)
                .accessibilityIdentifier("syncRetryButton")

                Text(viewModel.retryFootnote)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
            }
        }
    }

    private func detailRow(title: String, value: String, identifier: String) -> some View {
        BentoFieldSurface {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .foregroundStyle(BentoTheme.Palette.inkSecondary)
                Spacer()
                Text(value)
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier(identifier)
            }
        }
    }

    private var heroTone: BentoTheme.StatusTone {
        viewModel.shouldShowFailureDetails ? .danger : .active
    }

    private func statusPill(title: String, tone: BentoTheme.StatusTone) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tone.fill, in: Capsule())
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
