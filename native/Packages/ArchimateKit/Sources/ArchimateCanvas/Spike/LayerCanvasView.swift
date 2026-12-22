import AppKit

/// Candidate B: one layer per box with a cached picture, and one shape layer for all lines above them.
/// Moving a box moves its layer. Only boxes near the visible area hold a picture, at the current zoom.
final class LayerCanvasView: InteractiveCanvasView {
    private let content: LayerHostView
    private let lineLayer = CAShapeLayer()
    private let painter: BoxLayerPainter
    private var boxLayers: [BoxLayer] = []
    private var isLiveMagnifying = false

    override init(model: SpikeCanvasModel) {
        content = LayerHostView(frame: CGRect(origin: .zero, size: model.scene.size))
        let renderer = SceneRenderer()
        painter = BoxLayerPainter(model: model, renderer: renderer)
        super.init(model: model)
        addSubview(content, positioned: .below, relativeTo: nil)

        for box in model.scene.boxes {
            let layer = BoxLayer()
            layer.index = box.id
            layer.delegate = painter
            layer.frame = box.frame
            content.layer?.addSublayer(layer)
            boxLayers.append(layer)
        }
        // Added last, so the lines are above every box.
        lineLayer.frame = content.bounds
        lineLayer.fillColor = nil
        lineLayer.strokeColor = SceneRenderer.lineColor
        lineLayer.lineWidth = 1
        lineLayer.path = model.scene.linePath(clip: .infinite)
        content.layer?.addSublayer(lineLayer)
    }

    override func boxesDidMove(_ boxes: Set<Int>, area: CGRect) {
        for index in boxes {
            boxLayers[index].frame = model.scene.boxes[index].frame
        }
        lineLayer.path = model.scene.linePath(clip: .infinite)
        updatePictures()
    }

    override func boxDidChange(_ index: Int) {
        boxLayers[index].setNeedsDisplay()
    }

    override func viewportDidChange() {
        super.viewportDidChange()
        updatePictures()
    }

    /// During a pinch the cached pictures are scaled; they are drawn again when it ends.
    override func liveMagnifyDidChange(isActive: Bool) {
        isLiveMagnifying = isActive
        updatePictures()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updatePictures()
    }

    /// Gives the boxes near the visible area a picture at the current zoom and frees the others.
    private func updatePictures() {
        guard let window, !isLiveMagnifying else { return }
        let near = visibleRect.insetBy(dx: -200, dy: -200)
        let scale = window.backingScaleFactor * zoom
        for layer in boxLayers {
            if layer.frame.intersects(near) {
                if layer.contents == nil || layer.contentsScale != scale {
                    layer.contentsScale = scale
                    layer.setNeedsDisplay()
                }
            } else if layer.contents != nil {
                layer.contents = nil
            }
        }
    }
}
