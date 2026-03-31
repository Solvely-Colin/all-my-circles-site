import Foundation

struct PersistedSourceAsset: Equatable, Sendable {
    let assetReference: String
    let originalFilename: String
    let mimeType: String
}

@MainActor
protocol SourceAssetStoring: AnyObject {
    func persistAsset(for entryPoint: CaptureEntryPoint, suggestedFilename: String?) throws -> PersistedSourceAsset
    func persistImageAsset(for entryPoint: CaptureEntryPoint, imageData: Data) throws -> PersistedSourceAsset
}

final class SourceAssetStore: SourceAssetStoring {
    private let baseDirectory: URL
    private let fileManager: FileManager

    init(
        baseDirectory: URL? = nil,
        fileManager: FileManager = .default
    ) {
        let resolvedDirectory = baseDirectory ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("AllMyCircles")
            .appendingPathComponent("CaptureAssets", isDirectory: true)
        self.baseDirectory = resolvedDirectory
        self.fileManager = fileManager
    }

    func persistAsset(for entryPoint: CaptureEntryPoint, suggestedFilename: String? = nil) throws -> PersistedSourceAsset {
        let filename = normalizedFilename(for: entryPoint, suggestedFilename: suggestedFilename)
        try fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        let destination = baseDirectory.appendingPathComponent(filename)

        if !fileManager.fileExists(atPath: destination.path) {
            let placeholder = Data("capture:\(entryPoint.rawValue)".utf8)
            fileManager.createFile(atPath: destination.path, contents: placeholder)
        }

        return PersistedSourceAsset(
            assetReference: destination.path,
            originalFilename: filename,
            mimeType: "text/plain"
        )
    }

    func persistImageAsset(for entryPoint: CaptureEntryPoint, imageData: Data) throws -> PersistedSourceAsset {
        let filename = "\(entryPoint.rawValue)-\(UUID().uuidString).jpg"
        try fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        let destination = baseDirectory.appendingPathComponent(filename)
        try imageData.write(to: destination)

        return PersistedSourceAsset(
            assetReference: destination.path,
            originalFilename: filename,
            mimeType: "image/jpeg"
        )
    }

    private func normalizedFilename(for entryPoint: CaptureEntryPoint, suggestedFilename: String?) -> String {
        let baseName = suggestedFilename?.trimmingCharacters(in: .whitespacesAndNewlines)
        let sanitized = (baseName?.isEmpty == false ? baseName! : "\(entryPoint.rawValue)-\(UUID().uuidString).txt")
            .replacingOccurrences(of: "/", with: "-")
        return sanitized.hasSuffix(".txt") ? sanitized : sanitized + ".txt"
    }
}
