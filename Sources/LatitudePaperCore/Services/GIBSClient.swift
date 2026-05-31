import AppKit
import Foundation

public final class GIBSClient {
    private let session: URLSession
    private let endpoint: URL

    public init(
        session: URLSession = .shared,
        endpoint: URL = URL(string: "https://gibs.earthdata.nasa.gov/wms/epsg4326/best/wms.cgi")!
    ) {
        self.session = session
        self.endpoint = endpoint
    }

    public func makeURL(for request: GIBSImageRequest) throws -> URL {
        guard var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false) else {
            throw LatitudePaperError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "SERVICE", value: "WMS"),
            URLQueryItem(name: "REQUEST", value: "GetMap"),
            URLQueryItem(name: "VERSION", value: "1.1.1"),
            URLQueryItem(name: "LAYERS", value: request.layer.rawValue),
            URLQueryItem(name: "STYLES", value: ""),
            URLQueryItem(name: "SRS", value: "EPSG:4326"),
            URLQueryItem(name: "BBOX", value: request.bounds.wmsBBox),
            URLQueryItem(name: "WIDTH", value: "\(request.width)"),
            URLQueryItem(name: "HEIGHT", value: "\(request.height)"),
            URLQueryItem(name: "FORMAT", value: request.format),
            URLQueryItem(name: "TIME", value: DateFormatting.gibsDayString(from: request.date))
        ]

        guard let url = components.url else {
            throw LatitudePaperError.invalidURL
        }

        return url
    }

    public func fetchImage(for request: GIBSImageRequest) async throws -> Data {
        let url = try makeURL(for: request)
        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw LatitudePaperError.httpStatus(httpResponse.statusCode)
        }

        guard NSImage(data: data) != nil else {
            throw LatitudePaperError.imageDecodeFailed
        }

        return data
    }

    public func fetchBestAvailableImage(
        layer: GIBSLayer,
        bounds: GeoBounds,
        centerLongitude: Double,
        requestedDate: Date,
        fallbackDays: Int,
        imageSize: Int
    ) async throws -> SatelliteImageTile {
        var attemptedDates: [String] = []
        var attemptErrors: [String] = []
        let calendar = Calendar(identifier: .gregorian)

        for offset in 0...max(0, fallbackDays) {
            let date = calendar.date(byAdding: .day, value: -offset, to: requestedDate) ?? requestedDate
            let dayString = DateFormatting.gibsDayString(from: date)
            attemptedDates.append(dayString)

            let request = GIBSImageRequest(
                layer: layer,
                bounds: bounds,
                date: date,
                width: imageSize,
                height: imageSize
            )
            let requestURL = (try? makeURL(for: request).absoluteString) ?? "invalid-url"

            do {
                let data = try await fetchImage(for: request)
                return SatelliteImageTile(
                    data: data,
                    bounds: bounds,
                    centerLongitude: centerLongitude,
                    date: date,
                    layer: layer
                )
            } catch {
                attemptErrors.append("\(dayString): \(error.localizedDescription) [\(requestURL)]")
                continue
            }
        }

        if !attemptErrors.isEmpty {
            throw LatitudePaperError.noImageFoundWithErrors(attemptErrors)
        }

        throw LatitudePaperError.noImageFound(attemptedDates)
    }
}
