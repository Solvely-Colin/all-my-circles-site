import Foundation
import XCTest
@testable import AllMyCircles

@MainActor
final class EntitlementSnapshotTests: XCTestCase {
    func testContractFixtureDecodesProviderNeutralSnapshotFieldsAndRefreshMetadata() throws {
        let payload = """
        {
          "tier": "free",
          "source": "backendAuthenticated",
          "contactUsage": {
            "used": 20,
            "limit": 20,
            "remaining": 0
          },
          "featureGates": {
            "followUpReminders": false,
            "workspaceExport": false,
            "bulkOperations": false
          },
          "refresh": {
            "fetchedAt": "2026-03-11T22:00:00Z",
            "lastSuccessfulAt": "2026-03-11T21:58:00Z",
            "staleAfterSeconds": 900,
            "isStale": false
          },
          "attention": {
            "state": "ok",
            "code": null,
            "summary": null
          }
        }
        """

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let snapshot = try decoder.decode(ContractEntitlementSnapshot.self, from: Data(payload.utf8))

        XCTAssertEqual(snapshot.tier, .free)
        XCTAssertEqual(snapshot.source, .backendAuthenticated)
        XCTAssertEqual(snapshot.contactUsage.used, 20)
        XCTAssertEqual(snapshot.contactUsage.limit, 20)
        XCTAssertEqual(snapshot.contactUsage.remaining, 0)
        XCTAssertFalse(snapshot.featureGates.followUpReminders)
        XCTAssertFalse(snapshot.featureGates.workspaceExport)
        XCTAssertFalse(snapshot.featureGates.bulkOperations)
        XCTAssertEqual(snapshot.refresh.staleAfterSeconds, 900)
        XCTAssertFalse(snapshot.refresh.isStale)
        XCTAssertEqual(snapshot.attention.state, .ok)
        XCTAssertNil(snapshot.attention.code)
        XCTAssertNil(snapshot.attention.summary)
    }

    func testContractCodifiesStableAttentionAndFailureCodes() {
        XCTAssertEqual(
            ContractEntitlementAttentionCode.allCases.map(\.rawValue),
            [
                "entitlement.snapshot.stale",
                "entitlement.snapshot.unavailable",
                "entitlement.reconciliation.pending"
            ],
            "S01 must keep stale, unavailable, and reconciliation diagnostics stable across iOS and web surfaces."
        )
        XCTAssertEqual(
            ContractEntitlementFailureCode.allCases.map(\.rawValue),
            ["entitlement.contact_limit.exceeded"],
            "The free-tier blocking path must expose one durable over-limit failure code instead of an ad hoc validation error."
        )
    }

    func testEntitlementModelSourceDeclaresNormalizedSnapshotVocabulary() throws {
        let modelURL = repoURL("AllMyCircles/Features/Entitlements/Models/EntitlementSnapshot.swift")
        XCTAssertTrue(
            FileManager.default.fileExists(atPath: modelURL.path),
            "S01 needs a dedicated entitlement snapshot model source so iOS stops inferring plan state ad hoc."
        )

        guard FileManager.default.fileExists(atPath: modelURL.path) else { return }
        let source = try String(contentsOf: modelURL, encoding: .utf8)

        for token in [
            "enum EntitlementTier",
            "enum EntitlementSource",
            "struct ContactUsageSnapshot",
            "struct EntitlementFeatureGates",
            "struct EntitlementRefreshMetadata",
            "enum EntitlementAttentionCode"
        ] {
            XCTAssertTrue(
                source.contains(token),
                "Expected entitlement snapshot model source to contain '\(token)' so S01 has one normalized, provider-neutral contract."
            )
        }
    }

    func testBackendSchemaDeclaresEntitlementSnapshotStorageAndProjection() throws {
        let schema = try repoFile("backend/schema/sync-schema.sql")

        for token in [
            "entitlement_snapshots",
            "tier text",
            "source text",
            "contacts_used",
            "contact_limit",
            "feature_gates",
            "attention_code",
            "last_refreshed_at",
            "last_successful_refresh_at"
        ] {
            XCTAssertTrue(
                schema.contains(token),
                "Expected backend entitlement contract token '\(token)' in sync-schema.sql so mobile and web read from one backend-authenticated snapshot."
            )
        }
    }
}

private struct ContractEntitlementSnapshot: Decodable, Equatable {
    let tier: ContractEntitlementTier
    let source: ContractEntitlementSource
    let contactUsage: ContractContactUsage
    let featureGates: ContractFeatureGates
    let refresh: ContractRefreshMetadata
    let attention: ContractAttentionState
}

private enum ContractEntitlementTier: String, Decodable, Equatable {
    case free
    case paid
}

private enum ContractEntitlementSource: String, Decodable, Equatable {
    case backendAuthenticated
}

private struct ContractContactUsage: Decodable, Equatable {
    let used: Int
    let limit: Int
    let remaining: Int
}

private struct ContractFeatureGates: Decodable, Equatable {
    let followUpReminders: Bool
    let workspaceExport: Bool
    let bulkOperations: Bool
}

private struct ContractRefreshMetadata: Decodable, Equatable {
    let fetchedAt: Date
    let lastSuccessfulAt: Date?
    let staleAfterSeconds: Int
    let isStale: Bool
}

private struct ContractAttentionState: Decodable, Equatable {
    let state: ContractAttentionKind
    let code: ContractEntitlementAttentionCode?
    let summary: String?
}

private enum ContractAttentionKind: String, Decodable, Equatable {
    case ok
    case needsAttention
}

private enum ContractEntitlementAttentionCode: String, CaseIterable, Decodable, Equatable {
    case snapshotStale = "entitlement.snapshot.stale"
    case snapshotUnavailable = "entitlement.snapshot.unavailable"
    case reconciliationPending = "entitlement.reconciliation.pending"
}

private enum ContractEntitlementFailureCode: String, CaseIterable {
    case contactLimitExceeded = "entitlement.contact_limit.exceeded"
}

private func repoURL(_ relativePath: String, file: StaticString = #filePath) -> URL {
    let fileURL = URL(fileURLWithPath: String(describing: file))
    let repoRoot = fileURL
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    return repoRoot.appendingPathComponent(relativePath)
}

private func repoFile(_ relativePath: String, file: StaticString = #filePath) throws -> String {
    try String(contentsOf: repoURL(relativePath, file: file), encoding: .utf8)
}
