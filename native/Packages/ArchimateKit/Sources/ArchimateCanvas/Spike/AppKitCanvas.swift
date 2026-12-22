import SwiftUI

/// Hosts candidate A or B, which are AppKit views, in SwiftUI.
struct AppKitCanvas: NSViewRepresentable {
    let candidate: SpikeCandidate
    let model: SpikeCanvasModel

    func makeNSView(context: Context) -> CanvasScrollView {
        CanvasScrollView(candidate: candidate, model: model)
    }

    func updateNSView(_ scrollView: CanvasScrollView, context: Context) {
        scrollView.applyModelZoom()
    }
}
