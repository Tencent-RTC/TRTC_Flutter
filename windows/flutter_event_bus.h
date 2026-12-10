// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_FLUTTER_EVENT_BUS_H_
#define SDK_TRTC_FLUTTER_WINDOWS_FLUTTER_EVENT_BUS_H_

#include <windows.h>

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/event_channel.h>
#include <flutter/event_sink.h>

#include <memory>
#include <mutex>
#include <string>
#include <vector>

namespace liteav {
namespace trtc {

class FlutterEventBus {
 public:
  explicit FlutterEventBus(std::string channel_name);
  ~FlutterEventBus();

  FlutterEventBus(const FlutterEventBus&) = delete;
  FlutterEventBus& operator=(const FlutterEventBus&) = delete;

  void Init(flutter::BinaryMessenger* messenger);
  void Dispose();

  void Post(flutter::EncodableMap event);

 private:
  void Drain();

  static LRESULT CALLBACK MessageWndProc(HWND hwnd, UINT msg, WPARAM wparam, LPARAM lparam);

  std::string channel_name_;

  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> event_channel_;
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> event_sink_;

  HWND message_window_ = nullptr;
  std::mutex pending_mutex_;
  std::vector<flutter::EncodableMap> pending_events_;
};

}  // namespace trtc
}  // namespace liteav

#endif  // SDK_TRTC_FLUTTER_WINDOWS_FLUTTER_EVENT_BUS_H_
