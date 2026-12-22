import CoreGraphics
import Observation

/// What the canvas shows and what is selected in it.
@MainActor
@Observable
public final class SpikeCanvasModel {
    public private(set) var scene: SpikeScene
    public var selection: Set<Int> = []

    public init(scene: SpikeScene = .generated()) {
        self.scene = scene
    }

    /// Moves the selected boxes and returns the area that changed, their lines included.
    @discardableResult
    public func moveSelection(by delta: CGSize) -> CGRect {
        let before = scene.area(of: selection)
        scene.move(selection, by: delta)
        return before.union(scene.area(of: selection))
    }

    public func rename(_ index: Int, to name: String) {
        scene.rename(index, to: name)
    }
}
