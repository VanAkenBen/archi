import ArchimateCanvas
import SwiftUI

/// The generated view, a picker for the candidate, and the frame-time overlay.
struct SpikeWindow: View {
    let model: SpikeCanvasModel
    @Binding var candidate: SpikeCandidate
    @State private var monitor = FrameMonitor()

    var body: some View {
        SpikeCanvasView(candidate: candidate, model: model)
            .overlay(alignment: .topTrailing) {
                FrameTimeOverlay(monitor: monitor, zoom: model.zoom)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    CandidatePicker(selection: $candidate)
                        .pickerStyle(.segmented)
                }
            }
            .frame(minWidth: 800, minHeight: 500)
            .onAppear(perform: monitor.start)
            .onDisappear(perform: monitor.stop)
    }
}
