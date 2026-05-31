import LatitudePaperCore
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var viewModel: MenuBarViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "globe.americas.fill")
                Text("LatitudePaper")
                    .font(.headline)
            }

            TextField("Latitude", text: $viewModel.latitudeText)
                .textFieldStyle(.roundedBorder)

            Stepper("Tiles: \(viewModel.tileCount)", value: $viewModel.tileCount, in: 4...16)

            Picker("Layout", selection: $viewModel.layoutStyle) {
                ForEach(WallpaperLayoutStyle.allCases) { style in
                    Text(style.rawValue.capitalized).tag(style)
                }
            }
            .pickerStyle(.segmented)

            Toggle("Auto refresh", isOn: $viewModel.autoRefreshEnabled)

            Stepper(
                "Every \(viewModel.refreshIntervalMinutes) min",
                value: $viewModel.refreshIntervalMinutes,
                in: 5...180,
                step: 5
            )

            Button {
                viewModel.refreshNow()
            } label: {
                Label(viewModel.isRunning ? "Updating" : "Refresh Wallpaper", systemImage: "arrow.clockwise")
            }
            .disabled(viewModel.isRunning)

            Text(viewModel.statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            if !viewModel.lastOutputPath.isEmpty {
                Text(viewModel.lastOutputPath)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
            }
        }
        .padding(16)
    }
}
