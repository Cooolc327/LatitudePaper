// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LatitudePaper",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "LatitudePaperCore",
            targets: ["LatitudePaperCore"]
        ),
        .executable(
            name: "LatitudePaperCLI",
            targets: ["LatitudePaperCLI"]
        ),
        .executable(
            name: "LatitudePaperMenuBar",
            targets: ["LatitudePaperMenuBar"]
        )
    ],
    targets: [
        .target(
            name: "LatitudePaperCore"
        ),
        .executableTarget(
            name: "LatitudePaperCLI",
            dependencies: ["LatitudePaperCore"]
        ),
        .executableTarget(
            name: "LatitudePaperMenuBar",
            dependencies: ["LatitudePaperCore"]
        ),
        .testTarget(
            name: "LatitudePaperCoreTests",
            dependencies: ["LatitudePaperCore"]
        )
    ]
)
