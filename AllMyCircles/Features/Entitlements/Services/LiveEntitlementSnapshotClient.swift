import Foundation

<<<<<<< HEAD
@MainActor
=======
>>>>>>> gsd/M003/S01
protocol EntitlementSnapshotClient {
    func fetchSnapshot() async throws -> EntitlementSnapshot
}

struct HostedEntitlementRuntimeConfiguration: Equatable {
    let baseURL: URL
    let userID: String
    let bearerToken: String?
    let endpointPath: String

    init(
        baseURL: URL,
        userID: String,
        bearerToken: String?,
        endpointPath: String = "/entitlement_snapshot_projection"
    ) {
        self.baseURL = baseURL
        self.userID = userID
        self.bearerToken = bearerToken
        self.endpointPath = endpointPath
    }
}

struct LiveEntitlementSnapshotClientError: Error, Equatable {
    let code: String
    let statusCode: Int
    let message: String
}

<<<<<<< HEAD
@MainActor
=======
>>>>>>> gsd/M003/S01
final class LiveEntitlementSnapshotClient: EntitlementSnapshotClient {
    private let configuration: HostedEntitlementRuntimeConfiguration
    private let session: URLSession
    private let decoder: JSONDecoder

    init(
        configuration: HostedEntitlementRuntimeConfiguration,
        session: URLSession = .shared,
        decoder: JSONDecoder = LiveEntitlementSnapshotClient.makeDecoder()
    ) {
        self.configuration = configuration
        self.session = session
        self.decoder = decoder
    }

    func fetchSnapshot() async throws -> EntitlementSnapshot {
        guard let request = makeRequest() else {
            throw LiveEntitlementSnapshotClientError(
                code: EntitlementAttentionCode.snapshotUnavailable.rawValue,
                statusCode: 503,
                message: "Hosted entitlement runtime is missing required configuration."
            )
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LiveEntitlementSnapshotClientError(
                code: EntitlementAttentionCode.snapshotUnavailable.rawValue,
                statusCode: 503,
                message: (error as NSError).localizedDescription
            )
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LiveEntitlementSnapshotClientError(
                code: EntitlementAttentionCode.snapshotUnavailable.rawValue,
                statusCode: 503,
                message: "Hosted entitlement runtime did not return an HTTP response."
            )
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw LiveEntitlementSnapshotClientError(
                code: EntitlementAttentionCode.snapshotUnavailable.rawValue,
                statusCode: httpResponse.statusCode,
                message: Self.httpFailureMessage(from: data, statusCode: httpResponse.statusCode)
            )
        }

        do {
            if let rows = try? decoder.decode([HostedEntitlementSnapshotRow].self, from: data),
               let firstRow = rows.first {
                return try firstRow.snapshot()
            }

            let row = try decoder.decode(HostedEntitlementSnapshotRow.self, from: data)
            return try row.snapshot()
        } catch let error as LiveEntitlementSnapshotClientError {
            throw error
        } catch {
            throw LiveEntitlementSnapshotClientError(
                code: "entitlement.snapshot.invalid_payload",
                statusCode: 502,
                message: "Hosted entitlement payload could not be decoded into the normalized snapshot contract."
            )
        }
    }

    private func makeRequest() -> URLRequest? {
        guard var components = URLComponents(url: configuration.baseURL.appendingPathComponent(trimmedEndpointPath), resolvingAgainstBaseURL: false) else {
            return nil
        }
        components.queryItems = [
            URLQueryItem(name: "select", value: "tier,source,contacts_used,contact_limit,feature_gates,attention_state,attention_code,attention_summary,last_refreshed_at,last_successful_refresh_at,stale_after_seconds,is_stale"),
            URLQueryItem(name: "user_id", value: "eq.\(configuration.userID)"),
            URLQueryItem(name: "limit", value: "1")
        ]
        guard let url = components.url else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(configuration.userID, forHTTPHeaderField: "x-amc-user-id")
        request.setValue("no-store", forHTTPHeaderField: "Cache-Control")
        if let bearerToken = normalizedBearerToken {
            request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private var trimmedEndpointPath: String {
        let trimmed = configuration.endpointPath.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "entitlement_snapshot_projection" }
        return trimmed.hasPrefix("/") ? String(trimmed.dropFirst()) : trimmed
    }

    private var normalizedBearerToken: String? {
        guard let token = configuration.bearerToken?.trimmingCharacters(in: .whitespacesAndNewlines), token.isEmpty == false else {
            return nil
        }
        return token
    }

    private static func httpFailureMessage(from data: Data, statusCode: Int) -> String {
        guard let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines), text.isEmpty == false else {
            return "Hosted entitlement request failed with status \(statusCode)."
        }
        return text
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

private struct HostedEntitlementSnapshotRow: Decodable, Equatable {
    let tier: EntitlementTier
    let source: String
    let contactsUsed: Int
    let contactLimit: Int?
    let featureGates: EntitlementFeatureGates
    let attentionState: EntitlementAttentionStateKind
    let attentionCode: EntitlementAttentionCode?
    let attentionSummary: String?
    let lastRefreshedAt: Date
    let lastSuccessfulRefreshAt: Date?
    let staleAfterSeconds: Int
    let isStale: Bool

    enum CodingKeys: String, CodingKey {
        case tier
        case source
        case contactsUsed = "contacts_used"
        case contactLimit = "contact_limit"
        case featureGates = "feature_gates"
        case attentionState = "attention_state"
        case attentionCode = "attention_code"
        case attentionSummary = "attention_summary"
        case lastRefreshedAt = "last_refreshed_at"
        case lastSuccessfulRefreshAt = "last_successful_refresh_at"
        case staleAfterSeconds = "stale_after_seconds"
        case isStale = "is_stale"
    }

    func snapshot() throws -> EntitlementSnapshot {
        let remaining: Int?
        if let contactLimit {
            remaining = max(contactLimit - contactsUsed, 0)
        } else {
            remaining = nil
        }

        return try EntitlementSnapshot(
            tier: tier,
            source: EntitlementSource(providerNeutralValue: source),
            contactUsage: ContactUsageSnapshot(used: contactsUsed, limit: contactLimit, remaining: remaining),
            featureGates: featureGates,
            refresh: EntitlementRefreshMetadata(
                fetchedAt: lastRefreshedAt,
                lastSuccessfulAt: lastSuccessfulRefreshAt,
                staleAfterSeconds: staleAfterSeconds,
                isStale: isStale
            ),
            attention: EntitlementAttentionState(
                state: attentionState,
                code: attentionCode,
                summary: attentionSummary
            )
        )
    }
}
