// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_INCLUDE_TENCENT_RTC_SDK_LITEAV_PLUGIN_H_
#define SDK_TRTC_FLUTTER_WINDOWS_INCLUDE_TENCENT_RTC_SDK_LITEAV_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter_plugin_registrar.h>
#include <flutter_texture_registrar.h>

#include <cstdint>
#include <memory>
#include <string>
#include <unordered_map>

#include "base_plugin.h"
#include "flutter_event_bus.h"

#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FLUTTER_PLUGIN_EXPORT __declspec(dllimport)
#endif

#if defined(__cplusplus)
extern "C" {
#endif

FLUTTER_PLUGIN_EXPORT void LiteavPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

#if defined(__cplusplus)
}
#endif

namespace liteav {
namespace trtc {

class LiteAVPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar,
                                    FlutterDesktopTextureRegistrarRef texture_registrar);

  explicit LiteAVPlugin(FlutterDesktopTextureRegistrarRef texture_registrar);
  ~LiteAVPlugin() override;

  LiteAVPlugin(const LiteAVPlugin&) = delete;
  LiteAVPlugin& operator=(const LiteAVPlugin&) = delete;

  void HandleMethodCall(const flutter::MethodCall<flutter::EncodableValue>& method_call,
                        std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

 private:
  void OnAttachedToEngine(flutter::BinaryMessenger* messenger);
  void DetachAndCleanup();
  void RegisterSubPlugin(std::unique_ptr<BasePlugin> sub_plugin);

  FlutterDesktopTextureRegistrarRef texture_registrar_ = nullptr;

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> main_method_channel_;

  std::unordered_map<std::string, std::unique_ptr<BasePlugin>> sub_plugins_;

  std::unique_ptr<FlutterEventBus> main_event_bus_;
};

}  // namespace trtc
}  // namespace liteav

#endif  // SDK_TRTC_FLUTTER_WINDOWS_INCLUDE_TENCENT_RTC_SDK_LITEAV_PLUGIN_H_
