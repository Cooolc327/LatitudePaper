import SwiftUI

@main
struct LatitudeWallMenuBarApp: App {
    @StateObject private var viewModel = MenuBarViewModel()

    var body: some Scene {
        MenuBarExtra("LatitudeWall", systemImage: "globe.americas.fill") {
            MenuBarContentView(viewModel: viewModel)
                .frame(width: 360)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(viewModel: viewModel)
        }
    }
}
