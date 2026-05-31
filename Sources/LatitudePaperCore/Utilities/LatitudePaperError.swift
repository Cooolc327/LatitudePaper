import Foundation

public enum LatitudePaperError: LocalizedError {
    case invalidLatitude(Double)
    case invalidTileCount(Int)
    case invalidURL
    case httpStatus(Int)
    case imageDecodeFailed
    case noImageFound([String])
    case noImageFoundWithErrors([String])
    case composeFailed

    public var errorDescription: String? {
        switch self {
        case .invalidLatitude(let latitude):
            return "Latitude must be between -90 and 90. Got \(latitude)."
        case .invalidTileCount(let count):
            return "Tile count must be greater than zero. Got \(count)."
        case .invalidURL:
            return "Could not build a valid NASA GIBS URL."
        case .httpStatus(let statusCode):
            return "NASA GIBS returned HTTP \(statusCode)."
        case .imageDecodeFailed:
            return "The downloaded response was not a readable image."
        case .noImageFound(let attempts):
            return "No usable image was found. Attempted dates: \(attempts.joined(separator: ", "))."
        case .noImageFoundWithErrors(let attempts):
            return "No usable image was found. Attempts: \(attempts.joined(separator: " | "))."
        case .composeFailed:
            return "Could not compose the wallpaper image."
        }
    }
}
