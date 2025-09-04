import SwiftUI

@main
struct Mesotes: App {
    @StateObject private var model = MesotesModel()

    var body: some Scene {
        // Main window
        WindowGroup("SmokeBreak", id: "main") {
            ContentView()
                .environmentObject(model)
        }

        // Standard Settings (App Menu → Settings…)
        Settings {
            SettingsView()
                .environmentObject(model)
                .frame(width: 360, height: 260)
        }

        // Custom openable Settings window (used by openWindow(id:"settings"))
        WindowGroup("Settings", id: "settings") {
            SettingsView()
                .environmentObject(model)
                .frame(width: 360, height: 260)
        }
        // Menu bar item
        MenuBarExtra("SmokeBreak", systemImage: "flame.fill") {
            PopoverView()
                .environmentObject(model)
                .frame(width: 340, height: 260)

            Divider()
            MenuCommandsView()
        }
    }
}
