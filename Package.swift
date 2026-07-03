// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WorkoutAudioKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "WorkoutAudioKit", targets: ["WorkoutAudioKit"]),
    ],
    targets: [
        .target(name: "WorkoutAudioKit"),
        .testTarget(name: "WorkoutAudioKitTests", dependencies: ["WorkoutAudioKit"]),
    ]
)
