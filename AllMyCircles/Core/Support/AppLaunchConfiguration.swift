import Foundation

struct AppLaunchConfiguration: Equatable {
    enum UITestSeedScenario: String, Equatable {
        case circlesAndHistory
        case contextualRecall
        case ambiguousMatchReview
        case syncLocalOnly
        case syncHealthy
        case syncNeedsAttention
    }

    enum SyncRuntimeMode: String, Equatable {
        case fake
        case live
    }

    let resetPersistentStores: Bool
    let useFixtureCaptureData: Bool
    let uiTestMode: Bool
    let uiTestSeedScenario: UITestSeedScenario?
    let syncRuntimeMode: SyncRuntimeMode
    let hostedSyncBaseURL: String?
    let hostedSyncUserID: String?
    let hostedSyncBearerToken: String?

    static let preview = AppLaunchConfiguration(
        resetPersistentStores: true,
        useFixtureCaptureData: true,
        uiTestMode: true,
        uiTestSeedScenario: nil,
        syncRuntimeMode: .fake,
        hostedSyncBaseURL: nil,
        hostedSyncUserID: nil,
        hostedSyncBearerToken: nil
    )

    static var current: AppLaunchConfiguration {
        let processInfo = ProcessInfo.processInfo
        let arguments = processInfo.arguments
        let environment = processInfo.environment
        let seedIndex = arguments.firstIndex(of: "-AMCUITestSeedScenario")
        let seedScenario: UITestSeedScenario?
        if let seedIndex, arguments.indices.contains(seedIndex + 1) {
            seedScenario = UITestSeedScenario(rawValue: arguments[seedIndex + 1])
        } else {
            seedScenario = nil
        }

        let runtimeValue = environment["AMC_SYNC_RUNTIME"]?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let syncRuntimeMode = SyncRuntimeMode(rawValue: runtimeValue ?? "") ?? .fake

        return AppLaunchConfiguration(
            resetPersistentStores: arguments.contains("-AMCResetPersistentStores"),
            useFixtureCaptureData: arguments.contains("-AMCUseFixtureCaptureData"),
            uiTestMode: arguments.contains("-AMCUITestMode"),
            uiTestSeedScenario: seedScenario,
            syncRuntimeMode: syncRuntimeMode,
            hostedSyncBaseURL: environment["AMC_HOSTED_SYNC_BASE_URL"],
            hostedSyncUserID: environment["AMC_HOSTED_SYNC_USER_ID"],
            hostedSyncBearerToken: environment["AMC_HOSTED_SYNC_BEARER_TOKEN"]
        )
    }
}

