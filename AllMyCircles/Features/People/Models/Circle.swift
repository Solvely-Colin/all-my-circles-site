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
    var smartRuleSeedMetadataData: Data

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        name: String,
        emoji: String = "",
        notes: String = "",
        smartRuleSeedMetadata: [String: Any] = [:]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.name = name
        self.emoji = emoji
        self.notes = notes
        self.smartRuleSeedMetadataData = Self.encodeSmartRuleSeedMetadata(smartRuleSeedMetadata)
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
}
