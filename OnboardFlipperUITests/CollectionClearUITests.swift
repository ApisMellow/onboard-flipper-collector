import XCTest

final class CollectionClearUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--seed-test-data"]
        app.launch()
    }

    @MainActor
    func testTrashButtonShowsConfirmationAlert() throws {
        // Navigate to Collection tab
        app.tabBars.buttons["Collection"].tap()

        // Tap the trash button
        let trashButton = app.buttons["Clear"]
        XCTAssertTrue(trashButton.waitForExistence(timeout: 3), "Trash button should exist")
        XCTAssertTrue(trashButton.isEnabled, "Trash button should be enabled when collection has data")
        trashButton.tap()

        // The confirmation alert must appear — this is the bug
        let alert = app.alerts["Clear Collection"]
        XCTAssertTrue(alert.waitForExistence(timeout: 2), "Clear Collection confirmation alert should appear")
        XCTAssertTrue(alert.buttons["Delete All"].exists, "Alert should have Delete All button")
    }
}
