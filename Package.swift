// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "JSDiff",
    platforms: [
        .macOS(.v11),
        .iOS(.v12),
        .tvOS(.v12),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "JSDiff",
            targets: ["JSDiff"]
        ),
    ],
    targets: [
        .target(
            name: "JSDiff",
            resources: [
                .copy("Resources/diff.min.js"),
                .copy("Resources/LICENSE")
            ]
        ),
        .testTarget(
            name: "JSDiffTests",
            dependencies: ["JSDiff"]
        ),
    ]
)