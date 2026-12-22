import CoreGraphics

/// One box of the generated view.
public struct SpikeBox: Identifiable, Sendable {
    public let id: Int
    public var frame: CGRect
    public var name: String
    /// Index into the renderer's fill colours.
    public let fill: Int
}
