import Foundation
import XCTest
@testable import AllMyCircles

enum TestSupport {
    static func makeLaunchConfiguration(
        resetPersistentStores: Bool = true,
        useFixtureCaptureData: Bool = true,
        uiTestMode: Bool = false
    ) -> AppLaunchConfiguration {
        AppLaunchConfiguration(
            resetPersistentStores: resetPersistentStores,
            useFixtureCaptureData: useFixtureCaptureData,
            uiTestMode: uiTestMode,
            uiTestSeedScenario: nil
        )
    }

    static func expectedFailure(
        _ message: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTFail(message, file: file, line: line)
    }
}
