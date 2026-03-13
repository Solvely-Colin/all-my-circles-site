import SwiftUI

struct SyncStatusView: View {
    @Bindable var viewModel: SyncStatusViewModel

    var body: some View {
        ScrollView {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.xLarge) {
=======
            VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
            VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
            VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
=======
            VStack(alignment: .leading, spacing: 18) {
>>>>>>> gsd/M002/S04
                statusHeroSection
                syncDetailsSection
                if viewModel.shouldShowFailureDetails {
                    failureDetailsSection
                }
                retrySection
            }
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
            .padding(BentoTheme.Spacing.large)
=======
            .padding(20)
>>>>>>> gsd/M002/S04
=======
            .padding(20)
>>>>>>> gsd/M002/S04
=======
            .padding(20)
>>>>>>> gsd/M002/S04
=======
            .padding(20)
>>>>>>> gsd/M002/S04
        }
        .background(BentoTheme.Palette.canvas.ignoresSafeArea())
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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        BentoCard(tone: heroTone, emphasis: true) {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
                Text(viewModel.status.badgeText)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
                    .accessibilityIdentifier("syncStatusBadge")
                Spacer()
                Text(viewModel.accountModeLabel)
                    .font(.subheadline.weight(.medium))
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("syncAccountModeLabel")
>>>>>>> gsd/M002/S04
=======
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("syncAccountModeLabel")
>>>>>>> gsd/M002/S04
=======
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("syncAccountModeLabel")
>>>>>>> gsd/M002/S04
=======
                    .foregroundStyle(BentoTheme.secondaryText)
                    .accessibilityIdentifier("syncAccountModeLabel")
>>>>>>> gsd/M002/S04
            }
        }
        .accessibilityIdentifier("syncStatusHeroCard")
    }

    private var syncDetailsSection: some View {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        BentoSection(title: "Sync details", eyebrow: "Current state") {
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
        BentoCard(tone: .neutral) {
            BentoSectionHeader(
                eyebrow: "Details",
                title: "Sync details",
                detail: "Operational state stays inspectable without opening logs or backend dashboards."
            )
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
            detailRow(title: "Pending", value: viewModel.pendingCountLabel, identifier: "syncPendingCountLabel")
            detailRow(title: "Last synced", value: viewModel.lastSyncedLabel, identifier: "syncLastSyncedLabel")
            if let account = viewModel.status.accountLabel {
                detailRow(title: "Connected account", value: account, identifier: "syncConnectedAccountLabel")
            }
        }
    }

    private var failureDetailsSection: some View {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        BentoSection(title: "Attention needed", eyebrow: "Failure summary") {
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
        BentoCard(tone: .danger) {
            BentoSectionHeader(
                eyebrow: "Attention needed",
                title: "Failure details stay explicit",
                detail: "The app should explain what stalled and what to do next instead of silently retrying forever."
            )
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
            if let phase = viewModel.failurePhaseLabel {
                detailRow(title: "Failure phase", value: phase, identifier: "syncFailurePhaseLabel")
            }
            if let code = viewModel.failureCodeLabel {
                detailRow(title: "Failure code", value: code, identifier: "syncFailureCodeLabel")
            }
            if let summary = viewModel.failureSummary {
<<<<<<< HEAD
                BentoFieldSurface {
                    Text(summary)
                        .font(.footnote)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("syncFailureSummaryLabel")
                }
=======
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("syncFailureSummaryLabel")
>>>>>>> gsd/M002/S04
            }
        }
        .accessibilityIdentifier("syncAttentionCard")
    }

    private var retrySection: some View {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
<<<<<<< HEAD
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
=======
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(BentoTheme.secondaryText)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(BentoTheme.primaryText)
                .accessibilityIdentifier(identifier)
>>>>>>> gsd/M002/S04
        }
        .padding(.vertical, 4)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
