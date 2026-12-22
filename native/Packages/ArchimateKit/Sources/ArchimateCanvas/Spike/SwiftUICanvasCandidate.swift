import SwiftUI

/// Candidate C with the state it owns.
struct SwiftUICanvasCandidate: View {
    @State private var state: SwiftUICanvasState

    init(model: SpikeCanvasModel) {
        state = SwiftUICanvasState(model: model)
    }

    var body: some View {
        SwiftUICanvasView(state: state)
    }
}
