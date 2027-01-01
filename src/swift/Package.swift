// swift-tools-version: 5.9
import Foundation
import PackageDescription

// The repository root, two levels above this manifest; the Osprey archives live in its `.build`.
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().path

// Vigil is an Osprey application. `scripts/build.sh` compiles `src/osprey/` to
// `.build/osprey/<target>/libOspreyApp.a` and its generated header, which the
// `OspreyApp` C target exposes; `swift build` alone cannot build the app.
let package = Package(
    name: "Vigil",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "OspreyNative", targets: ["OspreyNative"]),
        .executable(name: "Vigil", targets: ["VigilApp"]),
    ],
    targets: [
        .target(name: "OspreyNative"),
        .target(
            name: "OspreyApp",
            path: "Sources/OspreyApp",
            linkerSettings: [.unsafeFlags(["-L", "\(root)/.build/osprey/macos"]), .linkedLibrary("OspreyApp")]
        ),
        .executableTarget(name: "VigilApp", dependencies: ["OspreyNative", "OspreyApp"], resources: [.process("Resources")]),
        .testTarget(name: "OspreyNativeTests", dependencies: ["OspreyNative"], path: "Tests", exclude: ["OspreyNativeUITests"], sources: ["OspreyNativeTests", "NativeFixtures"]),
    ]
)
