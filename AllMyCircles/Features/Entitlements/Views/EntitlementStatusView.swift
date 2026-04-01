import SwiftUI

struct EntitlementStatusView: View {
    @Bindable var viewModel: EntitlementStatusViewModel
    var embedded: Bool = false
    var identifierPrefix: String = "entitlement"
    var showsDetailsCard: Bool = true
    var showsBlockedCreateCard: Bool = true

    var body: some View {
        if embedded {
            content
        } else {
            ScrollView {
                content
                    .padding(20)
            }
            .navigationTitle("Plan")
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
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            statusHeroSection
            if showsDetailsCard {
                statusDetailsSection
            }
            if showsBlockedCreateCard && viewModel.shouldShowBlockedCreateDetails {
                blockedCreateSection
            }
            if viewModel.shouldShowAttentionDetails {
                attentionSection
            }
        }
        .padding(embedded ? 0 : 0)
    }

    private var statusHeroSection: some View {
        BentoCard(tone: heroTone, prominence: 24) {
            BentoSectionHeader(
                eyebrow: "Entitlement",
                title: viewModel.status.badgeText,
                detail: viewModel.status.summary
            )

            HStack(spacing: 10) {
                BentoPill(text: viewModel.status.accountLabel, tone: .support)
                BentoPill(text: viewModel.status.authorityLabel, tone: heroTone)
            }

            HStack(alignment: .firstTextBaseline) {
                Text(viewModel.status.badgeText)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                    .accessibilityIdentifier(id("StatusBadge"))
                Spacer()
                Text(viewModel.status.usageLabel)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BentoTheme.secondaryText)
                    .multilineTextAlignment(.trailing)
                    .accessibilityIdentifier(id("UsageLabel"))
            }
        }
        .accessibilityIdentifier(id("StatusHeroCard"))
    }

    private var statusDetailsSection: some View {
        BentoCard(tone: .neutral) {
            BentoSectionHeader(
                eyebrow: "Details",
                title: "Plan diagnostics",
                detail: "Plan truth, usage, and refresh recency stay inspectable without opening provider dashboards."
            )

            detailRow(title: "Account", value: viewModel.status.accountLabel, identifier: id("AccountLabel"))
            detailRow(title: "Authority", value: viewModel.status.authorityLabel, identifier: id("AuthorityLabel"))
            detailRow(title: "Usage", value: viewModel.status.usageLabel, identifier: id("UsageDetailsLabel"))
            detailRow(title: "Refresh", value: viewModel.status.refreshLabel, identifier: id("LastRefreshLabel"))
            if let lastSuccessfulRefreshLabel = viewModel.status.lastSuccessfulRefreshLabel {
                detailRow(
                    title: "Last success",
                    value: lastSuccessfulRefreshLabel,
                    identifier: id("LastSuccessfulRefreshLabel")
                )
            }
        }
    }

    private var blockedCreateSection: some View {
        BentoCard(tone: .warning) {
            BentoSectionHeader(
                eyebrow: "Blocked create",
                title: "New finalized contacts are blocked",
                detail: "The app explains the free-tier limit while leaving existing people, circles, and recall surfaces usable."
            )

            if let code = viewModel.status.blockedCreateReasonCode {
                detailRow(title: "Reason code", value: code, identifier: id("BlockedCodeLabel"))
            }

            if let message = viewModel.status.blockedCreateMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier(id("BlockedMessageLabel"))
            }
        }
        .accessibilityIdentifier(id("BlockedCreateCard"))
    }

    private var attentionSection: some View {
        BentoCard(tone: .danger) {
            BentoSectionHeader(
                eyebrow: "Attention needed",
                title: "Entitlement diagnostics stay explicit",
                detail: "Stale, unavailable, or reconciliation-pending backend truth remains visible with stable codes and timestamps."
            )

            if let code = viewModel.status.attentionCode {
                detailRow(title: "Attention code", value: code, identifier: id("AttentionCodeLabel"))
            }
            detailRow(title: "Last refreshed", value: viewModel.status.refreshLabel, identifier: id("LastRefreshLabel"))

            if let summary = viewModel.status.attentionSummary {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(BentoTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier(id("AttentionSummaryLabel"))
            }
        }
        .accessibilityIdentifier(id("AttentionCard"))
    }

    private var heroTone: BentoTone {
        switch viewModel.status.state {
        case .healthy:
            return .accent
        case .blocked:
            return .warning
        case .needsAttention:
            return .danger
        }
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

    private func id(_ suffix: String) -> String {
        "\(identifierPrefix)\(suffix)"
    }
}

#Preview {
    let store = try! RelationshipMemoryStore(inMemory: true)
    store.setEntitlementSnapshot(
        EntitlementSnapshot.defaultFreeTier(
            usedContacts: 20,
            referenceDate: Date(timeIntervalSince1970: 1_701_950_000),
            isStale: true,
            lastSuccessfulAt: Date(timeIntervalSince1970: 1_701_949_000)
        )
    )
    let session = AuthSessionClient(session: AccountSession(status: .signedIn(email: "morgan@example.com")))
    let viewModel = EntitlementStatusViewModel(session: session, store: store)

    return NavigationStack {
        EntitlementStatusView(viewModel: viewModel)
    }
}
