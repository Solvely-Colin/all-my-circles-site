import XCTest

enum UITestSupport {
    static func makeApp(resetPersistentStores: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        if resetPersistentStores {
            app.launchArguments.append("-AMCResetPersistentStores")
        }
        app.launchArguments += [
            "-AMCUseFixtureCaptureData",
            "-AMCUITestMode"
        ]
        return app
    }
}
