import Foundation
import Observation

struct EntitlementStatusSnapshot: Equatable {
    enum State: Equatable {
        case healthy
        case blocked
        case needsAttention
    }

    var state: State
    var badgeText: String
    var summary: String
    var accountLabel: String
    var authorityLabel: String
    var usageLabel: String
    var refreshLabel: String
    var lastSuccessfulRefreshLabel: String?
    var attentionCode: String?
    var attentionSummary: String?
    var blockedCreateReasonCode: String?
    var blockedCreateMessage: String?
}

private struct EntitlementStatusLoadFailure: Equatable {
    let code: String
    let message: String
}

@Observable
@MainActor
final class EntitlementStatusViewModel {
    private let session: AccountSessionClient
    private let store: RelationshipMemoryStore
    private let client: EntitlementSnapshotClient?

    private(set) var status = EntitlementStatusSnapshot(
        state: .healthy,
        badgeText: "Free • 0 / 20 contacts",
        summary: "The free plan is active for local-first relationship memory.",
        accountLabel: "Not connected",
        authorityLabel: "Backend authenticated",
        usageLabel: "0 of 20 contacts used",
        refreshLabel: "Last refreshed not yet available",
        lastSuccessfulRefreshLabel: nil,
        attentionCode: nil,
        attentionSummary: nil,
        blockedCreateReasonCode: nil,
        blockedCreateMessage: nil
    )

    init(
        session: AccountSessionClient,
        store: RelationshipMemoryStore,
        client: EntitlementSnapshotClient? = nil
    ) {
        self.session = session
        self.store = store
        self.client = client

        if let snapshot = try? store.fetchEntitlementSnapshot() {
            status = makeStatus(snapshot: snapshot, loadFailure: nil)
        }
    }

    var shouldShowAttentionDetails: Bool {
        status.attentionCode != nil || status.attentionSummary != nil
    }

    var shouldShowBlockedCreateDetails: Bool {
        status.blockedCreateReasonCode != nil || status.blockedCreateMessage != nil
    }

    func refresh() async {
        let loadFailure = await refreshHostedSnapshotIfNeeded()

        do {
            let snapshot = try store.fetchEntitlementSnapshot()
            status = makeStatus(snapshot: snapshot, loadFailure: loadFailure)
        } catch {
            let fallback = EntitlementSnapshot.defaultFreeTier(usedContacts: 0)
            status = makeStatus(
                snapshot: fallback,
                loadFailure: loadFailure ?? EntitlementStatusLoadFailure(
                    code: "entitlement.snapshot.load_failed",
                    message: String(describing: error)
                )
            )
        }
    }

    private func refreshHostedSnapshotIfNeeded() async -> EntitlementStatusLoadFailure? {
        guard let client,
              case .signedIn = session.session.status else {
            return nil
        }

        do {
            let snapshot = try await client.fetchSnapshot()
            store.setEntitlementSnapshot(snapshot)
            return nil
        } catch let error as LiveEntitlementSnapshotClientError {
            return EntitlementStatusLoadFailure(code: error.code, message: error.message)
        } catch {
            return EntitlementStatusLoadFailure(
                code: EntitlementAttentionCode.snapshotUnavailable.rawValue,
                message: (error as NSError).localizedDescription
            )
        }
    }

    private func makeStatus(
        snapshot: EntitlementSnapshot,
        loadFailure: EntitlementStatusLoadFailure?
    ) -> EntitlementStatusSnapshot {
        let projection = snapshot.projectionSummary
        let attentionCode = loadFailure?.code ?? projection.attentionCode
        let attentionSummary = loadFailure?.message ?? projection.attentionSummary

        let state: EntitlementStatusSnapshot.State
        if attentionCode != nil || attentionSummary != nil {
            state = .needsAttention
        } else if projection.isContactCreationBlocked {
            state = .blocked
        } else {
            state = .healthy
        }

        return EntitlementStatusSnapshot(
            state: state,
            badgeText: badgeText(for: snapshot),
            summary: summary(for: snapshot, projection: projection, loadFailure: loadFailure),
            accountLabel: accountModeLabel,
            authorityLabel: authorityLabel(for: snapshot.source),
            usageLabel: projection.contactUsageSummary.usageLabel,
            refreshLabel: refreshLabel(for: snapshot.refresh.fetchedAt),
            lastSuccessfulRefreshLabel: lastSuccessfulRefreshLabel(for: snapshot.refresh.lastSuccessfulAt),
            attentionCode: attentionCode,
            attentionSummary: attentionSummary,
            blockedCreateReasonCode: projection.blockedCreateReasonCode,
            blockedCreateMessage: projection.blockedCreateMessage
        )
    }

    private var accountModeLabel: String {
        switch session.session.status {
        case .signedOut:
            return "Not connected"
        case .signedIn(let email):
            return email
        }
    }

    private func badgeText(for snapshot: EntitlementSnapshot) -> String {
        switch snapshot.tier {
        case .free:
            if let limit = snapshot.contactUsage.limit {
                return "Free • \(snapshot.contactUsage.used) / \(limit) contacts"
            }
            return "Free • \(snapshot.contactUsage.used) contacts"
        case .paid:
            return "Paid • Unlimited contacts"
        }
    }

    private func summary(
        for snapshot: EntitlementSnapshot,
        projection: EntitlementProjectionSummary,
        loadFailure: EntitlementStatusLoadFailure?
    ) -> String {
        if let loadFailure {
            return "Backend entitlement truth needs attention: \(loadFailure.code). Existing people data stays readable while diagnostics remain visible."
        }

        if projection.isContactCreationBlocked {
            return "People, circles, recall, and saved detail stay available even though new finalized contacts are blocked right now."
        }

        if snapshot.attention.state == .needsAttention {
            return "Backend-authenticated plan status needs attention, but the current people workspace remains available while diagnostics stay visible."
        }

        switch snapshot.tier {
        case .free:
            return "The free tier stays explicit so you can see usage before create is blocked."
        case .paid:
            return "Paid expansion is active across iOS surfaces with backend-authenticated plan truth."
        }
    }

    private func authorityLabel(for source: EntitlementSource) -> String {
        switch source {
        case .backendAuthenticated:
            return "Backend authenticated"
        }
    }

    private func refreshLabel(for date: Date) -> String {
        "Last refreshed \(Self.dateFormatter.string(from: date))"
    }

    private func lastSuccessfulRefreshLabel(for date: Date?) -> String? {
        guard let date else { return nil }
        return "Last successful refresh \(Self.dateFormatter.string(from: date))"
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
