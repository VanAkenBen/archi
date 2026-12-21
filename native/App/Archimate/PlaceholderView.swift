import ArchimateModel
import SwiftUI

/// Shows the app's name and version.
struct PlaceholderView: View {
    var body: some View {
        VStack {
            Text(.appName)
                .font(.largeTitle)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("appName")
            Text(.version(AppVersion.current))
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("appVersion")
        }
        .padding()
        .frame(minWidth: 360, maxWidth: .infinity, minHeight: 240, maxHeight: .infinity)
    }
}

#Preview {
    PlaceholderView()
}
