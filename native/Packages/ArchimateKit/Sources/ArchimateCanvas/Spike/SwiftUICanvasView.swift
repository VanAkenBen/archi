import SwiftUI

/// Candidate C: a scroll view that gives two-finger scrolling, with a canvas the size of the window behind it.
/// The scroll view's own content is empty; the canvas draws what the scroll view shows.
struct SwiftUICanvasView: View {
    @Bindable var state: SwiftUICanvasState

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Color.clear
                .frame(
                    width: state.model.scene.size.width * state.zoom,
                    height: state.model.scene.size.height * state.zoom
                )
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { state.dragChanged(from: $0.startLocation, to: $0.location) }
                        .onEnded { _ in state.dragEnded() }
                )
                .simultaneousGesture(
                    SpatialTapGesture(count: 2).onEnded { state.beginEditing(at: $0.location) }
                )
        }
        .scrollPosition($state.position)
        .onScrollGeometryChange(for: CGRect.self, of: \.visibleRect) { _, visible in
            state.visible = visible
        }
        .onChange(of: state.model.zoom) { oldZoom, _ in
            state.modelZoomDidChange(from: oldZoom)
        }
        .background {
            // Under the toolbar as well, like the scroll view, so that both use the same coordinates.
            SceneCanvas(state: state)
                .ignoresSafeArea()
        }
        .overlay(alignment: .topLeading) {
            LabelEditor(state: state)
                .ignoresSafeArea()
        }
        .simultaneousGesture(
            MagnifyGesture()
                .onChanged { state.pinchChanged($0.magnification, at: $0.startLocation) }
                .onEnded { _ in state.pinchEnded() }
        )
        .background(Color(nsColor: .textBackgroundColor))
    }
}
