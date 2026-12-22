import AppKit
@testable import ArchimateCanvas
import PDFKit
import SwiftUI
import Testing

/// FND-04: the yes-or-no answers of the report, as far as they can be checked without real input.
/// Each test opens a window for a moment and gives its view mouse events of its own making;
/// it takes neither the keyboard nor the mouse. SwiftUI answers only to real input, so candidate C's
/// elements, editing and dragging are checked by `CanvasSpikeUITests` in the app project.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct CanvasCapabilityTests {
    private let model = SpikeCanvasModel()
    private let window: NSWindow

    init() {
        if NSApplication.shared.activationPolicy() == .prohibited {
            NSApplication.shared.setActivationPolicy(.accessory)
        }
        window = NSWindow(
            contentRect: CGRect(x: 80, y: 80, width: 1_000, height: 700),
            styleMask: [.titled], backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
    }

    // MARK: VoiceOver

    @Test(arguments: [SpikeCandidate.drawingView, .layers])
    func givesVoiceOverAnElementPerBox(candidate: SpikeCandidate) throws {
        let driver = show(candidate)
        defer { close() }

        let labels = accessibilityLabels(under: driver.view)
        let visible = model.scene.boxes(in: CGRect(x: 0, y: 0, width: 1_000, height: 700))
        for index in visible.sorted().prefix(3) {
            #expect(labels.contains(model.scene.boxes[index].name), "No element named \(model.scene.boxes[index].name)")
        }
        #expect(labels.count(where: { $0 != "Diagram" }) == model.scene.boxes.count, "\(labels.count) elements")
    }

    // MARK: Editing in place

    @Test(arguments: [SpikeCandidate.drawingView, .layers])
    func editsANameInPlaceAtTheZoom(candidate: SpikeCandidate) throws {
        let driver = show(candidate, zoom: 2)
        defer { close() }
        let box = 1
        let frame = model.scene.boxes[box].frame

        let centre = windowPoint(CGPoint(x: frame.midX, y: frame.midY), driver: driver)
        press(at: centre)
        press(at: centre, clicks: 2)

        // A native text field has taken the keyboard, with the label's font at twice its size.
        let editor = try #require(window.firstResponder as? NSTextView, "No text field took the keyboard")
        #expect(editor.string == model.scene.boxes[box].name)
        let size = try #require(editor.font).pointSize * editor.convert(CGSize(width: 1, height: 1), to: nil).width
        #expect(abs(size - 2 * SceneRenderer.font.pointSize) < 0.5, "The text is \(size) points high on screen")
        let width = editor.convert(editor.bounds, to: nil).width
        #expect(abs(width - 2 * frame.width) < 24, "The field is \(width) points wide on screen")

        act {
            editor.insertText("Renamed", replacementRange: NSRange(location: 0, length: editor.string.utf16.count))
        }
        pressReturn()
        act()
        #expect(model.scene.boxes[box].name == "Renamed")
    }

    // MARK: Marquee and drag

    @Test(arguments: [SpikeCandidate.drawingView, .layers])
    func selectsWithAMarqueeAndDrags(candidate: SpikeCandidate) throws {
        let driver = show(candidate)
        defer { close() }

        // From an empty corner over the first boxes.
        let area = CGRect(x: 5, y: 5, width: 600, height: 400)
        let expected = model.scene.boxes(in: area)
        try #require(expected.isEmpty == false)
        press(at: windowPoint(area.origin, driver: driver), dragAlong: [
            windowPoint(CGPoint(x: 300, y: 200), driver: driver),
            windowPoint(CGPoint(x: area.maxX, y: area.maxY), driver: driver),
        ])
        #expect(model.selection == expected)

        // Then drag one of the selected boxes: they all move.
        let first = try #require(expected.min())
        let before = model.scene.boxes[first].frame
        let grip = CGPoint(x: before.midX, y: before.midY)
        press(at: windowPoint(grip, driver: driver), dragAlong: [
            windowPoint(CGPoint(x: grip.x + 20, y: grip.y + 10), driver: driver),
            windowPoint(CGPoint(x: grip.x + 40, y: grip.y + 30), driver: driver),
        ])
        let after = model.scene.boxes[first].frame
        #expect(abs(after.minX - before.minX - 40) < 1 && abs(after.minY - before.minY - 30) < 1, "Moved from \(before) to \(after)")
        #expect(model.selection == expected)
    }

    // MARK: PDF with the same code

    /// A's draw method and C's canvas draw into a PDF as they draw on screen, and the labels arrive as text.
    @Test(arguments: [SpikeCandidate.drawingView, .swiftUICanvas])
    func drawsIntoAPDFAsText(candidate: SpikeCandidate) throws {
        let scene = model.scene
        let page = CGRect(origin: .zero, size: scene.size)
        let data: Data
        if candidate == .drawingView {
            data = SceneRenderer().pdfData(for: scene)
        } else {
            let state = SwiftUICanvasState(model: model)
            state.visible = page
            let renderer = ImageRenderer(content: SceneCanvas(state: state).frame(width: page.width, height: page.height))
            var rendered = Data()
            renderer.render { _, draw in
                rendered = pdf(page, draw)
            }
            data = rendered
        }
        #expect(labelsAsText(in: data, of: scene) == scene.boxes.count)
    }

    /// B's layers hold pictures. Rendered into a PDF they give no text, so a file needs other code than the screen.
    @Test func layersDoNotDrawIntoAPDFAsText() throws {
        let driver = show(.layers)
        defer { close() }
        let canvas = try #require((driver as? CanvasScrollView)?.canvas)
        let layers = try #require(canvas.subviews.first?.layer)
        let page = CGRect(origin: .zero, size: model.scene.size)
        let data = pdf(page) { context in
            layers.render(in: context)
        }
        #expect(labelsAsText(in: data, of: model.scene) == 0)
    }

    /// How many labels a PDF holds as text. Every label ends in its own number; that number as a word counts.
    private func labelsAsText(in data: Data, of scene: SpikeScene) -> Int {
        let words = Set((PDFDocument(data: data)?.string ?? "").split(whereSeparator: \.isWhitespace))
        return scene.boxes.count { words.contains(Substring("\($0.id + 1)")) }
    }

    // MARK: Helpers

    private func show(_ candidate: SpikeCandidate, zoom: Double = 1) -> any CanvasDriver {
        model.zoom = zoom
        let driver = CanvasBenchmark.makeDriver(candidate, model: model)
        act { [window] in
            window.contentView = driver.view
            window.orderFrontRegardless()
            window.makeKey()
        }
        act {
            driver.show(CGPoint(x: 500 / zoom, y: 350 / zoom), zoom: zoom)
        }
        return driver
    }

    private func close() {
        act { [window] in
            window.close()
        }
    }

    /// Runs `action` inside a run loop of the test's own and lets the window work for a moment.
    /// AppKit stops the run loop it is in when a text field starts or ends editing. Stopping the
    /// process's main run loop would end the test run without a word, so nothing here acts from that one.
    private func act(for seconds: Double = 0.2, _ action: @escaping @MainActor @Sendable () -> Void = {}) {
        RunLoop.current.perform {
            MainActor.assumeIsolated(action)
        }
        let end = Date.now.addingTimeInterval(seconds)
        while Date.now < end {
            RunLoop.current.run(mode: .default, before: end)
        }
    }

    /// Where a point of the diagram is in the window, with the view showing the diagram's top left corner.
    private func windowPoint(_ point: CGPoint, driver: any CanvasDriver) -> CGPoint {
        let view = driver.view
        let fromTop = point.y * model.zoom
        return view.convert(CGPoint(x: point.x * model.zoom, y: view.isFlipped ? fromTop : view.bounds.height - fromTop), to: nil)
    }

    /// A press of the mouse button at a point of the window, dragged along `path` if there is one.
    /// The events go straight to the view under the pointer, as AppKit sends them in a window that is in front.
    private func press(at point: CGPoint, clicks: Int = 1, dragAlong path: [CGPoint] = []) {
        act { [window] in
            guard let view = window.contentView?.hitTest(point) else { return }
            func event(_ type: NSEvent.EventType, at location: CGPoint) -> NSEvent? {
                NSEvent.mouseEvent(
                    with: type, location: location, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: clicks, pressure: 1
                )
            }
            if let down = event(.leftMouseDown, at: point) {
                view.mouseDown(with: down)
            }
            for location in path {
                if let dragged = event(.leftMouseDragged, at: location) {
                    view.mouseDragged(with: dragged)
                }
            }
            if let up = event(.leftMouseUp, at: path.last ?? point) {
                view.mouseUp(with: up)
            }
        }
    }

    private func pressReturn() {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            act(for: 0.05) { [window] in
                let event = NSEvent.keyEvent(
                    with: type, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, characters: "\r", charactersIgnoringModifiers: "\r",
                    isARepeat: false, keyCode: 36
                )
                if let event {
                    window.sendEvent(event)
                }
            }
        }
    }

    private func pdf(_ page: CGRect, _ draw: (CGContext) -> Void) -> Data {
        let data = NSMutableData()
        var box = page
        guard let consumer = CGDataConsumer(data: data), let context = CGContext(consumer: consumer, mediaBox: &box, nil) else {
            return Data()
        }
        context.beginPDFPage(nil)
        draw(context)
        context.endPDFPage()
        context.closePDF()
        return data as Data
    }

    /// The labels of every accessibility element below a view, as VoiceOver finds them.
    private func accessibilityLabels(under root: Any, depth: Int = 0) -> [String] {
        guard depth < 12, let element = root as? NSObject,
              element.responds(to: Selector(("accessibilityLabel"))),
              element.responds(to: Selector(("accessibilityChildren"))) else { return [] }
        var labels: [String] = []
        if let label = element.value(forKey: "accessibilityLabel") as? String, label.isEmpty == false {
            labels.append(label)
        }
        let children = (element.value(forKey: "accessibilityChildren") as? [Any]) ?? []
        for child in children {
            labels += accessibilityLabels(under: child, depth: depth + 1)
        }
        return labels
    }
}
