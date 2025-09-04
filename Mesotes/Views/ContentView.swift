import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: MesotesModel
    @FocusState private var focusBreakField: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text("Time since last \(model.productType.rawValue.lowercased())")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text(model.formattedElapsed)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 12) {
                Button {
                    model.markSmokedNow()
                } label: {
                    Label("I did it now", systemImage: "flame.fill")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    model.scheduleNextBreak()
                } label: {
                    Label("Schedule next break", systemImage: "bell.badge")
                }
                .buttonStyle(.bordered)
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Break every:")
                        TextField("Minutes", value: $model.breakIntervalMinutes, formatter: Formatters.int)
                            .frame(width: 70)
                            .textFieldStyle(.roundedBorder)
                            .focused($focusBreakField)
                        Text("minutes")
                            .foregroundStyle(.secondary)
                        Spacer()
                    }

                    HStack {
                        Text("Today’s nicotine:")
                        Spacer()
                        Text("\(model.dailyNicotineMg, specifier: "%.1f") mg")
                            .font(.headline)
                    }
                }
                .padding(.vertical, 6)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(minWidth: 420, minHeight: 320)
        .task {
            await NotificationHelper.requestAuthorization()
            model.scheduleNextBreak()
        }
    }
}
