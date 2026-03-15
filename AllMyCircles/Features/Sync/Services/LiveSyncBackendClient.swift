import Foundation

struct HostedSyncRuntimeConfiguration: Equatable {
    let baseURL: URL
    let userID: String
    let bearerToken: String?

    init(baseURL: URL, userID: String, bearerToken: String?) {
        self.baseURL = baseURL
        self.userID = userID
        self.bearerToken = bearerToken
    }
}

@MainActor
final class LiveSyncBackendClient: SyncBackendClient {
    private let configuration: HostedSyncRuntimeConfiguration
    private let transport: LiveSyncTransporting
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        configuration: HostedSyncRuntimeConfiguration,
        transport: LiveSyncTransporting = URLSessionLiveSyncTransport(),
        encoder: JSONEncoder = LiveSyncBackendClient.makeEncoder(),
        decoder: JSONDecoder = LiveSyncBackendClient.makeDecoder()
    ) {
        self.configuration = configuration
        self.transport = transport
        self.encoder = encoder
        self.decoder = decoder
    }

    var isNetworkReachable: Bool { true }

    func uploadAsset(_ asset: SyncAssetPayload, for metadata: SyncRecordMetadata) async -> SyncAssetUploadResult {
        guard let token = normalizedBearerToken else {
            return .failure(code: "sync.live.auth.required", message: "Live continuity requires an authenticated hosted session")
        }

        let payload = HostedSourceCapturePayload(
            id: asset.assetID,
            userID: configuration.userID,
            contactID: metadata.recordID,
            captureKind: "manualQuickAdd",
            assetReference: asset.localReference,
            originalFilename: asset.originalFilename,
            mimeType: asset.mimeType,
            extractedText: "",
            confidenceScore: nil,
            remoteAssetID: "asset-\(asset.assetID.uuidString.lowercased())",
            storageBucket: nil,
            storageObjectKey: nil,
            storagePublicURL: nil,
            createdAt: Date()
        )

        do {
            let body = try encoder.encode(payload)
            let endpoint = HostedEndpoint(path: "/source_captures", method: "POST", queryItems: [URLQueryItem(name: "on_conflict", value: "id")])
            let response = try await transport.send(endpoint: endpoint, body: body, bearerToken: token, baseURL: configuration.baseURL)
            guard (200..<300).contains(response.statusCode) else {
                return Self.failureResult(from: response, fallbackCode: "sync.live.transport.http_\(response.statusCode)")
            }
            return .success(remoteAssetID: payload.remoteAssetID ?? "asset-\(asset.assetID.uuidString.lowercased())")
        } catch {
            return Self.failureResult(from: error)
        }
    }

    func upsertRecord(_ payload: SyncRecordPayload) async -> SyncRecordUpsertResult {
        guard let token = normalizedBearerToken else {
            return .failure(code: "sync.live.auth.required", message: "Live continuity requires an authenticated hosted session")
        }

        let contact = HostedContactPayload(
            id: payload.recordID,
            userID: configuration.userID,
            fullName: payload.displayName,
            givenName: "",
            familyName: "",
            organizationName: "",
            roleTitle: "",
            emailAddress: "",
            phoneNumber: "",
            linkedInURL: "",
            notes: "",
            interestTags: [],
            createdAt: payload.metadata.lastAttemptedAt ?? Date(),
            updatedAt: Date(),
            remoteRecordID: payload.metadata.remoteRecordID ?? "record-\(payload.recordID.uuidString.lowercased())",
            syncState: payload.metadata.state.rawValue,
            pendingAssetCount: payload.metadata.pendingAssetCount,
            lastAttemptedAt: payload.metadata.lastAttemptedAt,
            lastSyncedAt: payload.metadata.lastSyncedAt,
            retryCount: payload.metadata.retryCount,
            lastFailurePhase: payload.metadata.lastFailure?.phase.rawValue,
            lastFailureCode: payload.metadata.lastFailure?.code,
            lastFailureSummary: payload.metadata.lastFailure?.message
        )

        do {
            let body = try encoder.encode(contact)
            let endpoint = HostedEndpoint(path: "/contacts", method: "POST", queryItems: [URLQueryItem(name: "on_conflict", value: "id")])
            let response = try await transport.send(endpoint: endpoint, body: body, bearerToken: token, baseURL: configuration.baseURL)
            guard (200..<300).contains(response.statusCode) else {
                return Self.failureResult(from: response, fallbackCode: "sync.live.transport.http_\(response.statusCode)")
            }
            return .success(remoteRecordID: contact.remoteRecordID ?? "record-\(payload.recordID.uuidString.lowercased())")
        } catch {
            return Self.failureResult(from: error)
        }
    }

    private var normalizedBearerToken: String? {
        guard let bearerToken = configuration.bearerToken?.trimmingCharacters(in: .whitespacesAndNewlines), bearerToken.isEmpty == false else {
            return nil
        }
        return bearerToken
    }

    private static func failureResult(from error: Error) -> SyncRecordUpsertResult {
        if let liveError = error as? LiveSyncTransportError {
            return .failure(code: liveError.code, message: liveError.redactedSummary)
        }
        let nsError = error as NSError
        return .failure(code: "sync.live.transport.unexpected", message: nsError.localizedDescription)
    }

    private static func failureResult(from error: Error) -> SyncAssetUploadResult {
        if let liveError = error as? LiveSyncTransportError {
            return .failure(code: liveError.code, message: liveError.redactedSummary)
        }
        let nsError = error as NSError
        return .failure(code: "sync.live.transport.unexpected", message: nsError.localizedDescription)
    }

    private static func failureResult(from response: LiveSyncHTTPResponse, fallbackCode: String) -> SyncRecordUpsertResult {
        let summary = response.bodyString?.trimmingCharacters(in: .whitespacesAndNewlines)
        return .failure(code: fallbackCode, message: summary?.isEmpty == false ? summary! : "Hosted sync request failed")
    }

    private static func failureResult(from response: LiveSyncHTTPResponse, fallbackCode: String) -> SyncAssetUploadResult {
        let summary = response.bodyString?.trimmingCharacters(in: .whitespacesAndNewlines)
        return .failure(code: fallbackCode, message: summary?.isEmpty == false ? summary! : "Hosted sync request failed")
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

struct HostedEndpoint: Equatable {
    let path: String
    let method: String
    var queryItems: [URLQueryItem] = []
}

struct LiveSyncHTTPResponse: Equatable {
    let statusCode: Int
    let bodyData: Data?

    var bodyString: String? {
        guard let bodyData else { return nil }
        return String(data: bodyData, encoding: .utf8)
    }
}

enum LiveSyncTransportError: Error, Equatable {
    case invalidBaseURL
    case transportUnavailable
    case network(message: String)

    var code: String {
        switch self {
        case .invalidBaseURL:
            return "sync.live.config.invalid_base_url"
        case .transportUnavailable:
            return "sync.live.transport.unavailable"
        case .network:
            return "sync.live.transport.network"
        }
    }

    var redactedSummary: String {
        switch self {
        case .invalidBaseURL:
            return "Live sync base URL is invalid"
        case .transportUnavailable:
            return "Live sync transport is unavailable"
        case .network(let message):
            return message
        }
    }
}

@MainActor
protocol LiveSyncTransporting {
    func send(endpoint: HostedEndpoint, body: Data, bearerToken: String, baseURL: URL) async throws -> LiveSyncHTTPResponse
}

@MainActor
struct URLSessionLiveSyncTransport: LiveSyncTransporting {
    func send(endpoint: HostedEndpoint, body: Data, bearerToken: String, baseURL: URL) async throws -> LiveSyncHTTPResponse {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false) else {
            throw LiveSyncTransportError.invalidBaseURL
        }
        if endpoint.queryItems.isEmpty == false {
            components.queryItems = endpoint.queryItems
        }
        guard let url = components.url else {
            throw LiveSyncTransportError.invalidBaseURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        request.setValue("resolution=merge-duplicates", forHTTPHeaderField: "Prefer")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let httpResponse = response as? HTTPURLResponse
            return LiveSyncHTTPResponse(statusCode: httpResponse?.statusCode ?? 500, bodyData: data)
        } catch {
            throw LiveSyncTransportError.network(message: (error as NSError).localizedDescription)
        }
    }
}

