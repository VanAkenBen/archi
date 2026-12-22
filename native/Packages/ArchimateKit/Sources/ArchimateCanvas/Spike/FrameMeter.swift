import AppKit

/// Measures what a frame costs the main thread, in two ways.
///
/// `awake` runs from the moment the main run loop wakes up to the moment it goes back to sleep, which is
/// after Core Animation has sent the frame off: handling the event, drawing and the commit, by the clock.
/// `processor` is the processor time the main thread used meanwhile. On a quiet Mac the two are close;
/// when other work keeps the processor busy, only `processor` says what the candidate itself costs.
/// Neither covers what the window server does with the frame afterwards.
@MainActor
public final class FrameMeter {
    /// The cost of one frame, in seconds.
    public struct Cost: Sendable {
        public let awake: Double
        public let processor: Double
    }

    private var observer: CFRunLoopObserver?
    private var awakeSince: CFTimeInterval? = CACurrentMediaTime()
    private var awake: CFTimeInterval = 0
    private var processorAtLastFrame = FrameMeter.processorTime()

    public init() {
        let activities: CFRunLoopActivity = [.afterWaiting, .beforeWaiting]
        // The highest order runs last, after Core Animation's own observer has committed the frame.
        observer = CFRunLoopObserverCreateWithHandler(nil, activities.rawValue, true, CFIndex.max) { [weak self] _, activity in
            MainActor.assumeIsolated {
                self?.runLoopDid(activity)
            }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
    }

    isolated deinit {
        CFRunLoopRemoveObserver(CFRunLoopGetMain(), observer, .commonModes)
    }

    /// What the main thread spent since the last call.
    public func takeFrame() -> Cost {
        let now = CACurrentMediaTime()
        var frame = awake
        if let since = awakeSince {
            frame += now - since
            awakeSince = now
        }
        awake = 0
        let processor = Self.processorTime()
        defer { processorAtLastFrame = processor }
        return Cost(awake: frame, processor: processor - processorAtLastFrame)
    }

    private func runLoopDid(_ activity: CFRunLoopActivity) {
        let now = CACurrentMediaTime()
        if activity == .afterWaiting {
            awakeSince = now
        } else if let since = awakeSince {
            awake += now - since
            awakeSince = nil
        }
    }

    /// The processor time the calling thread has used so far, in seconds.
    private static func processorTime() -> Double {
        Double(clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)) / 1_000_000_000
    }
}
