import XCTest

enum UITestSeedScenario: String {
    case none
    case circlesAndHistory
    case contextualRecall
    case ambiguousMatchReview
    case syncLocalOnly
    case syncHealthy
    case syncNeedsAttention
    case entitlementFreeAtLimit
    case entitlementPaid
    case entitlementStale
}

@MainActor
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
