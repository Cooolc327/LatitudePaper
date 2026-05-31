import XCTest
@testable import LatitudePaperCore

final class LongitudeSamplerTests: XCTestCase {
    func testSamplesRequestedCount() throws {
        let sampler = LongitudeSampler()
        let samples = try sampler.sampleLongitudes(count: 8)

        XCTAssertEqual(samples.count, 8)
        XCTAssertEqual(samples.first, -157.5, accuracy: 0.001)
        XCTAssertEqual(samples.last, 157.5, accuracy: 0.001)
    }

    func testBoundsClampLatitude() throws {
        let sampler = LongitudeSampler()
        let bounds = try sampler.bounds(
            latitude: 88,
            longitude: 120,
            latitudeSpan: 10,
            longitudeSpan: 10
        )

        XCTAssertEqual(bounds.minLatitude, 83, accuracy: 0.001)
        XCTAssertEqual(bounds.maxLatitude, 90, accuracy: 0.001)
    }

    func testInvalidLatitudeThrows() {
        let sampler = LongitudeSampler()

        XCTAssertThrowsError(
            try sampler.bounds(
                latitude: 91,
                longitude: 0,
                latitudeSpan: 10,
                longitudeSpan: 10
            )
        )
    }
}
