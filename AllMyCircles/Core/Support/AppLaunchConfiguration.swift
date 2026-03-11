import Foundation

struct AppLaunchConfiguration: Equatable {
    let resetPersistentStores: Bool
    let useFixtureCaptureData: Bool
    let uiTestMode: Bool
    let uiTestSeedScenario: String?

    static let preview = AppLaunchConfiguration(
        resetPersistentStores: true,
        useFixtureCaptureData: true,
        uiTestMode: true,
        uiTestSeedScenario: nil
    )

    static var current: AppLaunchConfiguration {
        let arguments = ProcessInfo.processInfo.arguments
        let seedIndex = arguments.firstIndex(of: "-AMCUITestSeedScenario")
        let seedScenario: String?
        if let seedIndex, arguments.indices.contains(seedIndex + 1) {
            seedScenario = arguments[seedIndex + 1]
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
