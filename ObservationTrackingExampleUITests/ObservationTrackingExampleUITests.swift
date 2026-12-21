import XCTest

final class ObservationTrackingExampleUITests: XCTestCase {
    @MainActor
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
