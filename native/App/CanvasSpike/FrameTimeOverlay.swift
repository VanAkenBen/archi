import SwiftUI

/// Shows the time the main thread needs per frame, in milliseconds, and the zoom.
struct FrameTimeOverlay: View {
    let monitor: FrameMonitor
    let zoom: Double

    var body: some View {
        VStack(alignment: .trailing) {
            Text("Average \(monitor.average, format: .number.precision(.fractionLength(1))) ms a frame")
            Text("Worst \(monitor.worst, format: .number.precision(.fractionLength(1))) ms")
            Text("\(monitor.framesPerSecond) frames a second")
            Text("Zoom \(zoom, format: .percent.precision(.fractionLength(0)))")
        }
        .monospacedDigit()
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 8))
        .padding()
        .accessibilityElement(children: .combine)
        .allowsHitTesting(false)
    }
}