private struct HostedContactPayload: Codable, Equatable {
    let id: UUID
    let userID: String
    let fullName: String
    let givenName: String
    let familyName: String
    let organizationName: String
    let roleTitle: String
    let emailAddress: String
    let phoneNumber: String
    let linkedInURL: String
    let notes: String
    let interestTags: [String]
    let createdAt: Date
    let updatedAt: Date
    let remoteRecordID: String?
    let syncState: String
    let pendingAssetCount: Int
    let lastAttemptedAt: Date?
    let lastSyncedAt: Date?
    let retryCount: Int
    let lastFailurePhase: String?
    let lastFailureCode: String?
    let lastFailureSummary: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case fullName = "full_name"
        case givenName = "given_name"
        case familyName = "family_name"
        case organizationName = "organization_name"
        case roleTitle = "role_title"
        case emailAddress = "email_address"
        case phoneNumber = "phone_number"
        case linkedInURL = "linkedin_url"
        case notes
        case interestTags = "interest_tags"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case remoteRecordID = "remote_record_id"
        case syncState = "sync_state"
        case pendingAssetCount = "pending_asset_count"
        case lastAttemptedAt = "last_attempted_at"
        case lastSyncedAt = "last_synced_at"
        case retryCount = "retry_count"
        case lastFailurePhase = "last_failure_phase"
        case lastFailureCode = "last_failure_code"
        case lastFailureSummary = "last_failure_summary"
    }
}

private struct HostedSourceCapturePayload: Codable, Equatable {
    let id: UUID
    let userID: String
    let contactID: UUID
    let captureKind: String
    let assetReference: String
    let originalFilename: String
    let mimeType: String
    let extractedText: String
    let confidenceScore: Double?
    let remoteAssetID: String?
    let storageBucket: String?
    let storageObjectKey: String?
    let storagePublicURL: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case contactID = "contact_id"
        case captureKind = "capture_kind"
        case assetReference = "asset_reference"
        case originalFilename = "original_filename"
        case mimeType = "mime_type"
        case extractedText = "extracted_text"
        case confidenceScore = "confidence_score"
        case remoteAssetID = "remote_asset_id"
        case storageBucket = "storage_bucket"
        case storageObjectKey = "storage_object_key"
        case storagePublicURL = "storage_public_url"
        case createdAt = "created_at"
    }
}
