import AppKit

/// What the benchmark needs from a candidate: its view, and the scripted scroll, zoom and drag.
@MainActor
protocol CanvasDriver: AnyObject {
    var view: NSView { get }
    /// Shows `centre`, a point of the diagram, in the middle of the view at `zoom`.
    func show(_ centre: CGPoint, zoom: Double)
    func select(_ boxes: Set<Int>)
    func moveSelection(by delta: CGSize)
}
