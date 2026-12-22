import AppKit

/// Measures how long the main thread works for each frame.
///
/// The time runs from the moment the main run loop wakes up to the moment it goes back to sleep, which is
/// after Core Animation has sent the frame off. That covers handling the event, drawing, and the commit.
/// It does not cover what the window server does with the frame afterwards.
@MainActor
public final class FrameMeter {
    private var observer: CFRunLoopObserver?
    private var workingSince: CFTimeInterval? = CACurrentMediaTime()
    private var worked: CFTimeInterval = 0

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

    /// The seconds the main thread has worked since the last call.
    public func takeFrame() -> Double {
        let now = CACurrentMediaTime()
        var frame = worked
        if let since = workingSince {
            frame += now - since
            workingSince = now
        }
        worked = 0
        return frame
    }

    private func runLoopDid(_ activity: CFRunLoopActivity) {
        let now = CACurrentMediaTime()
        if activity == .afterWaiting {
            workingSince = now
        } else if let since = workingSince {
            worked += now - since
            workingSince = nil
        }
    }
}
