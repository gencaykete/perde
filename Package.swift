// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Perde",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PerdeCore"),
        .executableTarget(name: "Perde", dependencies: ["PerdeCore"]),
        .testTarget(name: "PerdeCoreTests", dependencies: ["PerdeCore"]),
    ],
    swiftLanguageModes: [.v5]
)
