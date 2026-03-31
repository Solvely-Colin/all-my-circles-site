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

struct SyncCircleMembershipPayload: Codable, Equatable, Identifiable {
    var id: UUID { circleID }
    let circleID: UUID
    let circleName: String
    let circleEmoji: String
    let notes: String
    let smartRuleSeedSummary: String?

    init(
        circleID: UUID,
        circleName: String,
        circleEmoji: String = "",
        notes: String = "",
        smartRuleSeedSummary: String? = nil
    ) {
        self.circleID = circleID
        self.circleName = circleName
        self.circleEmoji = circleEmoji
        self.notes = notes
        self.smartRuleSeedSummary = smartRuleSeedSummary
    }
}

struct SyncEncounterContextPayload: Codable, Equatable, Identifiable {
    var id: UUID { encounterID }
    let encounterID: UUID
    let occurredAt: Date?
    let eventID: UUID?
    let eventName: String
    let linkedEventName: String?
    let locationName: String
    let notes: String
    let interestTags: [String]

    init(
        encounterID: UUID,
        occurredAt: Date? = nil,
        eventID: UUID? = nil,
        eventName: String,
        linkedEventName: String? = nil,
        locationName: String = "",
        notes: String = "",
        interestTags: [String] = []
    ) {
        self.encounterID = encounterID
        self.occurredAt = occurredAt
        self.eventID = eventID
        self.eventName = eventName
        self.linkedEventName = linkedEventName
        self.locationName = locationName
        self.notes = notes
        self.interestTags = interestTags
    }
}

struct SyncSourceCaptureReferencePayload: Codable, Equatable, Identifiable {
    var id: UUID { sourceCaptureID }
    let sourceCaptureID: UUID
    let captureKind: String
    let assetReference: String
    let originalFilename: String
    let remoteAssetID: String?
    let createdAt: Date

    init(
        sourceCaptureID: UUID,
        captureKind: String,
        assetReference: String = "",
        originalFilename: String = "",
        remoteAssetID: String? = nil,
        createdAt: Date = .now
    ) {
        self.sourceCaptureID = sourceCaptureID
        self.captureKind = captureKind
        self.assetReference = assetReference
        self.originalFilename = originalFilename
        self.remoteAssetID = remoteAssetID
        self.createdAt = createdAt
    }
}

struct SyncRecordPayload: Equatable {
    let recordID: UUID
    let entityType: SyncEntityType
    let displayName: String
    let givenName: String
    let familyName: String
    let organizationName: String
    let roleTitle: String
    let emailAddress: String
    let phoneNumber: String
    let linkedInURL: String
    let notes: String
    let interestTags: [String]
    let circleMemberships: [SyncCircleMembershipPayload]
    let encounterContext: [SyncEncounterContextPayload]
    let sourceCaptureReferences: [SyncSourceCaptureReferencePayload]
    let createdAt: Date
    let updatedAt: Date
    let metadata: SyncRecordMetadata
    let assetRemoteIDs: [String]

    init(
        recordID: UUID,
        entityType: SyncEntityType,
        displayName: String,
        givenName: String = "",
        familyName: String = "",
        organizationName: String = "",
        roleTitle: String = "",
        emailAddress: String = "",
        phoneNumber: String = "",
        linkedInURL: String = "",
        notes: String = "",
        interestTags: [String] = [],
        circleMemberships: [SyncCircleMembershipPayload] = [],
        encounterContext: [SyncEncounterContextPayload] = [],
        sourceCaptureReferences: [SyncSourceCaptureReferencePayload] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now,
        metadata: SyncRecordMetadata,
        assetRemoteIDs: [String]
    ) {
        self.recordID = recordID
        self.entityType = entityType
        self.displayName = displayName
        self.givenName = givenName
        self.familyName = familyName
        self.organizationName = organizationName
        self.roleTitle = roleTitle
        self.emailAddress = emailAddress
        self.phoneNumber = phoneNumber
        self.linkedInURL = linkedInURL
        self.notes = notes
        self.interestTags = interestTags
        self.circleMemberships = circleMemberships
        self.encounterContext = encounterContext
        self.sourceCaptureReferences = sourceCaptureReferences
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.metadata = metadata
        self.assetRemoteIDs = assetRemoteIDs
    }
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
