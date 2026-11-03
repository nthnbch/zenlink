// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ZenLink",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "ZenLink", targets: ["ZenLink"]),
    ],
    targets: [
        // Pure URL-cleaning logic, no UI, fully unit-tested.
        .target(name: "ZenLinkCore"),
        // The menu bar application.
        .executableTarget(name: "ZenLink", dependencies: ["ZenLinkCore"]),
        .testTarget(name: "ZenLinkCoreTests", dependencies: ["ZenLinkCore"]),
    ]
)
