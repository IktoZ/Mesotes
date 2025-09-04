import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var model: MesotesModel

    var body: some View {
        Form {
            Picker("Product", selection: $model.productType) {
                ForEach(ProductType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }

            HStack {
                Text("Nicotine per unit")
                Spacer()
                TextField("mg", value: $model.nicotineMgPerUnit, formatter: Formatters.decimal1)
                    .frame(width: 70)
                    .textFieldStyle(.roundedBorder)
                Text("mg")
            }

            HStack {
                Text("Today’s nicotine")
                Spacer()
                Text("\(model.dailyNicotineMg, specifier: "%.1f") mg")
                    .font(.headline)
            }

            Button(role: .destructive) {
                model.dailyNicotineMg = 0
            } label: {
                Label("Reset daily total", systemImage: "trash")
            }
        }
        .padding()
    }
}
