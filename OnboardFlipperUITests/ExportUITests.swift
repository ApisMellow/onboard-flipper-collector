import XCTest

final class ExportUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--seed-test-data"]
        app.launch()
    }

    @MainActor
    func testExportButtonIsResponsive() throws {
        app.tabBars.buttons["Collection"].tap()

        let exportButton = app.buttons["Export"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 3), "Export button should exist")
        XCTAssertTrue(exportButton.isHittable, "Export button should be hittable (not blocked by other views)")
        XCTAssertTrue(exportButton.isEnabled, "Export button should be enabled when collection has data")
    }
}
