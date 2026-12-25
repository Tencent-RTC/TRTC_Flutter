// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_PLUGIN_H_
#define SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_PLUGIN_H_

#include <flutter/binary_messenger.h>
#include <flutter_texture_registrar.h>

#include <cstdint>
#include <memory>
#include <string>

#include "../base_plugin.h"
#include "../flutter_event_bus.h"
#include "../texture/texture_manager.h"

namespace liteav {
namespace trtc {

class TRTCPlugin : public BasePlugin {
 public:
  TRTCPlugin(FlutterDesktopTextureRegistrarRef texture_registrar, FlutterEventBus* event_bus);
  ~TRTCPlugin() override;

  TRTCPlugin(const TRTCPlugin&) = delete;
  TRTCPlugin& operator=(const TRTCPlugin&) = delete;
  TRTCPlugin(TRTCPlugin&&) = delete;
  TRTCPlugin& operator=(TRTCPlugin&&) = delete;

  std::string GetPluginName() override;
  void OnAttachedToEngine(flutter::BinaryMessenger* messenger) override;
  void OnDetachedFromEngine() override;
  void HandleMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) override;

 private:
  static void OnNativeRenderEvent(void* plugin_instance,
                                  int64_t view_id,
                                  int width,
                                  int height,
                                  int fill_mode);

  FlutterDesktopTextureRegistrarRef texture_registrar_ = nullptr;
  FlutterEventBus* event_bus_ = nullptr;

  std::unique_ptr<TextureManager> texture_manager_;
};

}  // namespace trtc
}  // namespace liteav

#endif  // SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_PLUGIN_H_
