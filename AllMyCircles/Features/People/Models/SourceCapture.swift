import Foundation
import SwiftData

@Model
final class SourceCapture {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var captureKindRawValue: String
    var assetReference: String
    var originalFilename: String
    var mimeType: String
    var extractedText: String
    var confidenceScore: Double?
    var remoteAssetID: String?
    var contact: Contact?

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        captureKind: SourceCaptureKind,
        assetReference: String = "",
        originalFilename: String = "",
        mimeType: String = "",
        extractedText: String = "",
        confidenceScore: Double? = nil,
        remoteAssetID: String? = nil,
        contact: Contact? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.captureKindRawValue = captureKind.rawValue
        self.assetReference = assetReference
        self.originalFilename = originalFilename
        self.mimeType = mimeType
        self.extractedText = extractedText
        self.confidenceScore = confidenceScore
        self.remoteAssetID = remoteAssetID
        self.contact = contact
    }

    var captureKind: SourceCaptureKind {
        get { SourceCaptureKind(rawValue: captureKindRawValue) ?? .manualQuickAdd }
        set { captureKindRawValue = newValue.rawValue }
    }
}
