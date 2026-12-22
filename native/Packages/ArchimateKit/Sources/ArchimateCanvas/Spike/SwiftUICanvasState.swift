import SwiftUI

/// The state of candidate C: the zoom, the scroll position and what the mouse is doing.
@MainActor
@Observable
final class SwiftUICanvasState: CanvasDriver {
    let model: SpikeCanvasModel
    var zoom: Double { model.zoom }
    var position = ScrollPosition(point: .zero)
    /// What the scroll view shows, in points of the zoomed diagram. The canvas draws from it on every frame.
    var visible = CGRect.zero
    private(set) var marquee: CGRect?
    private(set) var editedBox: Int?
    var draft = ""

    private enum Drag {
        case move(last: CGPoint)
        case marquee(start: CGPoint)
    }

    private var drag: Drag?
    private var zoomBeforePinch: Double?
    /// The zoom this candidate set itself; another value in the model comes from a zoom command.
    private var appliedZoom: Double
    @ObservationIgnored private lazy var hostingView = NSHostingView(rootView: SwiftUICanvasView(state: self))

    init(model: SpikeCanvasModel) {
        self.model = model
        appliedZoom = model.zoom
    }

    /// The part of the diagram that the scroll view shows.
    var visibleArea: CGRect {
        CGRect(
            x: visible.minX / zoom, y: visible.minY / zoom,
            width: visible.width / zoom, height: visible.height / zoom
        )
    }

    /// Where a box is in the scroll view, at the current zoom and scroll position.
    func viewFrame(ofBox index: Int) -> CGRect {
        let frame = model.scene.boxes[index].frame
        return CGRect(
            x: frame.minX * zoom - visible.minX, y: frame.minY * zoom - visible.minY,
            width: frame.width * zoom, height: frame.height * zoom
        )
    }

    // MARK: Zoom

    /// Zooms so that `point` of the diagram stays at `anchor` in the scroll view.
    func setZoom(_ newZoom: Double, keeping point: CGPoint, at anchor: CGPoint) {
        model.zoom = min(max(newZoom, SpikeCanvasModel.zoomRange.lowerBound), SpikeCanvasModel.zoomRange.upperBound)
        appliedZoom = zoom
        let origin = CGPoint(x: max(point.x * zoom - anchor.x, 0), y: max(point.y * zoom - anchor.y, 0))
        // Set here as well, so the canvas does not draw one frame at the old position.
        visible.origin = origin
        position.scrollTo(point: origin)
    }

    /// Follows a zoom command: zooms around the middle of the visible area.
    func modelZoomDidChange(from oldZoom: Double) {
        guard zoom != appliedZoom else { return }
        setZoom(
            zoom, keeping: CGPoint(x: visible.midX / oldZoom, y: visible.midY / oldZoom),
            at: CGPoint(x: visible.width / 2, y: visible.height / 2)
        )
    }

    func pinchChanged(_ magnification: Double, at anchor: CGPoint) {
        let start = zoomBeforePinch ?? zoom
        zoomBeforePinch = start
        let point = CGPoint(x: (visible.minX + anchor.x) / zoom, y: (visible.minY + anchor.y) / zoom)
        setZoom(start * magnification, keeping: point, at: anchor)
    }

    func pinchEnded() {
        zoomBeforePinch = nil
    }

    // MARK: Selecting and moving

    /// A drag that starts on a box moves the selection; one that starts beside the boxes draws a marquee.
    func dragChanged(from start: CGPoint, to location: CGPoint) {
        let point = CGPoint(x: location.x / zoom, y: location.y / zoom)
        if drag == nil {
            endEditing(commit: true)
            let origin = CGPoint(x: start.x / zoom, y: start.y / zoom)
            if let hit = model.scene.box(at: origin) {
                if !model.selection.contains(hit) {
                    model.selection = [hit]
                }
                drag = .move(last: origin)
            } else {
                model.selection = []
                drag = .marquee(start: origin)
            }
        }
        switch drag {
        case .move(let last):
            model.moveSelection(by: CGSize(width: point.x - last.x, height: point.y - last.y))
            drag = .move(last: point)
        case .marquee(let start):
            let rect = CGRect(
                x: min(start.x, point.x), y: min(start.y, point.y),
                width: abs(point.x - start.x), height: abs(point.y - start.y)
            )
            marquee = rect
            model.selection = model.scene.boxes(in: rect)
        case nil:
            break
        }
    }

    func dragEnded() {
        marquee = nil
        drag = nil
    }

    // MARK: Editing a name in place

    func beginEditing(at location: CGPoint) {
        endEditing(commit: true)
        guard let hit = model.scene.box(at: CGPoint(x: location.x / zoom, y: location.y / zoom)) else { return }
        draft = model.scene.boxes[hit].name
        editedBox = hit
    }

    func endEditing(commit: Bool) {
        guard let index = editedBox else { return }
        editedBox = nil
        if commit {
            model.rename(index, to: draft)
        }
    }

    // MARK: CanvasDriver

    var view: NSView { hostingView }

    func show(_ centre: CGPoint, zoom: Double) {
        let size = hostingView.bounds.size
        setZoom(zoom, keeping: centre, at: CGPoint(x: size.width / 2, y: size.height / 2))
    }

    func select(_ boxes: Set<Int>) {
        model.selection = boxes
    }

    func moveSelection(by delta: CGSize) {
        model.moveSelection(by: delta)
    }
}
