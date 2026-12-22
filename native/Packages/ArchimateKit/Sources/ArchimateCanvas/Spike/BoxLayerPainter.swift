import AppKit

/// Draws the picture of a box layer when Core Animation asks for it.
@MainActor
final class BoxLayerPainter: NSObject {
    private let model: SpikeCanvasModel
    private let renderer: SceneRenderer

    init(model: SpikeCanvasModel, renderer: SceneRenderer) {
        self.model = model
        self.renderer = renderer
    }
}

// Core Animation draws layers on the main thread unless drawsAsynchronously is set, which it is not.
extension BoxLayerPainter: @MainActor CALayerDelegate {
    func draw(_ layer: CALayer, in context: CGContext) {
        guard let layer = layer as? BoxLayer else { return }
        let box = model.scene.boxes[layer.index]
        if !layer.contentsAreFlipped() {
            context.translateBy(x: 0, y: box.frame.height)
            context.scaleBy(x: 1, y: -1)
        }
        renderer.draw(box, at: .zero, in: context)
    }
}
