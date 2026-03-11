import Foundation

struct AppLaunchConfiguration: Equatable {
    enum UITestSeedScenario: String, Equatable {
        case circlesAndHistory
        case contextualRecall
        case syncLocalOnly
        case syncHealthy
        case syncNeedsAttention
    }

    let resetPersistentStores: Bool
    let useFixtureCaptureData: Bool
    let uiTestMode: Bool
    let uiTestSeedScenario: UITestSeedScenario?

    static let preview = AppLaunchConfiguration(
        resetPersistentStores: true,
        useFixtureCaptureData: true,
        uiTestMode: true,
        uiTestSeedScenario: nil
    )

    static var current: AppLaunchConfiguration {
        let arguments = ProcessInfo.processInfo.arguments
        let seedIndex = arguments.firstIndex(of: "-AMCUITestSeedScenario")
        let seedScenario: UITestSeedScenario?
        if let seedIndex, arguments.indices.contains(seedIndex + 1) {
            seedScenario = UITestSeedScenario(rawValue: arguments[seedIndex + 1])
        } else {
            seedScenario = nil
        }

        return AppLaunchConfiguration(
            resetPersistentStores: arguments.contains("-AMCResetPersistentStores"),
            useFixtureCaptureData: arguments.contains("-AMCUseFixtureCaptureData"),
            uiTestMode: arguments.contains("-AMCUITestMode"),
            uiTestSeedScenario: seedScenario
        )
    }
}
