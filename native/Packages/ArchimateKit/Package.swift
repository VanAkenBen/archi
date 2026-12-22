// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ArchimateKit",
    platforms: [.macOS(.v27)],
    products: [
        .library(name: "ArchimateModel", targets: ["ArchimateModel"]),
        .library(name: "ArchimateIO", targets: ["ArchimateIO"]),
        .library(name: "ArchimateRendering", targets: ["ArchimateRendering"]),
        .library(name: "ArchimateCanvas", targets: ["ArchimateCanvas"]),
        .library(name: "ArchimateFeatures", targets: ["ArchimateFeatures"]),
        .executable(name: "archimate", targets: ["archimate"]),
    ],
    dependencies: [
        // The only third-party package: Apple's, Apache 2.0 (spec FND-01).
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.8.0"),
    ],
    targets: [
        // Model, IO and Rendering import neither AppKit nor SwiftUI, so an iPad app stays possible (D-1).
        .target(name: "ArchimateModel"),
        .target(name: "ArchimateIO", dependencies: ["ArchimateModel"]),
        .target(name: "ArchimateRendering", dependencies: ["ArchimateModel"]),
        .target(name: "ArchimateCanvas", dependencies: ["ArchimateRendering"]),
        .target(name: "ArchimateFeatures", dependencies: ["ArchimateIO", "ArchimateRendering"]),
        .executableTarget(
            name: "archimate",
            dependencies: [
                "ArchimateModel", "ArchimateIO", "ArchimateRendering", "ArchimateFeatures",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        .testTarget(name: "ArchimateModelTests", dependencies: ["ArchimateModel"]),
        .testTarget(name: "ArchimateCanvasTests", dependencies: ["ArchimateCanvas"]),
    ]
)
