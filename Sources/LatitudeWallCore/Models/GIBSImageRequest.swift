import Foundation

public struct GIBSImageRequest: Sendable {
    public var layer: GIBSLayer
    public var bounds: GeoBounds
    public var date: Date
    public var width: Int
    public var height: Int
    public var format: String

    public init(
        layer: GIBSLayer,
        bounds: GeoBounds,
        date: Date,
        width: Int = 512,
        height: Int = 512,
        format: String = "image/jpeg"
    ) {
        self.layer = layer
        self.bounds = bounds
        self.date = date
        self.width = width
        self.height = height
        self.format = format
    }
}
