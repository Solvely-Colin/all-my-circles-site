import Foundation
import SwiftData

@Model
final class Event {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var name: String
    var venueName: String
    var notes: String
    var syncMetadataData: Data = Data()

    @Relationship(deleteRule: .nullify, inverse: \Encounter.eventRecord)
    var encounters: [Encounter]

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        name: String,
        venueName: String = "",
        notes: String = "",
        syncMetadata: SyncRecordMetadata? = nil,
        encounters: [Encounter] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.name = name
        self.venueName = venueName
        self.notes = notes
        self.syncMetadataData = Self.encodeSyncMetadata(syncMetadata)
        self.encounters = encounters
    }

    var syncMetadata: SyncRecordMetadata? {
        get { Self.decodeSyncMetadata(from: syncMetadataData) }
        set {
            syncMetadataData = Self.encodeSyncMetadata(newValue)
            updatedAt = .now
        }
    }

    func markUpdated() {
        updatedAt = .now
    }

    private static func encodeSyncMetadata(_ value: SyncRecordMetadata?) -> Data {
        guard let value else { return Data() }
        return (try? JSONEncoder().encode(value)) ?? Data()
    }

    private static func decodeSyncMetadata(from data: Data) -> SyncRecordMetadata? {
        guard data.isEmpty == false else { return nil }
        return try? JSONDecoder().decode(SyncRecordMetadata.self, from: data)
    }
}
