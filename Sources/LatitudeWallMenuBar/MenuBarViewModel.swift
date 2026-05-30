import Foundation
import LatitudeWallCore
import SwiftUI

@MainActor
final class MenuBarViewModel: ObservableObject {
    @Published var latitudeText = "31.23"
    @Published var tileCount = 8
    @Published var fallbackDays = 3
    @Published var layoutStyle: WallpaperLayoutStyle = .grid
    @Published var statusText = "Ready"
    @Published var isRunning = false
    @Published var lastOutputPath = ""

    private let pipeline = WallpaperPipeline()

    func refreshNow() {
        guard !isRunning else {
            return
        }

        guard let latitude = Double(latitudeText) else {
            statusText = "Enter a valid latitude."
            return
        }

        isRunning = true
        statusText = "Fetching NASA imagery..."

        Task {
            do {
                let settings = WallpaperSettings(
                    latitude: latitude,
                    tileCount: tileCount,
                    fallbackDays: fallbackDays,
                    layoutStyle: layoutStyle
                )
                let result = try await pipeline.generateAndSet(settings: settings)
                lastOutputPath = result.outputURL.path
                statusText = "Updated \(result.tiles.count) tiles."
            } catch {
                statusText = error.localizedDescription
            }

            isRunning = false
        }
    }
}
