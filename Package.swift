// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TimeClock",
    platforms: [.macOS(.v13)],
    targets: [
        // CSV log, free of UI so the tests can use it.
        .target(name: "TimeClockKit", path: "Sources/TimeClockKit"),
        .executableTarget(name: "TimeClock", dependencies: ["TimeClockKit"], path: "Sources/TimeClock"),
        .testTarget(name: "TimeClockKitTests", dependencies: ["TimeClockKit"], path: "Tests/TimeClockKitTests"),
    ]
)
