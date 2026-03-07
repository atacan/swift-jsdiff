// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "JSDiffExamples",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "JSDiffExamples", targets: ["JSDiffExamples"])
    ],
    dependencies: [
        .package(path: "../")
    ],
    targets: [
        .target(
            name: "JSDiffExamples",
            dependencies: [
                .product(name: "JSDiff", package: "JSDiff")
            ]
        ),
    ]
)