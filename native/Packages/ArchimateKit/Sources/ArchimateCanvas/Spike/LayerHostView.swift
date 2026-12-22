import AppKit

/// A view that only holds layers, in the canvas's coordinates. Clicks pass through it to the canvas.
final class LayerHostView: NSView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        layer = CALayer()
        wantsLayer = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    /// Flipped like the canvas, so that AppKit gives its layers the origin at the top left.
    override var isFlipped: Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }
}
