import Foundation

public struct LongitudeSampler: Sendable {
    public init() {}

    public func sampleLongitudes(count: Int) throws -> [Double] {
        guard count > 0 else {
            throw LatitudePaperError.invalidTileCount(count)
        }

        let step = 360.0 / Double(count)
        return (0..<count).map { index in
            -180.0 + (Double(index) * step) + (step / 2.0)
        }
    }

    public func bounds(
        latitude: Double,
        longitude: Double,
        latitudeSpan: Double,
        longitudeSpan: Double
    ) throws -> GeoBounds {
        guard (-90.0...90.0).contains(latitude) else {
            throw LatitudePaperError.invalidLatitude(latitude)
        }

        let halfLatitude = latitudeSpan / 2.0
        let halfLongitude = longitudeSpan / 2.0

        let minLatitude = max(-90.0, latitude - halfLatitude)
        let maxLatitude = min(90.0, latitude + halfLatitude)
        let minLongitude = max(-180.0, longitude - halfLongitude)
        let maxLongitude = min(180.0, longitude + halfLongitude)

        return GeoBounds(
            minLongitude: minLongitude,
            minLatitude: minLatitude,
            maxLongitude: maxLongitude,
            maxLatitude: maxLatitude
        )
    }
}
