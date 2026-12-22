import AppKit

/// Candidate B's layer for one box. Its picture is kept until the box changes or the zoom does.
final class BoxLayer: CALayer {
    var index = 0

    /// A box follows the mouse at once, without Core Animation's own animations.
    override func action(forKey event: String) -> (any CAAction)? {
        nil
    }
}
