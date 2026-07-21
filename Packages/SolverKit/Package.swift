// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SolverKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "SolverKit", targets: ["SolverKit"]),
    ],
    dependencies: [
        .package(path: "../CubeKit"),
    ],
    targets: [
        .target(name: "SolverKit", dependencies: ["CubeKit"]),
        .testTarget(name: "SolverKitTests", dependencies: ["SolverKit", "CubeKit"]),
    ]
)
