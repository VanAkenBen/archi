import ArchimateCanvas
import SwiftUI

/// Zoom In, Zoom Out and Actual Size in the View menu.
struct ZoomCommands: View {
    let model: SpikeCanvasModel

    var body: some View {
        Button("Zoom In", action: zoomIn)
            .keyboardShortcut("+")
        Button("Zoom Out", action: zoomOut)
            .keyboardShortcut("-")
        Button("Actual Size", action: resetZoom)
            .keyboardShortcut("0")
        Divider()
    }

    private func zoomIn() {
        model.zoom(by: 1.25)
    }

    private func zoomOut() {
        model.zoom(by: 0.8)
    }

    private func resetZoom() {
        model.zoom = 1
    }
}
