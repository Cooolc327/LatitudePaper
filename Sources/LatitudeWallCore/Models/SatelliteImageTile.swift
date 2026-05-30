import Foundation

public struct SatelliteImageTile: Sendable {
    public var data: Data
    public var bounds: GeoBounds
    public var centerLongitude: Double
    public var date: Date
    public var layer: GIBSLayer

    public init(
        data: Data,
        bounds: GeoBounds,
        centerLongitude: Double,
        date: Date,
        layer: GIBSLayer
    ) {
        self.data = data
        self.bounds = bounds
        self.centerLongitude = centerLongitude
        self.date = date
        self.layer = layer
    }
}
