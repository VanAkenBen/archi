import AppKit
import ArchimateCanvas
import Observation

/// Feeds the overlay twice a second with the main-thread time per frame since the last update.
@Observable
final class FrameMonitor: NSObject {
    private(set) var average = 0.0
    private(set) var worst = 0.0
    private(set) var framesPerSecond = 0

    @ObservationIgnored private let meter = FrameMeter()
    @ObservationIgnored private var samples: [Double] = []
    @ObservationIgnored private var periodStart = CACurrentMediaTime()
    @ObservationIgnored private var link: CADisplayLink?

    func start() {
        guard link == nil, let screen = NSScreen.main else { return }
        link = screen.displayLink(target: self, selector: #selector(frame))
        link?.add(to: .main, forMode: .common)
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func frame(_ link: CADisplayLink) {
        samples.append(meter.takeFrame().awake * 1_000)
        let now = CACurrentMediaTime()
        guard now - periodStart >= 0.5 else { return }
        average = samples.reduce(0, +) / Double(samples.count)
        worst = samples.max() ?? 0
        framesPerSecond = Int((Double(samples.count) / (now - periodStart)).rounded())
        samples.removeAll(keepingCapacity: true)
        periodStart = now
    }
}
