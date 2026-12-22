import ArchimateCanvas
import SwiftUI

/// The spike of FND-04: one window that shows the generated view with each of the three candidates.
/// It is removed once the owner has chosen one.
@main
struct CanvasSpikeApp: App {
    @State private var model: SpikeCanvasModel
    @State private var candidate: SpikeCandidate

    /// `-candidate layers -zoom 4` on the command line starts with that candidate at that zoom,
    /// so that a picture of the window can be taken without touching it.
    init() {
        let arguments = UserDefaults.standard
        let model = SpikeCanvasModel()
        if arguments.double(forKey: "zoom") > 0 {
            model.zoom(by: arguments.double(forKey: "zoom"))
        }
        self.model = model
        candidate = SpikeCandidate(rawValue: arguments.string(forKey: "candidate") ?? "") ?? .drawingView
    }

    var body: some Scene {
        Window("Generated View", id: "spike") {
            SpikeWindow(model: model, candidate: $candidate)
        }
        .defaultSize(width: 1_400, height: 900)
        .commands {
            // Every toolbar item is also a menu command, and a pinch has a keyboard alternative.
            CommandMenu("Candidate") {
                CandidatePicker(selection: $candidate)
                    .pickerStyle(.inline)
            }
            CommandGroup(after: .toolbar) {
                ZoomCommands(model: model)
            }
        }
    }
}
