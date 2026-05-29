// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Timebar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "TimebarCore", targets: ["TimebarCore"]),
        .executable(name: "Timebar", targets: ["Timebar"]),
    ],
    targets: [
        .target(
            name: "TimebarCore",
            path: "Sources/TimebarCore"
        ),
        .executableTarget(
            name: "Timebar",
            dependencies: ["TimebarCore"],
            path: "Sources/TimebarApp"
        ),
        .testTarget(
            name: "TimebarCoreTests",
            dependencies: ["TimebarCore"],
            path: "Tests/TimebarCoreTests"
        ),
        .testTarget(
            name: "TimebarAppTests",
            dependencies: ["Timebar", "TimebarCore"],
            path: "Tests/TimebarAppTests"
        ),
    ]
)
