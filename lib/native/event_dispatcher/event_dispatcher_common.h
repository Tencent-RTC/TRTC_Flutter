// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_EVENT_DISPATCHER_EVENT_DISPATCHER_COMMON_H
#define LIB_NATIVE_EVENT_DISPATCHER_EVENT_DISPATCHER_COMMON_H

#include <stdint.h>
#include <cstring>
#include <deque>
#include <map>
#include <mutex>
#include <utility>
#include <vector>

#include "../dart_api_dl/dart_api_dl.h"

enum TRTCEventType {
  kTRTCEventTypeCloud = 0,
  kTRTCEventTypeLog = 1,
  kTRTCEventTypeAudioFrame = 2,
  kTRTCEventTypeDevice = 3,
  kTRTCEventTypeChorus = 4,
  kTRTCEventTypeAITranscriber = 5,
  kTRTCEventTypeAudioEffect = 6,
};

namespace trtc_event_dispatcher_common {

using PortKey = std::pair<int32_t, void*>;

// Sentinel passed to UnbindPort to remove the (kind, instance) entry
// regardless of the port it currently maps to.
constexpr Trtc_Dart_Port kUnbindAnyPort = 0;

inline std::mutex& PortMutex() {
  static std::mutex mutex;
  return mutex;
}

inline std::map<PortKey, Trtc_Dart_Port>& PortMap() {
  static std::map<PortKey, Trtc_Dart_Port> ports;
  return ports;
}

inline void BindPort(int32_t kind, void* instance, Trtc_Dart_Port port) {
  if (instance == nullptr || port == 0)
    return;
  std::lock_guard<std::mutex> lock(PortMutex());
  PortMap()[PortKey(kind, instance)] = port;
}

inline void UnbindPort(int32_t kind, void* instance, Trtc_Dart_Port port) {
  if (instance == nullptr)
    return;
  std::lock_guard<std::mutex> lock(PortMutex());
  auto it = PortMap().find(PortKey(kind, instance));
  if (it != PortMap().end() && (port == kUnbindAnyPort || it->second == port)) {
    PortMap().erase(it);
  }
}

inline Trtc_Dart_Port FindPort(int32_t kind, void* instance) {
  if (TrtcDartPostCObject_DL == NULL)
    return 0;
  std::lock_guard<std::mutex> lock(PortMutex());
  auto it = PortMap().find(PortKey(kind, instance));
  return it != PortMap().end() ? it->second : 0;
}

class Message {
 public:
  explicit Message(int32_t event_id) { AddInt32(event_id); }

  void AddBool(bool value) {
    Trtc_Dart_CObject& o = Next();
    o.type = Trtc_Dart_CObject_kBool;
    o.value.as_bool = value;
  }

  void AddInt32(int32_t value) {
    Trtc_Dart_CObject& o = Next();
    o.type = Trtc_Dart_CObject_kInt32;
    o.value.as_int32 = value;
  }

  void AddInt64(int64_t value) {
    Trtc_Dart_CObject& o = Next();
    o.type = Trtc_Dart_CObject_kInt64;
    o.value.as_int64 = value;
  }

  void AddDouble(double value) {
    Trtc_Dart_CObject& o = Next();
    o.type = Trtc_Dart_CObject_kDouble;
    o.value.as_double = value;
  }

  void AddBytes(const void* data, size_t length) { FillBytes(Next(), data, length); }

  void AddString(const char* value) { AddBytes(value, value != nullptr ? strlen(value) : 0); }

  void AddStringList(const std::vector<const char*>& values) {
    child_pointers_.emplace_back();
    std::vector<Trtc_Dart_CObject*>& pointers = child_pointers_.back();
    pointers.reserve(values.size());
    for (const char* value : values) {
      children_.emplace_back();
      Trtc_Dart_CObject& child = children_.back();
      memset(&child, 0, sizeof(child));
      FillBytes(child, value, value != nullptr ? strlen(value) : 0);
      pointers.push_back(&child);
    }
    Trtc_Dart_CObject& o = Next();
    o.type = Trtc_Dart_CObject_kArray;
    o.value.as_array.length = static_cast<intptr_t>(pointers.size());
    o.value.as_array.values = pointers.empty() ? nullptr : pointers.data();
  }

  void Post(Trtc_Dart_Port port) {
    if (port == 0 || TrtcDartPostCObject_DL == NULL)
      return;
    std::vector<Trtc_Dart_CObject*> pointers;
    pointers.reserve(values_.size());
    for (Trtc_Dart_CObject& value : values_)
      pointers.push_back(&value);

    Trtc_Dart_CObject message;
    memset(&message, 0, sizeof(message));
    message.type = Trtc_Dart_CObject_kArray;
    message.value.as_array.length = static_cast<intptr_t>(pointers.size());
    message.value.as_array.values = pointers.data();
    TrtcDartPostCObject_DL(port, &message);
  }

 private:
  static void FillBytes(Trtc_Dart_CObject& o, const void* data, size_t length) {
    if (data == nullptr) {
      o.type = Trtc_Dart_CObject_kNull;
      return;
    }
    o.type = Trtc_Dart_CObject_kTypedData;
    o.value.as_typed_data.type = Trtc_Dart_TypedData_kUint8;
    o.value.as_typed_data.length = static_cast<intptr_t>(length);
    o.value.as_typed_data.values = static_cast<const uint8_t*>(data);
  }

  Trtc_Dart_CObject& Next() {
    values_.emplace_back();
    Trtc_Dart_CObject& o = values_.back();
    memset(&o, 0, sizeof(o));
    return o;
  }

  std::deque<Trtc_Dart_CObject> values_;
  std::deque<Trtc_Dart_CObject> children_;
  std::deque<std::vector<Trtc_Dart_CObject*>> child_pointers_;
};

}  // namespace trtc_event_dispatcher_common

#endif  // LIB_NATIVE_EVENT_DISPATCHER_EVENT_DISPATCHER_COMMON_H
