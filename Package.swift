// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WorkoutAudioKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "WorkoutAudioKit", targets: ["WorkoutAudioKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sphericalwave/AudioClipKit.git", branch: "main"),
    ],
    targets: [
        .target(name: "WorkoutAudioKit", dependencies: ["AudioClipKit"]),
        .testTarget(name: "WorkoutAudioKitTests", dependencies: ["WorkoutAudioKit"]),
    ]
)
