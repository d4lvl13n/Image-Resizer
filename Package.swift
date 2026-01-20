// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SmartWebP",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "SmartWebP",
            targets: ["SmartWebP"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Models",
            dependencies: [],
            path: "Sources/ImageBatchWebPConverter/Models"
        ),
        .target(
            name: "Utils",
            dependencies: ["Models"],
            path: "Sources/ImageBatchWebPConverter/Utils"
        ),
        .target(
            name: "Components",
            dependencies: ["Utils", "Models"],
            path: "Sources/ImageBatchWebPConverter/Components"
        ),
        .executableTarget(
            name: "SmartWebP",
            dependencies: ["Models", "Utils", "Components"],
            path: "Sources/ImageBatchWebPConverter",
            exclude: ["Models", "Utils", "Components", "Resources/Info.plist"],
            resources: [
                .copy("Resources/cwebp"),
                .copy("Resources/AppIcon.icns")
            ]
        )
    ]
) 