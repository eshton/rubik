// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CubeRender",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "CubeRender", targets: ["CubeRender"]),
    ],
    dependencies: [
        .package(path: "../CubeKit"),
    ],
    targets: [
        .target(name: "CubeRender", dependencies: ["CubeKit"]),
        .testTarget(name: "CubeRenderTests", dependencies: ["CubeRender", "CubeKit"]),
    ]
)
