/// The three ways to build the diagram view that the spike compares (FND-04 §4).
public enum SpikeCandidate: String, CaseIterable, Identifiable, Sendable {
    /// A: one AppKit view that draws everything in its draw method.
    case drawingView
    /// B: one layer per box with cached content, the lines in their own layer.
    case layers
    /// C: SwiftUI's Canvas.
    case swiftUICanvas

    public var id: Self { self }

    public var title: String {
        switch self {
        case .drawingView: "A: One View"
        case .layers: "B: Layers"
        case .swiftUICanvas: "C: SwiftUI Canvas"
        }
    }
}
