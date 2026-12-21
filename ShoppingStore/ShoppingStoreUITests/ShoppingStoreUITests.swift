import XCTest

final class ShoppingStoreUITests: XCTestCase {
    // MARK: - Test Lifecycle

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Launch Tests

    @MainActor
    func testApplicationLaunches() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
