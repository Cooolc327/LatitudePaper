import Foundation

public final class WallpaperPipeline {
    private let sampler: LongitudeSampler
    private let client: GIBSClient
    private let composer: WallpaperComposer

    public init(
        sampler: LongitudeSampler = LongitudeSampler(),
        client: GIBSClient = GIBSClient(),
        composer: WallpaperComposer = WallpaperComposer()
    ) {
        self.sampler = sampler
        self.client = client
        self.composer = composer
    }

    public func generate(settings: WallpaperSettings) async throws -> WallpaperResult {
        let longitudes = try sampler.sampleLongitudes(count: settings.tileCount)
        var tiles: [SatelliteImageTile] = []
        tiles.reserveCapacity(longitudes.count)

        for longitude in longitudes {
            let bounds = try sampler.bounds(
                latitude: settings.latitude,
                longitude: longitude,
                latitudeSpan: settings.latitudeSpan,
                longitudeSpan: settings.longitudeSpan
            )

            let tile = try await client.fetchBestAvailableImage(
                layer: settings.layer,
                bounds: bounds,
                centerLongitude: longitude,
                requestedDate: settings.requestedDate,
                fallbackDays: settings.fallbackDays,
                imageSize: settings.imageSize
            )

            tiles.append(tile)
        }

        let outputURL = try composer.compose(
            tiles: tiles,
            canvas: settings.canvas,
            layoutStyle: settings.layoutStyle,
            outputURL: settings.outputURL
        )

        return WallpaperResult(outputURL: outputURL, tiles: tiles, generatedAt: Date())
    }

    @MainActor
    public func generateAndSet(settings: WallpaperSettings) async throws -> WallpaperResult {
        let result = try await generate(settings: settings)
        try WallpaperSetter().setDesktopImage(result.outputURL)
        return result
    }
}
