import Foundation

enum EntitlementTier: String, Codable, Equatable {
    case free
    case paid
}

enum EntitlementSource: String, Codable, Equatable {
    case backendAuthenticated

    init(providerNeutralValue: String) throws {
        switch providerNeutralValue {
        case Self.backendAuthenticated.rawValue, "backend_authenticated":
            self = .backendAuthenticated
        default:
            throw EntitlementSnapshotDecodingError.unsupportedSource(providerNeutralValue)
        }
    }
}

struct ContactUsageSnapshot: Codable, Equatable {
    let used: Int
    let limit: Int?
    let remaining: Int?

    var isAtLimit: Bool {
        guard let limit else { return false }
        return used >= limit
    }

    func projecting(usedCount: Int) -> ContactUsageSnapshot {
        let normalizedUsed = max(usedCount, 0)
        let remaining = limit.map { max($0 - normalizedUsed, 0) }
        return ContactUsageSnapshot(used: normalizedUsed, limit: limit, remaining: remaining)
    }
}

struct ContactUsageSummary: Equatable {
    let used: Int
    let limit: Int?
    let remaining: Int?
    let isAtLimit: Bool
    let usageLabel: String

    init(snapshot: ContactUsageSnapshot) {
        used = snapshot.used
        limit = snapshot.limit
        remaining = snapshot.remaining
        isAtLimit = snapshot.isAtLimit
        if let limit {
            usageLabel = "\(snapshot.used) of \(limit) contacts used"
        } else {
            usageLabel = "\(snapshot.used) contacts used"
        }
    }
}

struct EntitlementFeatureGates: Codable, Equatable {
    let followUpReminders: Bool
    let workspaceExport: Bool
    let bulkOperations: Bool
}

struct EntitlementRefreshMetadata: Codable, Equatable {
    let fetchedAt: Date
    let lastSuccessfulAt: Date?
    let staleAfterSeconds: Int
    let isStale: Bool

    func staleAgeSeconds(relativeTo referenceDate: Date = Date()) -> Int {
        max(Int(referenceDate.timeIntervalSince(fetchedAt)), 0)
    }
}

enum EntitlementAttentionStateKind: String, Codable, Equatable {
    case ok
    case needsAttention
}

enum EntitlementAttentionCode: String, Codable, CaseIterable, Equatable {
    case snapshotStale = "entitlement.snapshot.stale"
    case snapshotUnavailable = "entitlement.snapshot.unavailable"
    case reconciliationPending = "entitlement.reconciliation.pending"
}

enum EntitlementFailureCode: String, Codable, CaseIterable, Equatable {
    case contactLimitExceeded = "entitlement.contact_limit.exceeded"
}

struct EntitlementAttentionState: Codable, Equatable {
    let state: EntitlementAttentionStateKind
    let code: EntitlementAttentionCode?
    let summary: String?
}

struct EntitlementProjectionSummary: Equatable {
    let tier: EntitlementTier
    let source: EntitlementSource
    let contactUsageSummary: ContactUsageSummary
    let blockedCreateReasonCode: String?
    let blockedCreateMessage: String?
    let upgradeMessage: String?
    let attentionCode: String?
    let attentionSummary: String?
    let isContactCreationBlocked: Bool
}

struct EntitlementSnapshot: Codable, Equatable {
    static let defaultFreeContactLimit = 20
    static let defaultRefreshWindowSeconds = 900

    let tier: EntitlementTier
    let source: EntitlementSource
    let contactUsage: ContactUsageSnapshot
    let featureGates: EntitlementFeatureGates
    let refresh: EntitlementRefreshMetadata
    let attention: EntitlementAttentionState

    var isContactCreationBlocked: Bool {
        switch tier {
        case .paid:
            return false
        case .free:
            return contactUsage.isAtLimit
        }
    }

    var blockedCreationFailureCode: EntitlementFailureCode? {
        isContactCreationBlocked ? .contactLimitExceeded : nil
    }

    var blockedCreateReasonCode: String? {
        blockedCreationFailureCode?.rawValue
    }

    var blockedCreateMessage: String? {
        guard isContactCreationBlocked else { return nil }
        if let limit = contactUsage.limit {
            return "Free plan includes up to \(limit) finalized contacts. You already have \(contactUsage.used). Upgrade to keep adding people while your existing network stays available."
        }
        return "Your current entitlement does not allow creating more finalized contacts. Upgrade to keep adding people while your existing network stays available."
    }

