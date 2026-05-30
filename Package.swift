// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LatitudeWall",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "LatitudeWallCore",
            targets: ["LatitudeWallCore"]
        ),
        .executable(
            name: "LatitudeWallCLI",
            targets: ["LatitudeWallCLI"]
        ),
        .executable(
            name: "LatitudeWallMenuBar",
            targets: ["LatitudeWallMenuBar"]
        )
    ],
    targets: [
        .target(
            name: "LatitudeWallCore"
        ),
        .executableTarget(
            name: "LatitudeWallCLI",
            dependencies: ["LatitudeWallCore"]
        ),
        .executableTarget(
            name: "LatitudeWallMenuBar",
            dependencies: ["LatitudeWallCore"]
        ),
        .testTarget(
            name: "LatitudeWallCoreTests",
            dependencies: ["LatitudeWallCore"]
        )
    ]
)
