import AppKit

/// The scroll view of candidates A and B: two-finger scrolling and pinch to zoom come from AppKit.
final class CanvasScrollView: NSScrollView, CanvasDriver {
    let canvas: InteractiveCanvasView

    init(candidate: SpikeCandidate, model: SpikeCanvasModel) {
        canvas = candidate == .layers ? LayerCanvasView(model: model) : DrawingCanvasView(model: model)
        // Read now: setting up the scroll view below reports its own zoom of 100% to the model.
        let zoom = model.zoom
        super.init(frame: .zero)
        documentView = canvas
        hasHorizontalScroller = true
        hasVerticalScroller = true
        allowsMagnification = true
        minMagnification = SpikeCanvasModel.zoomRange.lowerBound
        maxMagnification = SpikeCanvasModel.zoomRange.upperBound
        magnification = zoom
        backgroundColor = .textBackgroundColor

        let center = NotificationCenter.default
        center.addObserver(
            self, selector: #selector(liveMagnifyDidStart),
            name: NSScrollView.willStartLiveMagnifyNotification, object: self
        )
        center.addObserver(
            self, selector: #selector(liveMagnifyDidEnd),
            name: NSScrollView.didEndLiveMagnifyNotification, object: self
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    // Both are called whenever the visible area changes: on a scroll, a zoom and a resize.
    override func reflectScrolledClipView(_ clipView: NSClipView) {
        super.reflectScrolledClipView(clipView)
        if canvas.model.zoom != magnification {
            canvas.model.zoom = magnification
        }
        canvas.viewportDidChange()
    }

    /// Follows a zoom command: zooms around the middle of the visible area.
    func applyModelZoom() {
        guard magnification != canvas.model.zoom else { return }
        let visible = documentVisibleRect
        setMagnification(canvas.model.zoom, centeredAt: CGPoint(x: visible.midX, y: visible.midY))
    }

    override func tile() {
        super.tile()
        canvas.viewportDidChange()
    }

    @objc private func liveMagnifyDidStart(_ notification: Notification) {
        canvas.liveMagnifyDidChange(isActive: true)
    }

    @objc private func liveMagnifyDidEnd(_ notification: Notification) {
        canvas.liveMagnifyDidChange(isActive: false)
    }

    // MARK: CanvasDriver

    var view: NSView { self }

    func show(_ centre: CGPoint, zoom: Double) {
        if magnification != zoom {
            magnification = zoom
        }
        let size = contentView.bounds.size
        contentView.scroll(to: CGPoint(x: centre.x - size.width / 2, y: centre.y - size.height / 2))
        reflectScrolledClipView(contentView)
    }

    func select(_ boxes: Set<Int>) {
        canvas.select(boxes)
    }

    func moveSelection(by delta: CGSize) {
        canvas.moveSelection(by: delta)
    }
}
