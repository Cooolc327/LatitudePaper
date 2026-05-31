import AppKit
import Foundation
import ImageIO

public final class WallpaperComposer {
    public init() {}

    public func compose(
        tiles: [SatelliteImageTile],
        canvas: WallpaperCanvas,
        layoutStyle: WallpaperLayoutStyle,
        outputURL: URL
    ) throws -> URL {
        guard !tiles.isEmpty else {
            throw LatitudePaperError.composeFailed
        }

        try FileManager.default.createDirectory(
            at: outputURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: canvas.width,
            height: canvas.height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw LatitudePaperError.composeFailed
        }

        context.setFillColor(CGColor(red: 0.02, green: 0.025, blue: 0.03, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: canvas.width, height: canvas.height))

        let rects = makeTileRects(tileCount: tiles.count, canvas: canvas, layoutStyle: layoutStyle)

        for (tile, rect) in zip(tiles, rects) {
            guard let image = decodeCGImage(from: tile.data) else {
                continue
            }

            let sourceRect = aspectFillRect(
                imageSize: CGSize(width: image.width, height: image.height),
                destination: rect
            )

            context.saveGState()
            context.clip(to: rect)
            context.draw(image, in: sourceRect)
            context.restoreGState()

            context.setStrokeColor(CGColor(red: 0.08, green: 0.09, blue: 0.10, alpha: 1))
            context.setLineWidth(2)
            context.stroke(rect.insetBy(dx: 1, dy: 1))
        }

        guard let outputImage = context.makeImage() else {
            throw LatitudePaperError.composeFailed
        }

        let bitmap = NSBitmapImageRep(cgImage: outputImage)
        guard let jpegData = bitmap.representation(
            using: .jpeg,
            properties: [.compressionFactor: 0.92]
        ) else {
            throw LatitudePaperError.composeFailed
        }

        try jpegData.write(to: outputURL, options: .atomic)
        return outputURL
    }

    private func makeTileRects(
        tileCount: Int,
        canvas: WallpaperCanvas,
        layoutStyle: WallpaperLayoutStyle
    ) -> [CGRect] {
        switch layoutStyle {
        case .horizontal:
            let width = CGFloat(canvas.width) / CGFloat(tileCount)
            return (0..<tileCount).map { index in
                CGRect(
                    x: CGFloat(index) * width,
                    y: 0,
                    width: width,
                    height: CGFloat(canvas.height)
                )
            }

        case .grid:
            let aspectRatio = Double(canvas.width) / Double(canvas.height)
            let columns = max(1, Int(ceil(sqrt(Double(tileCount) * aspectRatio))))
            let rows = max(1, Int(ceil(Double(tileCount) / Double(columns))))
            let tileWidth = CGFloat(canvas.width) / CGFloat(columns)
            let tileHeight = CGFloat(canvas.height) / CGFloat(rows)

            return (0..<tileCount).map { index in
                let column = index % columns
                let row = index / columns
                return CGRect(
                    x: CGFloat(column) * tileWidth,
                    y: CGFloat(rows - row - 1) * tileHeight,
                    width: tileWidth,
                    height: tileHeight
                )
            }
        }
    }

    private func decodeCGImage(from data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    private func aspectFillRect(imageSize: CGSize, destination: CGRect) -> CGRect {
        let scale = max(
            destination.width / imageSize.width,
            destination.height / imageSize.height
        )
        let scaledWidth = imageSize.width * scale
        let scaledHeight = imageSize.height * scale

        return CGRect(
            x: destination.midX - (scaledWidth / 2),
            y: destination.midY - (scaledHeight / 2),
            width: scaledWidth,
            height: scaledHeight
        )
    }
}
