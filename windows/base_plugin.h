// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_BASE_PLUGIN_H_
#define SDK_TRTC_FLUTTER_WINDOWS_BASE_PLUGIN_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_call.h>
#include <flutter/method_result.h>

#include <memory>
#include <string>

namespace liteav {
namespace trtc {

class BasePlugin {
 public:
  BasePlugin() = default;
  virtual ~BasePlugin() = default;

  BasePlugin(const BasePlugin&) = delete;
  BasePlugin& operator=(const BasePlugin&) = delete;
  BasePlugin(BasePlugin&&) = delete;
  BasePlugin& operator=(BasePlugin&&) = delete;

  virtual void OnAttachedToEngine(flutter::BinaryMessenger* messenger) {}

  virtual void OnDetachedFromEngine() {}

  virtual void HandleMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) = 0;

  virtual std::string GetPluginName() { return std::string(); }
};

}  // namespace trtc
}  // namespace liteav

#endif  // SDK_TRTC_FLUTTER_WINDOWS_BASE_PLUGIN_H_
