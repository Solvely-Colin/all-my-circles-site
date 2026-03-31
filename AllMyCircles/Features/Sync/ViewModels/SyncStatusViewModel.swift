import Foundation
import Observation

struct SyncStatusSnapshot: Equatable {
    enum State: Equatable {
        case localOnly
        case syncing
        case healthy
        case needsAttention
    }

    var state: State
    var badgeText: String
    var pendingCount: Int
    var accountLabel: String?
    var lastSuccessfulSyncAt: Date?
    var lastFailureCode: String?
    var lastFailurePhaseLabel: String?
    var lastAttemptedAt: Date?
    var retryCount: Int
}

@Observable
@MainActor
final class SyncStatusViewModel {
    private let session: AccountSessionClient
    private let store: RelationshipMemoryStore
    private let coordinator: SyncCoordinator

    private(set) var status = SyncStatusSnapshot(
        state: .localOnly,
        badgeText: "Local only",
        pendingCount: 0,
        accountLabel: nil,
        lastSuccessfulSyncAt: nil,
        lastFailureCode: nil,
        lastFailurePhaseLabel: nil,
        lastAttemptedAt: nil,
        retryCount: 0
    )

    init(session: AccountSessionClient, store: RelationshipMemoryStore, coordinator: SyncCoordinator) {
        self.session = session
        self.store = store
        self.coordinator = coordinator
    }

    var accountModeLabel: String {
        switch session.session.status {
        case .signedOut:
            return "Not connected"
        case .signedIn(let email):
            return email
        }
    }

    var statusSummary: String {
        switch status.state {
        case .localOnly:
            return status.pendingCount > 0
                ? "Your finalized contacts stay safely on this iPhone until you connect an account and sync them."
                : "You can keep capturing locally without creating an account."
        case .syncing:
            return "Sync is currently running. Keep the app open to finish uploading pending relationship records."
        case .healthy:
            return "Your finalized contacts are backed up to your connected account and ready for the web companion."
        case .needsAttention:
            return "Local data is still on this iPhone. Retry sync after addressing the last failure."
        }
    }

    var pendingCountLabel: String {
        status.pendingCount == 1 ? "1 pending" : "\(status.pendingCount) pending"
    }

    var lastSyncedLabel: String {
        guard let date = status.lastSuccessfulSyncAt else {
            return status.state == .localOnly ? "Local only" : "Not yet synced"
        }
        return "Last synced \(Self.lastSyncedFormatter.string(from: date))"
    }

    var failurePhaseLabel: String? {
        status.lastFailurePhaseLabel
    }

    var failureCodeLabel: String? {
        status.lastFailureCode
    }

    var failureSummary: String? {
        guard status.state == .needsAttention else { return nil }
        var parts: [String] = []
        if let phase = status.lastFailurePhaseLabel {
            parts.append("Phase: \(phase)")
        }
        if let code = status.lastFailureCode {
            parts.append("Code: \(code)")
        }
        if status.retryCount > 0 {
            parts.append("Retries: \(status.retryCount)")
        }
        if let attemptedAt = status.lastAttemptedAt {
            parts.append("Last attempt: \(Self.lastSyncedFormatter.string(from: attemptedAt))")
        }
        if status.pendingCount > 0 {
            parts.append("Pending items: \(status.pendingCount)")
        }
        return parts.isEmpty ? nil : parts.joined(separator: " • ")
    }

    var shouldShowFailureDetails: Bool {
        status.state == .needsAttention
    }

    var retryButtonTitle: String {
        status.state == .needsAttention ? "Retry sync" : "Check sync now"
    }

    var isRetryDisabled: Bool {
        coordinator.runState.phase == .syncing
    }

    var retryFootnote: String {
        switch status.state {
        case .localOnly:
            return "Connect an account later when you want backup and web companion continuity."
        case .syncing:
            return "Sync is already in progress."
        case .healthy:
            return "Run another sync to confirm the latest local changes are uploaded."
        case .needsAttention:
            return "Retry keeps local data intact and only re-attempts pending uploads."
        }
    }

    func refresh() async {
        do {
            let pending = try store.pendingSyncRecords()
            let failures = try store.failedSyncRecords()
            let latestSuccess = try store.latestSuccessfulSyncAt()
            let latestFailureRecord = failures.sorted {
                ($0.metadata.lastAttemptedAt ?? .distantPast) > ($1.metadata.lastAttemptedAt ?? .distantPast)
            }.first
            let latestFailure = latestFailureRecord?.metadata.lastFailure

            let accountLabel: String?
            switch session.session.status {
            case .signedOut:
                accountLabel = nil
            case .signedIn(let email):
                accountLabel = email
            }

            let state: SyncStatusSnapshot.State
            let badgeText: String
            if failures.isEmpty == false {
                state = .needsAttention
                badgeText = "Needs attention"
            } else if coordinator.runState.phase == .syncing {
                state = .syncing
                badgeText = "Syncing"
            } else if case .signedIn = session.session.status, latestSuccess != nil, pending.isEmpty {
                state = .healthy
                badgeText = "Up to date"
            } else {
                state = .localOnly
                badgeText = "Local only"
            }

            status = SyncStatusSnapshot(
                state: state,
                badgeText: badgeText,
                pendingCount: pending.count,
                accountLabel: accountLabel,
                lastSuccessfulSyncAt: latestSuccess,
                lastFailureCode: latestFailure?.code,
                lastFailurePhaseLabel: latestFailure?.phase.label,
                lastAttemptedAt: latestFailureRecord?.metadata.lastAttemptedAt,
                retryCount: latestFailureRecord?.metadata.retryCount ?? 0
            )
        } catch {
            status = SyncStatusSnapshot(
                state: .needsAttention,
                badgeText: "Needs attention",
                pendingCount: 0,
                accountLabel: nil,
                lastSuccessfulSyncAt: nil,
                lastFailureCode: "sync.status.load_failed",
                lastFailurePhaseLabel: nil,
                lastAttemptedAt: Date(),
                retryCount: 0
            )
        }
    }

    func retrySync() async {
        await coordinator.resumeIfPossible()
        await refresh()
    }

    private static let lastSyncedFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
