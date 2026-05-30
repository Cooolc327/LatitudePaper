import Foundation

public struct GeoBounds: Equatable, Sendable {
    public var minLongitude: Double
    public var minLatitude: Double
    public var maxLongitude: Double
    public var maxLatitude: Double

    public init(
        minLongitude: Double,
        minLatitude: Double,
        maxLongitude: Double,
        maxLatitude: Double
    ) {
        self.minLongitude = minLongitude
        self.minLatitude = minLatitude
        self.maxLongitude = maxLongitude
        self.maxLatitude = maxLatitude
    }

    public var wmsBBox: String {
        [
            minLongitude.gibsCoordinateString,
            minLatitude.gibsCoordinateString,
            maxLongitude.gibsCoordinateString,
            maxLatitude.gibsCoordinateString
        ].joined(separator: ",")
    }
}

extension Double {
    var gibsCoordinateString: String {
        String(format: "%.6f", self)
    }
}
