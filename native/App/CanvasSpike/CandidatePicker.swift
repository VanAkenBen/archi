import ArchimateCanvas
import SwiftUI

/// Chooses the candidate; used in the toolbar and in the menu bar.
struct CandidatePicker: View {
    @Binding var selection: SpikeCandidate

    var body: some View {
        Picker("Candidate", selection: $selection) {
            ForEach(SpikeCandidate.allCases) { candidate in
                Text(candidate.title)
                    .tag(candidate)
            }
        }
    }
}
