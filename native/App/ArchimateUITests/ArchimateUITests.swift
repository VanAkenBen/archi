import ArchimateModel
import XCTest

/// L3 (FND-01): the app launches and its window shows the name and the version.
final class ArchimateUITests: XCTestCase {
    @MainActor
    func testWindowShowsNameAndVersion() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 10))
        XCTAssertEqual(app.windows.count, 1)
        // A heading gives its text as the label, plain text as the value.
        XCTAssertEqual(window.staticTexts["appName"].label, "Archimate")
        XCTAssertEqual(window.staticTexts["appVersion"].value as? String, "Version \(AppVersion.current)")
    }
}
