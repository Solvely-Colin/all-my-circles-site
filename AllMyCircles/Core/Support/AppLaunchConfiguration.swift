import Foundation

struct AppLaunchConfiguration: Equatable {
    let resetPersistentStores: Bool
    let useFixtureCaptureData: Bool
    let uiTestMode: Bool

    static let preview = AppLaunchConfiguration(
        resetPersistentStores: true,
        useFixtureCaptureData: true,
        uiTestMode: true
    )

    static var current: AppLaunchConfiguration {
        let arguments = ProcessInfo.processInfo.arguments
        return AppLaunchConfiguration(
            resetPersistentStores: arguments.contains("-AMCResetPersistentStores"),
            useFixtureCaptureData: arguments.contains("-AMCUseFixtureCaptureData"),
            uiTestMode: arguments.contains("-AMCUITestMode")
        )
    }
}
