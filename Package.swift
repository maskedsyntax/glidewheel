// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Glidewheel",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "GlidewheelCore"),
        .executableTarget(name: "Glidewheel", dependencies: ["GlidewheelCore"]),
        .testTarget(name: "GlidewheelTests", dependencies: ["GlidewheelCore"]),
    ]
)
