require "yaml"
require "ostruct"
project = OpenStruct.new YAML.load_file("../pubspec.yaml")

Pod::Spec.new do |s|
  s.name             = 'tencent_rtc_sdk'
  s.version          = project.version
  s.summary          = '腾讯云实时音视频 Flutter 插件'
  s.description      = project.description
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }

  s.source_files = 'tencent_rtc_sdk/Sources/tencent_rtc_sdk_core/**/*.{h,mm}',
                   'tencent_rtc_sdk/Sources/tencent_rtc_sdk/**/*.swift'
  s.swift_version = '5.0'

  s.public_header_files = 'tencent_rtc_sdk/Sources/tencent_rtc_sdk_core/include/**/*.h'

  s.static_framework = true

  s.frameworks = 'CoreVideo', 'CoreMedia', 'CoreFoundation',
                 'CoreGraphics', 'ImageIO', 'Accelerate', 'MetalKit', 'MetalPerformanceShaders'

  s.ios.deployment_target = '12.0'
  s.ios.dependency 'Flutter'
  local_liteav_sdk = ['TXLiteAVSDK_Professional', 'TXLiteAVSDK_TRTC'].find do |name|
    File.exist?("tencent_rtc_sdk/Frameworks/#{name}.xcframework")
  end

  if local_liteav_sdk
    s.ios.vendored_frameworks = "tencent_rtc_sdk/Frameworks/#{local_liteav_sdk}.xcframework",
                                'tencent_rtc_sdk/Frameworks/TXSoundTouch.xcframework',
                                'tencent_rtc_sdk/Frameworks/TXFFmpeg.xcframework'
    s.ios.framework = 'AVFoundation', 'AssetsLibrary', 'CoreMotion', 'SystemConfiguration',
                      'GLKit', 'CoreServices', 'ReplayKit', 'AudioToolbox', 'VideoToolbox', 'AVKit'
    s.ios.weak_frameworks = 'CoreML'
    s.library = 'c++', 'resolv', 'sqlite3', 'z'
  else
    s.ios.dependency 'TXLiteAVSDK_Professional', '13.6.21648'
  end
  s.ios.dependency 'TXCustomBeautyProcesserPlugin', '1.0.2'
  s.ios.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386'
  }
end
