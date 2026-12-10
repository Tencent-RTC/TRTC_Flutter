// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "flutter_event_bus.h"

#include <flutter/event_stream_handler_functions.h>
#include <flutter/standard_method_codec.h>

#include <cstdio>
#include <utility>

namespace liteav {
namespace trtc {

namespace {

const UINT kEventBusMessage = WM_USER + 0x4954;

const wchar_t kMessageWindowClass[] = L"TRTCFlutterEventBusMessageWindow";

}  // namespace

FlutterEventBus::FlutterEventBus(std::string channel_name)
    : channel_name_(std::move(channel_name)) {}

FlutterEventBus::~FlutterEventBus() {
  Dispose();
}

void FlutterEventBus::Init(flutter::BinaryMessenger* messenger) {
  Dispose();

  WNDCLASSW wc = {};
  wc.lpfnWndProc = &FlutterEventBus::MessageWndProc;
  wc.hInstance = GetModuleHandle(nullptr);
  wc.lpszClassName = kMessageWindowClass;
  if (RegisterClassW(&wc) == 0) {
    const DWORD register_error = GetLastError();
    if (register_error != ERROR_CLASS_ALREADY_EXISTS) {
      wchar_t buffer[128];
      swprintf(buffer, sizeof(buffer) / sizeof(buffer[0]),
               L"FlutterEventBus: RegisterClassW failed, GetLastError=%lu\n", register_error);
      OutputDebugStringW(buffer);
    }
  }
  message_window_ = CreateWindowExW(0, kMessageWindowClass, L"", 0, 0, 0, 0, 0, HWND_MESSAGE,
                                    nullptr, GetModuleHandle(nullptr), nullptr);
  if (message_window_) {
    SetLastError(0);
    const LONG_PTR previous =
        SetWindowLongPtrW(message_window_, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(this));
    const DWORD set_error = GetLastError();
    if (previous == 0 && set_error != 0) {
      wchar_t buffer[128];
      swprintf(buffer, sizeof(buffer) / sizeof(buffer[0]),
               L"FlutterEventBus: SetWindowLongPtrW failed, GetLastError=%lu\n", set_error);
      OutputDebugStringW(buffer);
    }
  } else {
    wchar_t buffer[128];
    swprintf(buffer, sizeof(buffer) / sizeof(buffer[0]),
             L"FlutterEventBus: CreateWindowExW failed, GetLastError=%lu\n", GetLastError());
    OutputDebugStringW(buffer);
  }

  event_channel_ = std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
      messenger, channel_name_, &flutter::StandardMethodCodec::GetInstance());
  auto handler = std::make_unique<flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
      [this](const flutter::EncodableValue*,
             std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&& events)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        event_sink_ = std::move(events);
        return nullptr;
      },
      [this](const flutter::EncodableValue*)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        event_sink_.reset();
        return nullptr;
      });
  event_channel_->SetStreamHandler(std::move(handler));
}

void FlutterEventBus::Dispose() {
  event_channel_.reset();
  event_sink_.reset();
  if (message_window_) {
    DestroyWindow(message_window_);
    message_window_ = nullptr;
  }
  {
    std::lock_guard<std::mutex> lock(pending_mutex_);
    pending_events_.clear();
  }
}

void FlutterEventBus::Post(flutter::EncodableMap event) {
  {
    std::lock_guard<std::mutex> lock(pending_mutex_);
    pending_events_.push_back(std::move(event));
  }
  if (message_window_) {
    PostMessageW(message_window_, kEventBusMessage, 0, 0);
  }
}

void FlutterEventBus::Drain() {
  std::vector<flutter::EncodableMap> events;
  {
    std::lock_guard<std::mutex> lock(pending_mutex_);
    events.swap(pending_events_);
  }
  if (!event_sink_)
    return;
  for (auto& e : events) {
    event_sink_->Success(flutter::EncodableValue(std::move(e)));
  }
}

LRESULT CALLBACK FlutterEventBus::MessageWndProc(HWND hwnd,
                                                 UINT msg,
                                                 WPARAM wparam,
                                                 LPARAM lparam) {
  if (msg == kEventBusMessage) {
    auto* self = reinterpret_cast<FlutterEventBus*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
    if (self != nullptr)
      self->Drain();
    return 0;
  }
  return DefWindowProcW(hwnd, msg, wparam, lparam);
}

}  // namespace trtc
}  // namespace liteav
