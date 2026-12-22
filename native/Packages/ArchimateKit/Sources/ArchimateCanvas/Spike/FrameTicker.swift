import AppKit

/// Calls a closure once per frame of the display a view is on, until the closure returns false.
@MainActor
final class FrameTicker: NSObject {
    private var onFrame: ((CADisplayLink) -> Bool)?
    private var continuation: CheckedContinuation<Void, Never>?

    func run(on view: NSView, _ onFrame: @escaping (CADisplayLink) -> Bool) async {
        self.onFrame = onFrame
        let link = view.displayLink(target: self, selector: #selector(frame))
        link.add(to: .main, forMode: .common)
        await withCheckedContinuation { continuation = $0 }
    }

    @objc private func frame(_ link: CADisplayLink) {
        guard onFrame?(link) == false else { return }
        link.invalidate()
        onFrame = nil
        continuation?.resume()
        continuation = nil
    }
}
