// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MacEnhancer",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "MacEnhancer",
            targets: ["MacEnhancer"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "MacEnhancer",
            dependencies: [],
            path: "Sources",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "MacEnhancerTests",
            dependencies: ["MacEnhancer"],
            path: "Tests"
        )
    ]
)
