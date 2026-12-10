// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import Foundation

func existsInPackage(_ path: String) -> Bool {
    let root = URL(fileURLWithPath: Context.packageDirectory, isDirectory: true)
    return FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path)
}

let flutterFrameworkAvailable = existsInPackage("../FlutterFramework/Package.swift")

var packageDependencies: [Package.Dependency] = []
let liteavDependencies: [Target.Dependency]
var localBinaryTargets: [Target] = []
var linkerSettings: [LinkerSetting] = [
    .linkedFramework("CoreVideo"),
    .linkedFramework("CoreMedia"),
    .linkedFramework("CoreFoundation"),
    .linkedFramework("CoreGraphics"),
    .linkedFramework("ImageIO"),
    .linkedFramework("Accelerate"),
    .linkedFramework("MetalKit"),
    .linkedFramework("MetalPerformanceShaders"),
]

if existsInPackage("Frameworks/TXLiteAVSDK_TRTC_Mac.xcframework") {
    liteavDependencies = [
        .target(name: "TXLiteAVSDK_TRTC_Mac"),
        .target(name: "TXSoundTouch"),
        .target(name: "TXFFmpeg"),
    ]
    localBinaryTargets = [
        .binaryTarget(name: "TXLiteAVSDK_TRTC_Mac", path: "Frameworks/TXLiteAVSDK_TRTC_Mac.xcframework"),
        .binaryTarget(name: "TXSoundTouch", path: "Frameworks/TXSoundTouch.xcframework"),
        .binaryTarget(name: "TXFFmpeg", path: "Frameworks/TXFFmpeg.xcframework"),
    ]
    // Mirror TRTC_Mac_SwiftPM's linker settings for the local binary-target branch.
    linkerSettings += [
        .linkedFramework("AudioUnit"),
        .linkedFramework("OpenAL"),
        .linkedFramework("Metal"),
        .linkedFramework("OpenGL"),
        .linkedFramework("SystemConfiguration"),
        .linkedLibrary("c++"),
        .linkedLibrary("resolv"),
        .linkedLibrary("bz2"),
        .linkedLibrary("lzma"),
    ]
} else {
    packageDependencies.append(.package(url: "https://github.com/Tencent-RTC/TRTC_Mac_SwiftPM.git", exact: "13.6.21648"))
    liteavDependencies = [.product(name: "TRTC_Mac_SwiftPM", package: "TRTC_Mac_SwiftPM")]
}

var targetDependencies: [Target.Dependency] = liteavDependencies

if flutterFrameworkAvailable {
    packageDependencies.append(.package(name: "FlutterFramework", path: "../FlutterFramework"))
    targetDependencies.append(.product(name: "FlutterFramework", package: "FlutterFramework"))
}

let package = Package(
    name: "tencent_rtc_sdk",
    platforms: [
        .macOS("10.13"),
    ],
    products: [
        .library(name: "tencent-rtc-sdk", targets: ["tencent_rtc_sdk"]),
    ],
    dependencies: packageDependencies,
    targets: [
        .target(
            name: "tencent_rtc_sdk",
            dependencies: targetDependencies,
            path: "Sources/tencent_rtc_sdk_core",
            publicHeadersPath: "include",
            cxxSettings: [.unsafeFlags(["-std=c++17"])],
            linkerSettings: linkerSettings
        ),
    ] + localBinaryTargets
)
