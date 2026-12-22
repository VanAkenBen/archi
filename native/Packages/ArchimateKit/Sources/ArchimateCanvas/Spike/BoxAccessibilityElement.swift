import AppKit

/// What VoiceOver gets for one box: its name and where it is on screen.
/// Both are read from the canvas when asked, so they follow a move, a rename, a scroll and a zoom.
final class BoxAccessibilityElement: NSAccessibilityElement {
    private let index: Int
    private weak var canvas: InteractiveCanvasView?

    init(index: Int, canvas: InteractiveCanvasView) {
        self.index = index
        self.canvas = canvas
        super.init()
        setAccessibilityRole(.layoutItem)
        setAccessibilityParent(canvas)
    }

    // AppKit asks for accessibility values on the main thread.
    override func accessibilityLabel() -> String? {
        MainActor.assumeIsolated { [canvas, index] in
            canvas?.model.scene.boxes[index].name
        }
    }

    override func isAccessibilitySelected() -> Bool {
        MainActor.assumeIsolated { [canvas, index] in
            canvas?.model.selection.contains(index) ?? false
        }
    }

    override func accessibilityFrame() -> NSRect {
        MainActor.assumeIsolated { [canvas, index] in
            canvas?.screenFrame(ofBox: index) ?? .zero
        }
    }
}
