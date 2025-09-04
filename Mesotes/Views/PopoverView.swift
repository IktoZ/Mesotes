import SwiftUI

struct PopoverView: View {
    @EnvironmentObject var model: MesotesModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Time since last \(model.productType.rawValue.lowercased())")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(model.formattedElapsed)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 10) {
                Button {
                    model.markSmokedNow()
                } label: {
                    
                    Label("I did it now", systemImage: "flame.fill")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    model.scheduleNextBreak()
                } label: {
                    Label("Schedule", systemImage: "bell.badge")
                }
                .buttonStyle(.bordered)
            }

            HStack {
                Text("Break every:")
                TextField("Minutes", value: $model.breakIntervalMinutes, formatter: Formatters.int)
                    .frame(width: 70)
                    .textFieldStyle(.roundedBorder)
                Text("min").foregroundStyle(.secondary)
                Spacer()
            }

            HStack {
                Button {
                    openWindow(id: "main")
                } label: {
                    Label("Open Window", systemImage: "macwindow.on.rectangle")
                }

                Button {
                    openWindow(id: "settings")   // open our Settings window by id
                } label: {
                    Label("Settings…", systemImage: "gear")
                }
            }
            .padding(.top, 4)

            Spacer()
        }
        .padding(16)
    }
}
