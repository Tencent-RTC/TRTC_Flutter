// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import Foundation

func existsInPackage(_ path: String) -> Bool {
    let root = URL(fileURLWithPath: Context.packageDirectory, isDirectory: true)
    return FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path)
}

let flutterFrameworkAvailable = existsInPackage("../FlutterFramework/Package.swift")

var packageDependencies: [Package.Dependency] = [
    .package(url: "https://github.com/Tencent-RTC/TXCustomBeautyProcesserPlugin_SwiftPM.git", exact: "1.0.2"),
]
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

let localLiteAVSDK = ["TXLiteAVSDK_Professional", "TXLiteAVSDK_TRTC"].first {
    existsInPackage("Frameworks/\($0).xcframework")
}

if let localLiteAVSDK {
    let frameworks = [localLiteAVSDK, "TXSoundTouch", "TXFFmpeg"]
    liteavDependencies = frameworks.map { .target(name: $0) }
    localBinaryTargets = frameworks.map { .binaryTarget(name: $0, path: "Frameworks/\($0).xcframework") }
    // Mirror the vendored-frameworks branch of tencent_rtc_sdk.podspec.
    linkerSettings += [
        .linkedFramework("AVFoundation"),
        .linkedFramework("AssetsLibrary"),
        .linkedFramework("CoreMotion"),
        .linkedFramework("SystemConfiguration"),
        .linkedFramework("GLKit"),
        .linkedFramework("CoreServices"),
        .linkedFramework("ReplayKit"),
        .linkedFramework("AudioToolbox"),
        .linkedFramework("VideoToolbox"),
        .linkedFramework("AVKit"),
        .linkedFramework("CoreML"),
        .linkedLibrary("c++"),
        .linkedLibrary("resolv"),
        .linkedLibrary("sqlite3"),
        .linkedLibrary("z"),
    ]
} else {
    packageDependencies.append(.package(url: "https://github.com/Tencent-RTC/Professional_SwiftPM.git", exact: "13.6.21648"))
    liteavDependencies = [.product(name: "Professional_SwiftPM", package: "Professional_SwiftPM")]
}

var targetDependencies: [Target.Dependency] = liteavDependencies

if flutterFrameworkAvailable {
    packageDependencies.append(.package(name: "FlutterFramework", path: "../FlutterFramework"))
    targetDependencies.append(.product(name: "FlutterFramework", package: "FlutterFramework"))
}

let package = Package(
    name: "tencent_rtc_sdk",
    platforms: [
        .iOS("12.0"),
    ],
    products: [
        .library(name: "tencent-rtc-sdk", targets: ["tencent_rtc_sdk"]),
    ],
    dependencies: packageDependencies,
    targets: [
        .target(
            name: "tencent_rtc_sdk_beauty",
            dependencies: [
                .product(name: "TXCustomBeautyProcesserPlugin", package: "TXCustomBeautyProcesserPlugin_SwiftPM"),
            ] + liteavDependencies,
            path: "Sources/tencent_rtc_sdk"
        ),
        .target(
            name: "tencent_rtc_sdk",
            dependencies: targetDependencies + [.target(name: "tencent_rtc_sdk_beauty")],
            path: "Sources/tencent_rtc_sdk_core",
            publicHeadersPath: "include",
            cxxSettings: [.unsafeFlags(["-std=c++17"])],
            linkerSettings: linkerSettings
        ),
    ] + localBinaryTargets
)
