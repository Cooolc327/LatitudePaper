import Foundation

#if canImport(AppKit)
import AppKit
#endif

public struct WallpaperCanvas: Equatable, Sendable {
    public var width: Int
    public var height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    public static let defaultMacBook = WallpaperCanvas(width: 3024, height: 1964)

    @MainActor
    public static func currentScreen() -> WallpaperCanvas {
        #if canImport(AppKit)
        if let screen = NSScreen.main ?? NSScreen.screens.first {
            let scale = screen.backingScaleFactor
            let width = max(1, Int((screen.frame.width * scale).rounded()))
            let height = max(1, Int((screen.frame.height * scale).rounded()))
            return WallpaperCanvas(width: width, height: height)
        }
        #endif

        return .defaultMacBook
    }
}

public enum WallpaperLayoutStyle: String, CaseIterable, Identifiable, Sendable {
    case grid
    case horizontal

    public var id: String {
        rawValue
    }
}

public struct WallpaperSettings: Sendable {
    public var latitude: Double
    public var tileCount: Int
    public var latitudeSpan: Double
    public var longitudeSpan: Double
    public var imageSize: Int
    public var requestedDate: Date
    public var fallbackDays: Int
    public var layer: GIBSLayer
    public var canvas: WallpaperCanvas
    public var layoutStyle: WallpaperLayoutStyle
    public var outputURL: URL

    public init(
        latitude: Double,
        tileCount: Int = 8,
        latitudeSpan: Double = 6,
        longitudeSpan: Double = 10,
        imageSize: Int = 512,
        requestedDate: Date = Date(),
        fallbackDays: Int = 3,
        layer: GIBSLayer = .viirsSNPPTrueColor,
        canvas: WallpaperCanvas = .defaultMacBook,
        layoutStyle: WallpaperLayoutStyle = .grid,
        outputURL: URL = WallpaperSettings.defaultOutputURL()
    ) {
        self.latitude = latitude
        self.tileCount = tileCount
        self.latitudeSpan = latitudeSpan
        self.longitudeSpan = longitudeSpan
        self.imageSize = imageSize
        self.requestedDate = requestedDate
        self.fallbackDays = fallbackDays
        self.layer = layer
        self.canvas = canvas
        self.layoutStyle = layoutStyle
        self.outputURL = outputURL
    }

    public static func defaultOutputURL() -> URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.homeDirectoryForCurrentUser

        return appSupport
            .appendingPathComponent("LatitudePaper", isDirectory: true)
            .appendingPathComponent("wallpaper.jpg")
    }
}

public struct WallpaperResult: Sendable {
    public var outputURL: URL
    public var tiles: [SatelliteImageTile]
    public var generatedAt: Date

    public init(outputURL: URL, tiles: [SatelliteImageTile], generatedAt: Date) {
        self.outputURL = outputURL
        self.tiles = tiles
        self.generatedAt = generatedAt
    }
}
