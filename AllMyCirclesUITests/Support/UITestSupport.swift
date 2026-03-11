import XCTest

enum UITestSeedScenario: String {
    case none
    case circlesAndHistory
}

enum UITestSupport {
    static func makeApp(
        resetPersistentStores: Bool = true,
        seedScenario: UITestSeedScenario = .none
    ) -> XCUIApplication {
        let app = XCUIApplication()
        if resetPersistentStores {
            app.launchArguments.append("-AMCResetPersistentStores")
        }
        app.launchArguments += [
            "-AMCUseFixtureCaptureData",
            "-AMCUITestMode",
            "-AMCUITestSeedScenario", seedScenario.rawValue
        ]
        return app
    }
}
