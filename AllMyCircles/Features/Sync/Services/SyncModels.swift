import Foundation

enum SyncEntityType: String, Codable, Equatable, CaseIterable {
    case contact
    case circle
    case event
    case encounter
    case sourceCapture
}

enum SyncPhase: String, Codable, Equatable, CaseIterable {
    case queued
    case assetUpload
    case recordUpload

    var label: String {
        switch self {
        case .queued: return "Queued"
        case .assetUpload: return "Asset upload"
        case .recordUpload: return "Record upload"
        }
    }
}

enum SyncRecordState: String, Codable, Equatable, CaseIterable {
    case pendingUpload
    case uploadingAssets
    case uploadingRecord
    case synced
    case needsAttention
}

struct SyncFailureSummary: Codable, Equatable {
    let phase: SyncPhase
    let code: String
    let message: String
    let failedAt: Date
}

struct SyncRecordMetadata: Codable, Equatable, Identifiable {
    var id: UUID { recordID }
    let recordID: UUID
    let entityType: SyncEntityType
    var remoteRecordID: String?
    var state: SyncRecordState
    var pendingAssetCount: Int
    var lastAttemptedAt: Date?
    var lastSyncedAt: Date?
    var retryCount: Int
    var lastFailure: SyncFailureSummary?
}

struct SyncAssetPayload: Equatable {
    let assetID: UUID
    let localReference: String
    let originalFilename: String
    let mimeType: String
}

struct SyncRecordPayload: Equatable {
    let recordID: UUID
    let entityType: SyncEntityType
    let displayName: String
    let metadata: SyncRecordMetadata
    let assetRemoteIDs: [String]
}

struct SyncQueueRecord: Equatable, Identifiable {
    var id: UUID { recordID }
    let recordID: UUID
    let entityType: SyncEntityType
    let pendingAssetCount: Int
    let metadata: SyncRecordMetadata
    let assetPayloads: [SyncAssetPayload]
    let payload: SyncRecordPayload
}

enum SyncRunPhase: Equatable {
    case idle
    case syncing
    case pausedOffline
    case needsAttention
}

struct SyncRunState: Equatable {
    var phase: SyncRunPhase = .idle
    var activeRecordID: UUID?
    var lastRunAt: Date?
}

struct AccountSession: Equatable {
    enum Status: Equatable {
        case signedOut
        case signedIn(email: String)
    }

    var status: Status
    var userID: String?
    var bearerToken: String?

    init(status: Status, userID: String? = nil, bearerToken: String? = nil) {
        self.status = status
        self.userID = userID
        self.bearerToken = bearerToken
    }
}

@MainActor
protocol AccountSessionClient: AnyObject {
    var session: AccountSession { get set }
}


@MainActor
protocol SyncBackendClient: AnyObject {
    var isNetworkReachable: Bool { get }
    func uploadAsset(_ asset: SyncAssetPayload, for metadata: SyncRecordMetadata) async -> SyncAssetUploadResult
    func upsertRecord(_ payload: SyncRecordPayload) async -> SyncRecordUpsertResult
}

enum SyncAssetUploadResult: Equatable {
    case success(remoteAssetID: String)
    case failure(code: String, message: String)
}

enum SyncRecordUpsertResult: Equatable {
    case success(remoteRecordID: String)
    case failure(code: String, message: String)
}

enum SyncBackendOperationKind: Equatable {
    case uploadAsset
    case upsertRecord
}

struct SyncBackendOperation: Equatable {
    let kind: SyncBackendOperationKind
    let recordID: UUID
}

@MainActor
final class SyncBackendClientFake: SyncBackendClient {
    var isNetworkReachable: Bool = true
    var assetUploadResults: [SyncAssetUploadResult] = []
    var recordUpsertResults: [SyncRecordUpsertResult] = []
    private(set) var operations: [SyncBackendOperation] = []

    func uploadAsset(_ asset: SyncAssetPayload, for metadata: SyncRecordMetadata) async -> SyncAssetUploadResult {
        operations.append(SyncBackendOperation(kind: .uploadAsset, recordID: metadata.recordID))
        if assetUploadResults.isEmpty {
            return .success(remoteAssetID: "asset-\(asset.assetID.uuidString.lowercased())")
        }
        return assetUploadResults.removeFirst()
    }

    func upsertRecord(_ payload: SyncRecordPayload) async -> SyncRecordUpsertResult {
        operations.append(SyncBackendOperation(kind: .upsertRecord, recordID: payload.recordID))
        if recordUpsertResults.isEmpty {
            return .success(remoteRecordID: "record-\(payload.recordID.uuidString.lowercased())")
        }
        return recordUpsertResults.removeFirst()
    }
}
