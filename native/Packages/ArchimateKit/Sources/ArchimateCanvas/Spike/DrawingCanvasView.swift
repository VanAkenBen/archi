import AppKit

/// Candidate A: one view that draws the whole diagram in its draw method, and only the area that changed.
final class DrawingCanvasView: InteractiveCanvasView {
    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        renderer.draw(model.scene, in: context, clip: dirtyRect)
    }

    override func boxesDidMove(_ boxes: Set<Int>, area: CGRect) {
        setNeedsDisplay(area)
    }

    override func boxDidChange(_ index: Int) {
        setNeedsDisplay(model.scene.boxes[index].frame)
    }
}
