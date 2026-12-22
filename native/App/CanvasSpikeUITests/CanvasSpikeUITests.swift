import XCTest

/// FND-04 click-through steps 2 to 4, with real input: VoiceOver's elements, a marquee, a drag
/// and editing a name in place, per candidate. Takes the keyboard and the mouse for a few seconds.
/// Removed with the spike once a candidate is chosen.
final class CanvasSpikeUITests: XCTestCase {
    @MainActor
    func testDrawingView() {
        check("drawingView")
    }

    @MainActor
    func testLayers() {
        check("layers")
    }

    @MainActor
    func testSwiftUICanvas() {
        check("swiftUICanvas", fieldTakesKeyboard: false)
    }

    @MainActor
    private func check(_ candidate: String, fieldTakesKeyboard: Bool = true) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-candidate", candidate]
        app.launch()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 10))

        // Step 4: every box in view is an element with its name. The first box of the first two rows,
        // and the second box of the first row, which stays outside the marquee.
        let first = box("Pricing Interface 1", in: window)
        let below = box("Catalogue Process 51", in: window)
        let beside = box("Billing Process 2", in: window)
        XCTAssertTrue(first.waitForExistence(timeout: 10), "No element for the first box")
        XCTAssertTrue(below.exists)
        XCTAssertTrue(beside.exists)

        // The elements are where the boxes are: the second row is one cell (110 points) below the first.
        XCTAssertEqual(below.frame.minY - first.frame.minY, 110, accuracy: 40)

        // Step 2: a marquee from the empty corner over the two boxes selects them, and only them.
        let corner = window.coordinate(withNormalizedOffset: .zero)
        let start = corner.withOffset(offset(of: first.frame.origin, in: window, by: -8))
        let end = corner.withOffset(offset(
            of: CGPoint(x: max(first.frame.maxX, below.frame.maxX), y: below.frame.maxY), in: window, by: 8
        ))
        start.click(forDuration: 0.2, thenDragTo: end)
        XCTAssertTrue(first.isSelected, "The marquee did not select the first box")
        XCTAssertTrue(below.isSelected)
        XCTAssertFalse(beside.isSelected)

        // Dragging one selected box moves both.
        let firstBefore = first.frame
        let belowBefore = below.frame
        let grip = first.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
        grip.click(forDuration: 0.2, thenDragTo: grip.withOffset(CGVector(dx: 60, dy: 40)))
        XCTAssertEqual(first.frame.minX - firstBefore.minX, 60, accuracy: 3)
        XCTAssertEqual(first.frame.minY - firstBefore.minY, 40, accuracy: 3)
        XCTAssertEqual(below.frame.minX - belowBefore.minX, 60, accuracy: 3)
        XCTAssertEqual(below.frame.minY - belowBefore.minY, 40, accuracy: 3)

        // Step 3: a double-click makes the name editable in place; Return keeps the new name.
        first.doubleClick()
        let field = window.descendants(matching: .any).matching(
            NSPredicate(format: "elementType IN %@", [
                XCUIElement.ElementType.textField.rawValue, XCUIElement.ElementType.textView.rawValue,
            ])
        ).firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5), "No text field over the box")
        XCTAssertEqual(field.frame.midX, first.frame.midX, accuracy: 12)
        XCTAssertEqual(field.frame.midY, first.frame.midY, accuracy: 12)
        // Typed into whatever has the keyboard: the field must have taken it by itself.
        if !fieldTakesKeyboard {
            XCTExpectFailure("Candidate C's text field appears over the box but does not take the keyboard")
        }
        app.typeKey("a", modifierFlags: .command)
        app.typeText("Renamed in place\r")
        XCTAssertTrue(box("Renamed in place", in: window).waitForExistence(timeout: 5), "The new name did not arrive")
    }

    @MainActor
    private func box(_ name: String, in window: XCUIElement) -> XCUIElement {
        window.descendants(matching: .any).matching(NSPredicate(format: "label == %@", name)).firstMatch
    }

    /// A point of the screen as an offset from the window's corner, moved outwards by `distance`.
    @MainActor
    private func offset(of point: CGPoint, in window: XCUIElement, by distance: Double) -> CGVector {
        CGVector(dx: point.x - window.frame.minX + distance, dy: point.y - window.frame.minY + distance)
    }
}
