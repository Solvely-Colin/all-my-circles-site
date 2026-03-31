import Foundation
@testable import AllMyCircles

@MainActor
final class TestSourceAssetStore: SourceAssetStoring {
    private(set) var persistedEntryPoints: [CaptureEntryPoint] = []

    func persistAsset(for entryPoint: CaptureEntryPoint, suggestedFilename: String?) throws -> PersistedSourceAsset {
        persistedEntryPoints.append(entryPoint)
        let filename = (suggestedFilename ?? entryPoint.rawValue) + ".txt"
        return PersistedSourceAsset(
            assetReference: "/tmp/\(filename)",
            originalFilename: filename,
            mimeType: "text/plain"
        )
    }

    func persistImageAsset(for entryPoint: CaptureEntryPoint, imageData: Data) throws -> PersistedSourceAsset {
        persistedEntryPoints.append(entryPoint)
        let filename = "\(entryPoint.rawValue)-test.jpg"
        return PersistedSourceAsset(
            assetReference: "/tmp/\(filename)",
            originalFilename: filename,
            mimeType: "image/jpeg"
        )
    }
}
