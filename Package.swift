// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "OnTask",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "OnTask", path: "Sources/OnTask")
    ]
)
