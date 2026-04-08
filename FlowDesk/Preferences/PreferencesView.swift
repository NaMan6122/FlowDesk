import SwiftUI

struct PreferencesView: View {
    @Binding var isRunning: Bool
    let onQuit: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("FlowDesk")
                .font(.title)
                .fontWeight(.bold)

            Text("Live Wallpaper Engine")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            Toggle("Enable Wallpaper", isOn: $isRunning)
                .toggleStyle(.switch)

            Divider()

            Button("Quit FlowDesk") {
                onQuit()
            }
        }
        .padding(24)
        .frame(width: 280)
    }
}
