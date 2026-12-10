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

  s.source_files = 'tencent_rtc_sdk/Sources/tencent_rtc_sdk_core/**/*.{h,mm}'

  s.public_header_files = 'tencent_rtc_sdk/Sources/tencent_rtc_sdk_core/include/**/*.h'

  s.static_framework = true

  s.frameworks = 'CoreVideo', 'CoreMedia', 'CoreFoundation',
                 'CoreGraphics', 'ImageIO', 'Accelerate', 'MetalKit', 'MetalPerformanceShaders'

  s.osx.deployment_target = '10.11'
  s.osx.dependency 'FlutterMacOS'
  if File.exist?('tencent_rtc_sdk/Frameworks/TXLiteAVSDK_TRTC_Mac.xcframework')
    s.osx.vendored_frameworks = 'tencent_rtc_sdk/Frameworks/TXLiteAVSDK_TRTC_Mac.xcframework',
                                'tencent_rtc_sdk/Frameworks/TXSoundTouch.xcframework',
                                'tencent_rtc_sdk/Frameworks/TXFFmpeg.xcframework'
  else
    s.osx.dependency 'TXLiteAVSDK_TRTC_Mac', '13.6.21648'
  end
  s.osx.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
