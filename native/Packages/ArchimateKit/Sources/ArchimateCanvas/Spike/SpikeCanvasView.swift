import SwiftUI

/// The generated view, built by one of the three candidates.
public struct SpikeCanvasView: View {
    private let candidate: SpikeCandidate
    private let model: SpikeCanvasModel

    public init(candidate: SpikeCandidate, model: SpikeCanvasModel) {
        self.candidate = candidate
        self.model = model
    }

    public var body: some View {
        switch candidate {
        case .drawingView, .layers:
            // A new scroll view per candidate: A and B are different AppKit views.
            AppKitCanvas(candidate: candidate, model: model)
                .id(candidate)
        case .swiftUICanvas:
            SwiftUICanvasCandidate(model: model)
        }
    }
}
