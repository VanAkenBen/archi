import AppKit

/// The scroll view around the canvas: two-finger scrolling and pinch to zoom come from AppKit.
final class CanvasScrollView: NSScrollView {
    let canvas: DrawingCanvasView

    init(model: SpikeCanvasModel) {
        canvas = DrawingCanvasView(model: model)
        super.init(frame: .zero)
        documentView = canvas
        hasHorizontalScroller = true
        hasVerticalScroller = true
        allowsMagnification = true
        minMagnification = 0.25
        maxMagnification = 8
        backgroundColor = .textBackgroundColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    // Both are called whenever the visible area changes: on a scroll, a zoom and a resize.
    override func reflectScrolledClipView(_ clipView: NSClipView) {
        super.reflectScrolledClipView(clipView)
        canvas.viewportDidChange()
    }

    override func tile() {
        super.tile()
        canvas.viewportDidChange()
    }

    /// Shows `centre`, a point of the diagram, in the middle of the view at `zoom`.
    func show(_ centre: CGPoint, zoom: Double) {
        if magnification != zoom {
            magnification = zoom
        }
        let size = contentView.bounds.size
        contentView.scroll(to: CGPoint(x: centre.x - size.width / 2, y: centre.y - size.height / 2))
        reflectScrolledClipView(contentView)
    }
}
