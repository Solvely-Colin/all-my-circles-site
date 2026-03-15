import SwiftUI

struct SyncStatusView: View {
    @Bindable var viewModel: SyncStatusViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                statusHeroSection
                syncDetailsSection
                if viewModel.shouldShowFailureDetails {
                    failureDetailsSection
                }
                retrySection
            }
            .padding(20)
        }
        .navigationTitle("Sync")
        .background(BentoTheme.canvas)
        .bentoScreenBackground()
        .tint(BentoTheme.accent)
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var statusHeroSection: some View {
        BentoCard(tone: heroTone, prominence: 24) {
            BentoSectionHeader(
                eyebrow: "Continuity",
                title: viewModel.status.badgeText,
                detail: "Account-backed continuity stays visible without hiding local-first operation or failure context."
            )

            HStack(spacing: 10) {
                BentoPill(text: viewModel.accountModeLabel, tone: .support)
                BentoPill(text: viewModel.pendingCountLabel, tone: heroTone == .danger ? .warning : .accent)
            }

            Text(viewModel.statusSummary)
                .font(.subheadline)
                .foregroundStyle(BentoTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("syncSummaryLabel")

            HStack(alignment: .firstTextBaseline) {
                Text(viewModel.status.badgeText)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                    .accessibilityIdentifier("syncStatusBadge")
                Spacer()
                Text(viewModel.accountModeLabel)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("syncAccountModeLabel")
            }
        }
        .accessibilityIdentifier("syncStatusHeroCard")
    }

    private var syncDetailsSection: some View {
        BentoCard(tone: .neutral) {
            BentoSectionHeader(
                eyebrow: "Details",
                title: "Sync details",
                detail: "Operational state stays inspectable without opening logs or backend dashboards."
            )
            detailRow(title: "Pending", value: viewModel.pendingCountLabel, identifier: "syncPendingCountLabel")
            detailRow(title: "Last synced", value: viewModel.lastSyncedLabel, identifier: "syncLastSyncedLabel")
            if let account = viewModel.status.accountLabel {
                detailRow(title: "Connected account", value: account, identifier: "syncConnectedAccountLabel")
            }
        }
    }

    private var failureDetailsSection: some View {
        BentoCard(tone: .danger) {
            BentoSectionHeader(
                eyebrow: "Attention needed",
                title: "Failure details stay explicit",
                detail: "The app should explain what stalled and what to do next instead of silently retrying forever."
            )
            if let phase = viewModel.failurePhaseLabel {
                detailRow(title: "Failure phase", value: phase, identifier: "syncFailurePhaseLabel")
            }
            if let code = viewModel.failureCodeLabel {
                detailRow(title: "Failure code", value: code, identifier: "syncFailureCodeLabel")
            }
            if let summary = viewModel.failureSummary {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("syncFailureSummaryLabel")
            }
        }
        .accessibilityIdentifier("syncAttentionCard")
    }

    private var retrySection: some View {
        BentoCard(tone: .accent) {
            BentoSectionHeader(
                eyebrow: "Recovery",
                title: viewModel.retryButtonTitle,
                detail: viewModel.retryFootnote
            )

            Button {
                Task {
                    await viewModel.retrySync()
                }
            } label: {
                HStack {
                    Label(viewModel.retryButtonTitle, systemImage: "arrow.clockwise")
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(BentoPrimaryButtonStyle())
            .disabled(viewModel.isRetryDisabled)
            .accessibilityIdentifier("syncRetryButton")
        }
    }

    private var heroTone: BentoTone {
        if viewModel.shouldShowFailureDetails {
            return .danger
        }
        if viewModel.pendingCountLabel == "0 pending" {
            return .accent
        }
        return .support
    }

    private func detailRow(title: String, value: String, identifier: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(BentoTheme.secondaryText)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(BentoTheme.primaryText)
                .accessibilityIdentifier(identifier)
        }
        .padding(.vertical, 4)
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
