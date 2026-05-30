import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: MenuBarViewModel

    var body: some View {
        Form {
            TextField("Default latitude", text: $viewModel.latitudeText)
            Stepper("Tiles: \(viewModel.tileCount)", value: $viewModel.tileCount, in: 4...16)
            Stepper("Fallback days: \(viewModel.fallbackDays)", value: $viewModel.fallbackDays, in: 0...7)
        }
        .padding(20)
        .frame(width: 360)
    }
}
