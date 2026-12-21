// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PhotoFilterCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "PhotoFilterCore", targets: ["PhotoFilterCore"])],
    targets: [
        .target(name: "PhotoFilterCore"),
        .testTarget(name: "PhotoFilterCoreTests", dependencies: ["PhotoFilterCore"])
    ]
)
