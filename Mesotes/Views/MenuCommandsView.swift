import SwiftUI

struct MenuCommandsView: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            Button("Open Main Window") { openWindow(id: "main") }
            Button("Quit SmokeBreak") { NSApplication.shared.terminate(nil) }
        }
    }
}
