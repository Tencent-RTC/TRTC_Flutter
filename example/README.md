# api_example

A new Flutter project.

## iOS / macOS：使用 Swift Package Manager

Apple 平台使用 SPM，不需要安装 CocoaPods。使用 Flutter 3.29.x 时，在 `example` 目录下运行：

```sh
export FLUTTER_SWIFT_PACKAGE_MANAGER=true
flutter pub get
flutter build ios --no-codesign
flutter build macos
```

也可以一次性运行 `flutter config --enable-swift-package-manager`，代替每个终端中的 `export`。从 Xcode 开发时，先执行上述 `flutter pub get` 生成本地插件包，再打开 `ios/Runner.xcworkspace` 或 `macos/Runner.xcworkspace`。

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