    var upgradeMessage: String? {
        guard isContactCreationBlocked else { return nil }
        return "Upgrade to add more contacts."
    }

    var usageSummary: ContactUsageSummary {
        ContactUsageSummary(snapshot: contactUsage)
    }

    var projectionSummary: EntitlementProjectionSummary {
        EntitlementProjectionSummary(
            tier: tier,
            source: source,
            contactUsageSummary: usageSummary,
            blockedCreateReasonCode: blockedCreateReasonCode,
            blockedCreateMessage: blockedCreateMessage,
            upgradeMessage: upgradeMessage,
            attentionCode: attention.code?.rawValue,
            attentionSummary: attention.summary,
            isContactCreationBlocked: isContactCreationBlocked
        )
    }

    init(
        tier: EntitlementTier,
        source: EntitlementSource,
        contactUsage: ContactUsageSnapshot,
        featureGates: EntitlementFeatureGates,
        refresh: EntitlementRefreshMetadata,
        attention: EntitlementAttentionState
    ) {
        self.tier = tier
        self.source = source
        self.contactUsage = contactUsage
        self.featureGates = featureGates
        self.refresh = refresh
        self.attention = Self.normalizedAttention(attention, refresh: refresh)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(RawSnapshot.self)
        try self.init(rawValue: rawValue)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(
            RawSnapshot(
                tier: tier,
                source: source.rawValue,
                contactUsage: contactUsage,
                featureGates: featureGates,
                refresh: refresh,
                attention: attention
            )
        )
    }

    func projectingContactUsage(usedCount: Int) -> EntitlementSnapshot {
        EntitlementSnapshot(
            tier: tier,
            source: source,
            contactUsage: contactUsage.projecting(usedCount: usedCount),
            featureGates: featureGates,
            refresh: refresh,
            attention: attention
        )
    }

    static func defaultFreeTier(
        usedContacts: Int,
        referenceDate: Date = .now,
        isStale: Bool = false,
        lastSuccessfulAt: Date? = nil,
        attentionSummary: String? = nil
    ) -> EntitlementSnapshot {
        EntitlementSnapshot(
            tier: .free,
            source: .backendAuthenticated,
            contactUsage: ContactUsageSnapshot(
                used: max(usedContacts, 0),
                limit: defaultFreeContactLimit,
                remaining: max(defaultFreeContactLimit - max(usedContacts, 0), 0)
            ),
            featureGates: EntitlementFeatureGates(
                followUpReminders: false,
                workspaceExport: false,
                bulkOperations: false
            ),
            refresh: EntitlementRefreshMetadata(
                fetchedAt: referenceDate,
                lastSuccessfulAt: lastSuccessfulAt,
                staleAfterSeconds: defaultRefreshWindowSeconds,
                isStale: isStale
            ),
            attention: EntitlementAttentionState(
                state: isStale ? .needsAttention : .ok,
                code: isStale ? .snapshotStale : nil,
                summary: isStale ? (attentionSummary ?? "The backend-authenticated entitlement snapshot is stale.") : attentionSummary
            )
        )
    }

    private init(rawValue: RawSnapshot) throws {
        self.init(
            tier: rawValue.tier,
            source: try EntitlementSource(providerNeutralValue: rawValue.source),
            contactUsage: rawValue.contactUsage,
            featureGates: rawValue.featureGates,
            refresh: rawValue.refresh,
            attention: rawValue.attention
        )
    }

    private static func normalizedAttention(
        _ attention: EntitlementAttentionState,
        refresh: EntitlementRefreshMetadata
    ) -> EntitlementAttentionState {
        guard refresh.isStale else { return attention }
        if attention.code == .snapshotStale {
            return attention
        }

        return EntitlementAttentionState(
            state: .needsAttention,
            code: .snapshotStale,
            summary: attention.summary ?? "The backend-authenticated entitlement snapshot is stale."
        )
    }

    private struct RawSnapshot: Codable, Equatable {
        let tier: EntitlementTier
        let source: String
        let contactUsage: ContactUsageSnapshot
        let featureGates: EntitlementFeatureGates
        let refresh: EntitlementRefreshMetadata
        let attention: EntitlementAttentionState
    }
}

enum EntitlementSnapshotDecodingError: Error, Equatable {
    case unsupportedSource(String)
}
