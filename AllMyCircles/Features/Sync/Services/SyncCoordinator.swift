import Foundation
import Observation

@Observable
@MainActor
final class SyncCoordinator {
    private let store: RelationshipMemoryStore
    private let backend: SyncBackendClient

    private(set) var runState = SyncRunState()

    init(store: RelationshipMemoryStore, backend: SyncBackendClient) {
        self.store = store
        self.backend = backend
    }

    func enqueuePendingWork() async {
        await processPendingWork(allowOfflinePause: true)
    }

    func resumeIfPossible() async {
        await processPendingWork(allowOfflinePause: true)
    }

    func simulatePhase(_ phase: SyncRunPhase) {
        runState.phase = phase
        runState.lastRunAt = .now
    }

    private func processPendingWork(allowOfflinePause: Bool) async {
        guard backend.isNetworkReachable else {
            if allowOfflinePause {
                runState.phase = .pausedOffline
                runState.lastRunAt = .now
            }
            return
        }

        do {
            let queued = try store.pendingSyncRecords()
            guard queued.isEmpty == false else {
                runState.phase = .idle
                runState.lastRunAt = .now
                return
            }

            runState.phase = .syncing
            runState.lastRunAt = .now

            for record in queued {
                runState.activeRecordID = record.recordID

                if record.assetPayloads.isEmpty == false {
                    try store.markSyncPhase(recordID: record.recordID, entityType: record.entityType, state: .uploadingAssets, phase: .assetUpload, attemptedAt: .now)
                }

                var remoteAssetIDs: [String] = []
                for asset in record.assetPayloads {
                    let result = await backend.uploadAsset(asset, for: record.metadata)
                    switch result {
                    case .success(let remoteAssetID):
                        try store.recordUploadedAsset(recordID: record.recordID, assetID: asset.assetID, remoteAssetID: remoteAssetID)
                        remoteAssetIDs.append(remoteAssetID)
                    case .failure(let code, let message):
                        try store.recordSyncFailure(for: record.recordID, entityType: record.entityType, phase: .assetUpload, code: code, message: message, at: .now)
                        runState.phase = .needsAttention
                        runState.lastRunAt = .now
                        runState.activeRecordID = nil
                        return
                    }
                }

                try store.markSyncPhase(recordID: record.recordID, entityType: record.entityType, state: .uploadingRecord, phase: .recordUpload, attemptedAt: .now)
                let payload = try store.syncPayload(for: record.recordID, assetRemoteIDs: remoteAssetIDs)
                let result = await backend.upsertRecord(payload)
                switch result {
                case .success(let remoteRecordID):
                    try store.markSyncSuccess(for: record.recordID, entityType: record.entityType, remoteRecordID: remoteRecordID, syncedAt: .now)
                case .failure(let code, let message):
                    try store.recordSyncFailure(for: record.recordID, entityType: record.entityType, phase: .recordUpload, code: code, message: message, at: .now)
                    runState.phase = .needsAttention
                    runState.lastRunAt = .now
                    runState.activeRecordID = nil
                    return
                }
            }

            runState.phase = .idle
            runState.lastRunAt = .now
            runState.activeRecordID = nil
        } catch {
            runState.phase = .needsAttention
            runState.lastRunAt = .now
            runState.activeRecordID = nil
        }
    }
}
