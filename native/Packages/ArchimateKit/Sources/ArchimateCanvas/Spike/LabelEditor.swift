import SwiftUI

/// Candidate C's text field over the box whose name is edited, in the label's font at the current zoom.
struct LabelEditor: View {
    @Bindable var state: SwiftUICanvasState
    @FocusState private var isFocused: Bool

    var body: some View {
        if let index = state.editedBox {
            let frame = state.viewFrame(ofBox: index)
            TextField("Name", text: $state.draft, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.body.scaled(by: state.zoom))
                .multilineTextAlignment(.center)
                .foregroundStyle(.black)
                .padding(4 * state.zoom)
                .frame(width: frame.width, height: frame.height, alignment: .top)
                .background(.white)
                .border(Color.accentColor, width: 2)
                .offset(x: frame.minX, y: frame.minY)
                .focused($isFocused)
                .onSubmit { state.endEditing(commit: true) }
                .onExitCommand { state.endEditing(commit: false) }
                // Not enough after a real double-click: the field appears but the keyboard stays with the
                // window (CanvasSpikeUITests). It works when editing starts from code.
                .onAppear { isFocused = true }
        }
    }
}
