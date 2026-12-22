import SwiftUI

/// Draws the part of the diagram that the scroll view shows, again on every change.
struct SceneCanvas: View {
    let state: SwiftUICanvasState

    private static let fills = [
        Color(red: 1, green: 1, blue: 0.71),
        Color(red: 0.71, green: 1, blue: 1),
        Color(red: 0.79, green: 0.91, blue: 0.72),
    ]
    private static let margin = 4.0

    var body: some View {
        // Read here, on the main actor; the drawing closure only gets values.
        let scene = state.model.scene
        let selection = state.model.selection
        let zoom = state.zoom
        let origin = state.visible.origin
        let marquee = state.marquee

        Canvas { context, size in
            let clip = CGRect(
                x: origin.x / zoom, y: origin.y / zoom,
                width: size.width / zoom, height: size.height / zoom
            )
            context.translateBy(x: -origin.x, y: -origin.y)
            context.scaleBy(x: zoom, y: zoom)
            // Centres the lines of a label on each other; the label as a whole is centred below.
            context.environment.multilineTextAlignment = .center

            for box in scene.boxes where box.frame.intersects(clip) {
                context.fill(Path(box.frame), with: .color(Self.fills[box.fill]))
                context.stroke(Path(box.frame.insetBy(dx: 0.5, dy: 0.5)), with: .color(Color(white: 0.35)), lineWidth: 1)
                // The label is the system's body text, broken into lines by SwiftUI (D-12, D-14).
                let label = context.resolve(Text(box.name).font(.body).foregroundStyle(.black))
                let room = CGRect(
                    x: box.frame.minX + Self.margin, y: box.frame.minY + Self.margin,
                    width: box.frame.width - 2 * Self.margin, height: box.frame.height - Self.margin
                )
                let width = label.measure(in: room.size).width
                context.draw(label, in: CGRect(x: room.midX - width / 2, y: room.minY, width: width, height: room.height))
            }
            // After every box, so that lines are always on top.
            context.stroke(
                Path(scene.linePath(clip: clip)),
                with: .color(Color(white: 0.45)), lineWidth: 1
            )
            for index in selection {
                context.stroke(Path(scene.boxes[index].frame), with: .color(.accentColor), lineWidth: 2 / zoom)
            }
            if let marquee {
                context.fill(Path(marquee), with: .color(.accentColor.opacity(0.15)))
                context.stroke(Path(marquee), with: .color(.accentColor), lineWidth: 1 / zoom)
            }
        }
        .accessibilityLabel("Diagram")
        .accessibilityChildren {
            // A canvas has no elements of its own: VoiceOver gets one per visible box.
            // In a ZStack each of them can take its place over the box; without it they are stacked.
            ZStack {
                ForEach(scene.boxes.filter { $0.frame.intersects(state.visibleArea) }) { box in
                    let frame = state.viewFrame(ofBox: box.id)
                    Color.clear
                        .frame(width: frame.width, height: frame.height)
                        .accessibilityElement()
                        .accessibilityLabel(box.name)
                        .accessibilityAddTraits(selection.contains(box.id) ? .isSelected : [])
                        .position(x: frame.midX, y: frame.midY)
                }
            }
        }
    }
}
