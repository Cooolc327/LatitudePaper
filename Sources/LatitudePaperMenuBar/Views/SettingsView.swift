import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: MenuBarViewModel

    var body: some View {
        Form {
            TextField("Default latitude", text: $viewModel.latitudeText)
            Stepper("Tiles: \(viewModel.tileCount)", value: $viewModel.tileCount, in: 4...16)
            Stepper("Fallback days: \(viewModel.fallbackDays)", value: $viewModel.fallbackDays, in: 0...7)
            Toggle("Auto refresh", isOn: $viewModel.autoRefreshEnabled)
            Stepper(
                "Refresh interval: \(viewModel.refreshIntervalMinutes) min",
                value: $viewModel.refreshIntervalMinutes,
                in: 5...180,
                step: 5
            )
        }
        .padding(20)
        .frame(width: 360)
    }
}
