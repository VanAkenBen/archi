import CoreGraphics
import Observation

/// What the spike window shows and what is selected in it; shared by the three candidates.
@MainActor
@Observable
public final class SpikeCanvasModel {
    public private(set) var scene: SpikeScene
    public var selection: Set<Int> = []
    /// 1 is 100%. A pinch and the zoom commands both change it.
    public var zoom = 1.0
    public static let zoomRange = 0.25...8.0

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

    public func zoom(by factor: Double) {
        zoom = min(max(zoom * factor, Self.zoomRange.lowerBound), Self.zoomRange.upperBound)
    }

    public func rename(_ index: Int, to name: String) {
        scene.rename(index, to: name)
    }
}
