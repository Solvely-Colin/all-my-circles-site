import Foundation
import SwiftData

@Model
final class Circle {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var name: String
    var emoji: String
    var notes: String
    var syncMetadataData: Data = Data()
    var smartRuleSeedMetadataData: Data

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        name: String,
        emoji: String = "",
        notes: String = "",
        syncMetadata: SyncRecordMetadata? = nil,
        smartRuleSeedMetadata: [String: Any] = [:]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.name = name
        self.emoji = emoji
        self.notes = notes
        self.syncMetadataData = Self.encodeSyncMetadata(syncMetadata)
        self.smartRuleSeedMetadataData = Self.encodeSmartRuleSeedMetadata(smartRuleSeedMetadata)
    }

    var syncMetadata: SyncRecordMetadata? {
        get { Self.decodeSyncMetadata(from: syncMetadataData) }
        set {
            syncMetadataData = Self.encodeSyncMetadata(newValue)
            updatedAt = .now
        }
    }

    var smartRuleSeedMetadata: [String: Any] {
        get { Self.decodeSmartRuleSeedMetadata(from: smartRuleSeedMetadataData) }
        set {
            smartRuleSeedMetadataData = Self.encodeSmartRuleSeedMetadata(newValue)
            updatedAt = .now
        }
    }

    func markUpdated() {
        updatedAt = .now
    }

    private static func encodeSmartRuleSeedMetadata(_ value: [String: Any]) -> Data {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]) else {
            return Data("{}".utf8)
        }
        return data
    }

    private static func decodeSmartRuleSeedMetadata(from data: Data) -> [String: Any] {
        guard let json = try? JSONSerialization.jsonObject(with: data),
              let dictionary = json as? [String: Any] else {
            return [:]
        }
        return dictionary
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
