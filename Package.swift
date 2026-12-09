// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Kakemono",
    defaultLocalization: "ja",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "KakemonoCore", targets: ["KakemonoCore"]),
        .executable(name: "Kakemono", targets: ["Kakemono"]),
    ],
    targets: [
        .target(name: "KakemonoCore"),
        .executableTarget(name: "Kakemono", dependencies: ["KakemonoCore"]),
        .testTarget(name: "KakemonoCoreTests", dependencies: ["KakemonoCore"]),
    ]
)
