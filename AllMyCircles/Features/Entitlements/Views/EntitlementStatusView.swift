import SwiftUI

struct EntitlementStatusView: View {
    @Bindable var viewModel: EntitlementStatusViewModel
    var embedded: Bool = false
    var identifierPrefix: String = "entitlement"
    var showsDetailsCard: Bool = true
    var showsBlockedCreateCard: Bool = true

    var body: some View {
        if embedded {
            embeddedRow
        } else {
            List {
                Section {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.status.badgeText)
                                .font(.title3.weight(.semibold))
                                .accessibilityIdentifier(id("StatusBadge"))
                            Text(viewModel.status.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(viewModel.status.usageLabel)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                            .accessibilityIdentifier(id("UsageLabel"))
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Entitlement")
                }
                .accessibilityIdentifier(id("StatusHeroCard"))

                if showsDetailsCard {
                    Section("Details") {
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

                if showsBlockedCreateCard && viewModel.shouldShowBlockedCreateDetails {
                    Section("Blocked") {
                        if let code = viewModel.status.blockedCreateReasonCode {
                            detailRow(title: "Reason code", value: code, identifier: id("BlockedCodeLabel"))
                        }
                        if let message = viewModel.status.blockedCreateMessage {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityIdentifier(id("BlockedMessageLabel"))
                        }
                    }
                    .accessibilityIdentifier(id("BlockedCreateCard"))
                }

                if viewModel.shouldShowAttentionDetails {
                    Section("Attention") {
                        if let code = viewModel.status.attentionCode {
                            detailRow(title: "Attention code", value: code, identifier: id("AttentionCodeLabel"))
                        }
                        detailRow(title: "Last refreshed", value: viewModel.status.refreshLabel, identifier: id("LastRefreshLabel"))
                        if let summary = viewModel.status.attentionSummary {
                            Text(summary)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityIdentifier(id("AttentionSummaryLabel"))
                        }
                    }
                    .accessibilityIdentifier(id("AttentionCard"))
                }
            }
            .navigationTitle("Plan")
            .task {
                await viewModel.refresh()
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }

    private var embeddedRow: some View {
        HStack {
            Image(systemName: heroIcon)
                .foregroundStyle(heroColor)
            VStack(alignment: .leading, spacing: 1) {
                Text(viewModel.status.badgeText)
                    .font(.subheadline.weight(.semibold))
                    .accessibilityIdentifier(id("StatusBadge"))
                Text(viewModel.status.usageLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(id("UsageLabel"))
            }
            Spacer()
        }
        .accessibilityIdentifier(id("StatusHeroCard"))
    }

    private var heroColor: Color {
        switch viewModel.status.state {
        case .healthy: return AppTheme.accent
        case .blocked: return .orange
        case .needsAttention: return .red
        }
    }

    private var heroIcon: String {
        switch viewModel.status.state {
        case .healthy: return "checkmark.circle"
        case .blocked: return "exclamationmark.circle"
        case .needsAttention: return "xmark.circle"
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
