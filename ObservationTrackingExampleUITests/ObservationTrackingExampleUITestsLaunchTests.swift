import XCTest

final class ObservationTrackingExampleUITestsLaunchTests: XCTestCase {
    override class var runsForEachTargetApplicationUIConfiguration: Bool { true }

    @MainActor
    func testLaunchOpensBothWindows() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.windows["AppKit Observer Example"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Open AppKit Window"].waitForExistence(timeout: 10))
    }
}
