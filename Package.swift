// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "JSDiff",
    platforms: [
        .macOS(.v12),
        .iOS(.v15),
        .tvOS(.v15),
        .watchOS(.v8),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "JSDiff",
            targets: ["JSDiff"]
        ),
        .library(
            name: "JSDiffUI",
            targets: ["JSDiffUI"]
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
        .target(
            name: "JSDiffUI",
            dependencies: ["JSDiff"]
        ),
        .testTarget(
            name: "JSDiffTests",
            dependencies: ["JSDiff", "JSDiffUI"]
        ),
    ]
)