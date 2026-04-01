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
}
