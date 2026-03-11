import Foundation
import XCTest
@testable import AllMyCircles

enum TestSupport {
    static func makeLaunchConfiguration(
        resetPersistentStores: Bool = true,
        useFixtureCaptureData: Bool = true,
        uiTestMode: Bool = false,
        syncRuntimeMode: AppLaunchConfiguration.SyncRuntimeMode = .fake,
        hostedSyncBaseURL: String? = nil,
        hostedSyncUserID: String? = nil,
        hostedSyncBearerToken: String? = nil
    ) -> AppLaunchConfiguration {
        AppLaunchConfiguration(
            resetPersistentStores: resetPersistentStores,
            useFixtureCaptureData: useFixtureCaptureData,
            uiTestMode: uiTestMode,
            uiTestSeedScenario: nil,
            syncRuntimeMode: syncRuntimeMode,
            hostedSyncBaseURL: hostedSyncBaseURL,
            hostedSyncUserID: hostedSyncUserID,
            hostedSyncBearerToken: hostedSyncBearerToken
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
