import Foundation
import LatitudePaperCore
import SwiftUI

@MainActor
final class MenuBarViewModel: ObservableObject {
    @Published var latitudeText = SettingsStore.latitudeText {
        didSet {
            SettingsStore.latitudeText = latitudeText
        }
    }
    @Published var tileCount = SettingsStore.tileCount {
        didSet {
            SettingsStore.tileCount = tileCount
        }
    }
    @Published var fallbackDays = SettingsStore.fallbackDays {
        didSet {
            SettingsStore.fallbackDays = fallbackDays
        }
    }
    @Published var layoutStyle = SettingsStore.layoutStyle {
        didSet {
            SettingsStore.layoutStyle = layoutStyle
        }
    }
    @Published var refreshIntervalMinutes = SettingsStore.refreshIntervalMinutes {
        didSet {
            SettingsStore.refreshIntervalMinutes = refreshIntervalMinutes
            if autoRefreshEnabled {
                startAutoRefresh(runImmediately: false)
            }
        }
    }
    @Published var autoRefreshEnabled = SettingsStore.autoRefreshEnabled {
        didSet {
            SettingsStore.autoRefreshEnabled = autoRefreshEnabled
            autoRefreshEnabled ? startAutoRefresh(runImmediately: false) : stopAutoRefresh()
        }
    }
    @Published var statusText = "Ready"
    @Published var isRunning = false
    @Published var lastOutputPath = ""

    private let pipeline = WallpaperPipeline()
    private var autoRefreshTask: Task<Void, Never>?

    init() {
        startAutoRefresh(runImmediately: true)
    }

    deinit {
        autoRefreshTask?.cancel()
    }

    func refreshNow() {
        Task {
            await runRefresh()
        }
    }

    private func startAutoRefresh(runImmediately: Bool) {
        autoRefreshTask?.cancel()

        guard autoRefreshEnabled else {
            return
        }

        autoRefreshTask = Task { [weak self] in
            guard let self else {
                return
            }

            if runImmediately {
                await self.runRefresh()
            }

            while !Task.isCancelled {
                let seconds = self.refreshIntervalSeconds
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))

                guard !Task.isCancelled else {
                    return
                }

                await self.runRefresh()
            }
        }
    }

    private func stopAutoRefresh() {
        autoRefreshTask?.cancel()
        autoRefreshTask = nil
    }

    private var refreshIntervalSeconds: Double {
        max(5, Double(refreshIntervalMinutes) * 60)
    }

    private func runRefresh() async {
        guard !isRunning else {
            return
        }

        guard let latitude = Double(latitudeText) else {
            statusText = "Enter a valid latitude."
            return
        }

        isRunning = true
        statusText = "Fetching NASA imagery..."

        do {
            let settings = WallpaperSettings(
                latitude: latitude,
                tileCount: tileCount,
                fallbackDays: fallbackDays,
                canvas: WallpaperCanvas.currentScreen(),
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

private enum SettingsStore {
    private static let defaults = UserDefaults.standard

    private enum Key {
        static let latitudeText = "latitudeText"
        static let tileCount = "tileCount"
        static let fallbackDays = "fallbackDays"
        static let layoutStyle = "layoutStyle"
        static let refreshIntervalMinutes = "refreshIntervalMinutes"
        static let autoRefreshEnabled = "autoRefreshEnabled"
    }

    static var latitudeText: String {
        get { defaults.string(forKey: Key.latitudeText) ?? "31.23" }
        set { defaults.set(newValue, forKey: Key.latitudeText) }
    }

    static var tileCount: Int {
        get { integer(forKey: Key.tileCount, defaultValue: 8) }
        set { defaults.set(newValue, forKey: Key.tileCount) }
    }

    static var fallbackDays: Int {
        get { integer(forKey: Key.fallbackDays, defaultValue: 3) }
        set { defaults.set(newValue, forKey: Key.fallbackDays) }
    }

    static var layoutStyle: WallpaperLayoutStyle {
        get {
            guard let rawValue = defaults.string(forKey: Key.layoutStyle) else {
                return .grid
            }
            return WallpaperLayoutStyle(rawValue: rawValue) ?? .grid
        }
        set { defaults.set(newValue.rawValue, forKey: Key.layoutStyle) }
    }

    static var refreshIntervalMinutes: Int {
        get { integer(forKey: Key.refreshIntervalMinutes, defaultValue: 5) }
        set { defaults.set(newValue, forKey: Key.refreshIntervalMinutes) }
    }

    static var autoRefreshEnabled: Bool {
        get {
            guard defaults.object(forKey: Key.autoRefreshEnabled) != nil else {
                return true
            }
            return defaults.bool(forKey: Key.autoRefreshEnabled)
        }
        set { defaults.set(newValue, forKey: Key.autoRefreshEnabled) }
    }

    private static func integer(forKey key: String, defaultValue: Int) -> Int {
        guard defaults.object(forKey: key) != nil else {
            return defaultValue
        }
        return defaults.integer(forKey: key)
    }
}
