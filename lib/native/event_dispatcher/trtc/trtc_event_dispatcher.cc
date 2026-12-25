// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_event_dispatcher.h"

#include <cstdio>
#include <cstring>
#include <map>
#include <mutex>
#include <string>

#if defined(__APPLE__)
#include <dispatch/dispatch.h>
#endif

#include <type_traits>

#include "../../common/sdk_symbol.h"
#include "../../dart_api_dl/dart_api_dl.h"
#include "../../renderer/trtc_video_stream_manager.h"
#include "../../sdk/trtc_cloud_callback.h"
#include "../../sdk/tx_device_manager.h"
#include "../event_dispatcher_common.h"

#define TRTC_SDK_CALL(name, ...) \
  do {                           \
    auto fn = TRTC_SDK_FN(name); \
    if (fn)                      \
      fn(__VA_ARGS__);           \
  } while (0)

// Trampolines are handed to the SDK in place of its own handler types, so
// their signatures must match exactly.
static_assert(std::is_same<decltype(&TRTCEventOnLog), trtc_log_callback_on_log_handler>::value,
              "TRTCEventOnLog signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnCapturedAudioFrame),
                           trtc_audio_frame_callback_on_captured_audio_frame_handler>::value,
              "TRTCEventOnCapturedAudioFrame signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnLocalProcessedAudioFrame),
                           trtc_audio_frame_callback_on_local_processed_audio_frame_handler>::value,
              "TRTCEventOnLocalProcessedAudioFrame signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnPlayAudioFrame),
                           trtc_audio_frame_callback_on_play_audio_frame_handler>::value,
              "TRTCEventOnPlayAudioFrame signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMixedPlayAudioFrame),
                           trtc_audio_frame_callback_on_mixed_play_audio_frame_handler>::value,
              "TRTCEventOnMixedPlayAudioFrame signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMixedAllAudioFrame),
                           trtc_audio_frame_callback_on_mixed_all_audio_frame_handler>::value,
              "TRTCEventOnMixedAllAudioFrame signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnDeviceChanged),
                           tx_device_observer_on_device_changed_handler>::value,
              "TRTCEventOnDeviceChanged signature mismatch");
namespace {

using trtc_event_dispatcher_common::FindPort;
using trtc_event_dispatcher_common::Message;

std::mutex& CallbackMutex() {
  static std::mutex mutex;
  return mutex;
}

std::map<trtc_cloud, trtc_cloud_callback>& CloudCallbackMap() {
  static std::map<trtc_cloud, trtc_cloud_callback> map;
  return map;
}

Trtc_Dart_Port GetSendPort(trtc_cloud instance) {
  return FindPort(kTRTCEventTypeCloud, instance);
}

void PostAudioFrame(trtc_cloud instance,
                    int32_t event_id,
                    const trtc_audio_frame_t* frame,
                    const char* user_id) {
  Trtc_Dart_Port port = FindPort(kTRTCEventTypeAudioFrame, instance);
  if (port == 0 || frame == nullptr)
    return;

  Message m(event_id);
  m.AddInt32(frame->audio_format);
  m.AddBytes(frame->data, frame->data != nullptr ? frame->length : 0);
  m.AddInt64(frame->length);
  m.AddInt64(frame->sample_rate);
  m.AddInt64(frame->channel);
  m.AddInt64(static_cast<int64_t>(frame->timestamp));
  m.AddBytes(frame->extra_data, frame->extra_data != nullptr ? frame->extra_data_length : 0);
  m.AddInt64(frame->extra_data_length);
  m.AddString(user_id);
  m.Post(port);
}

std::string JsonEscape(const char* s) {
  std::string out;
  out.reserve(strlen(s) + 8);
  for (const char* p = s; *p; ++p) {
    const unsigned char c = static_cast<unsigned char>(*p);
    switch (c) {
      case '"':
        out += "\\\"";
        break;
      case '\\':
        out += "\\\\";
        break;
      case '\n':
        out += "\\n";
        break;
      case '\r':
        out += "\\r";
        break;
      case '\t':
        out += "\\t";
        break;
      default:
        if (c < 0x20) {
          char buf[8];
          snprintf(buf, sizeof(buf), "\\u%04x", c);
          out += buf;
        } else {
          out += static_cast<char>(c);
        }
    }
  }
  return out;
}

std::string Base64Encode(const uint8_t* data, size_t len) {
  static const char* table = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  std::string out;
  out.reserve(((len + 2) / 3) * 4);
  for (size_t i = 0; i < len; i += 3) {
    uint32_t n = static_cast<uint32_t>(data[i]) << 16;
    if (i + 1 < len)
      n |= static_cast<uint32_t>(data[i + 1]) << 8;
    if (i + 2 < len)
      n |= static_cast<uint32_t>(data[i + 2]);
    out += table[(n >> 18) & 63];
    out += table[(n >> 12) & 63];
    out += (i + 1 < len) ? table[(n >> 6) & 63] : '=';
    out += (i + 2 < len) ? table[n & 63] : '=';
  }
  return out;
}

std::string ExtractArrayFromWrapper(const char* json) {
  if (json == nullptr)
    return "[]";
  const char* open = strchr(json, '[');
  if (open == nullptr)
    return "[]";
  int depth = 0;
  for (const char* p = open; *p != '\0'; ++p) {
    if (*p == '[') {
      ++depth;
    } else if (*p == ']') {
      --depth;
      if (depth == 0)
        return std::string(open, static_cast<size_t>(p - open) + 1);
    }
  }
  return "[]";
}

class JsonBuilder {
 public:
  explicit JsonBuilder(const char* type) {
    json_ = "{\"type\":\"";
    json_ += type;
    json_ += "\",\"params\":{";
  }
  void AddInt(const char* key, int64_t value) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":";
    json_ += std::to_string(value);
  }
  void AddBool(const char* key, bool value) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":";
    json_ += value ? "true" : "false";
  }
  void AddString(const char* key, const char* value) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":\"";
    json_ += JsonEscape(value ? value : "");
    json_ += "\"";
  }
  void AddRaw(const char* key, const char* raw_json) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":";
    json_ += (raw_json && raw_json[0] != '\0') ? raw_json : "[]";
  }

  void AddRawArray(const char* key, const char* wrapped_json) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":";
    json_ += ExtractArrayFromWrapper(wrapped_json);
  }
  void AddBase64(const char* key, const uint8_t* data, uint32_t size) {
    AddComma();
    json_ += "\"";
    json_ += key;
    json_ += "\":\"";
    json_ += Base64Encode(data, size);
    json_ += "\"";
  }
  std::string Finish() {
    json_ += "}}";
    return json_;
  }

 private:
  void AddComma() {
    if (!first_)
      json_ += ",";
    first_ = false;
  }
  std::string json_;
  bool first_ = true;
};

void PostJsonToDart(Trtc_Dart_Port send_port, const std::string& json) {
  if (send_port == 0 || TrtcDartPostCObject_DL == NULL) {
    return;
  }
  Trtc_Dart_CObject msg;
  msg.type = Trtc_Dart_CObject_kString;
  msg.value.as_string = json.c_str();
  TrtcDartPostCObject_DL(send_port, &msg);
}

void OnError(trtc_cloud instance, int err_code, const char* err_msg, void*, const void*) {
  JsonBuilder b("onError");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnWarning(trtc_cloud instance, int warning_code, const char* warning_msg, void*, const void*) {
  JsonBuilder b("onWarning");
  b.AddInt("warningCode", warning_code);
  b.AddString("warningMsg", warning_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnEnterRoom(trtc_cloud instance, int result, const void*) {
  JsonBuilder b("onEnterRoom");
  b.AddInt("result", result);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnExitRoom(trtc_cloud instance, int reason, const void*) {
  JsonBuilder b("onExitRoom");
  b.AddInt("reason", reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSwitchRole(trtc_cloud instance, int err_code, const char* err_msg, const void*) {
  JsonBuilder b("onSwitchRole");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSwitchRoom(trtc_cloud instance, int err_code, const char* err_msg, const void*) {
  JsonBuilder b("onSwitchRoom");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnConnectOtherRoom(trtc_cloud instance,
                        const char* user_id,
                        int err_code,
                        const char* err_msg,
                        const void*) {
  JsonBuilder b("onConnectOtherRoom");
  b.AddString("userId", user_id);
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnDisconnectOtherRoom(trtc_cloud instance, int err_code, const char* err_msg, const void*) {
  JsonBuilder b("onDisconnectOtherRoom");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRemoteUserEnterRoom(trtc_cloud instance, const char* user_id, const void*) {
  JsonBuilder b("onRemoteUserEnterRoom");
  b.AddString("userId", user_id);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRemoteUserLeaveRoom(trtc_cloud instance, const char* user_id, int reason, const void*) {
  JsonBuilder b("onRemoteUserLeaveRoom");
  b.AddString("userId", user_id);
  b.AddInt("reason", reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUserVideoAvailable(trtc_cloud instance, const char* user_id, bool available, const void*) {
  JsonBuilder b("onUserVideoAvailable");
  b.AddString("userId", user_id);
  b.AddBool("available", available);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUserSubStreamAvailable(trtc_cloud instance,
                              const char* user_id,
                              bool available,
                              const void*) {
  JsonBuilder b("onUserSubStreamAvailable");
  b.AddString("userId", user_id);
  b.AddBool("available", available);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUserAudioAvailable(trtc_cloud instance, const char* user_id, bool available, const void*) {
  JsonBuilder b("onUserAudioAvailable");
  b.AddString("userId", user_id);
  b.AddBool("available", available);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnFirstVideoFrame(trtc_cloud instance,
                       const char* user_id,
                       const int stream_type,
                       const int width,
                       const int height,
                       const void*) {
  JsonBuilder b("onFirstVideoFrame");
  b.AddString("userId", user_id);
  b.AddInt("streamType", stream_type);
  b.AddInt("width", width);
  b.AddInt("height", height);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSendFirstLocalVideoFrame(trtc_cloud instance, int stream_type, const void*) {
  JsonBuilder b("onSendFirstLocalVideoFrame");
  b.AddInt("streamType", stream_type);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRemoteVideoStatusUpdated(trtc_cloud instance,
                                const char* user_id,
                                int stream_type,
                                int status_type,
                                int change_reason,
                                void*,
                                const void*) {
  JsonBuilder b("onRemoteVideoStatusUpdated");
  b.AddString("userId", user_id);
  b.AddInt("streamType", stream_type);
  b.AddInt("status", status_type);
  b.AddInt("reason", change_reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUserVideoSizeChanged(trtc_cloud instance,
                            const char* user_id,
                            int stream_type,
                            int new_width,
                            int new_height,
                            const void*) {
  JsonBuilder b("onUserVideoSizeChanged");
  b.AddString("userId", user_id);
  b.AddInt("streamType", stream_type);
  b.AddInt("newWidth", new_width);
  b.AddInt("newHeight", new_height);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnFirstAudioFrame(trtc_cloud instance, const char* user_id, const void*) {
  JsonBuilder b("onFirstAudioFrame");
  b.AddString("userId", user_id);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSendFirstLocalAudioFrame(trtc_cloud instance, const void*) {
  JsonBuilder b("onSendFirstLocalAudioFrame");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRemoteAudioStatusUpdated(trtc_cloud instance,
                                const char* user_id,
                                int status_type,
                                int change_reason,
                                void*,
                                const void*) {
  JsonBuilder b("onRemoteAudioStatusUpdated");
  b.AddString("userId", user_id);
  b.AddInt("status", status_type);
  b.AddInt("reason", change_reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnNetworkQuality(trtc_cloud instance,
                      const char* local_quality,
                      const char* remote_quality,
                      const void*) {
  JsonBuilder b("onNetworkQuality");
  b.AddRaw("localQuality", local_quality);
  b.AddRawArray("remoteQuality", remote_quality);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnStatistics(trtc_cloud instance, const char* statistics, const void*) {
  JsonBuilder b("onStatistics");
  b.AddString("statistics", statistics);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSpeedTestResult(trtc_cloud instance, const char* result, const void*) {
  JsonBuilder b("onSpeedTestResult");
  b.AddString("result", result);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnConnectionLost(trtc_cloud instance, const void*) {
  JsonBuilder b("onConnectionLost");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnTryToReconnect(trtc_cloud instance, const void*) {
  JsonBuilder b("onTryToReconnect");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnConnectionRecovery(trtc_cloud instance, const void*) {
  JsonBuilder b("onConnectionRecovery");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnCameraDidReady(trtc_cloud instance, const void*) {
  JsonBuilder b("onCameraDidReady");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnMicDidReady(trtc_cloud instance, const void*) {
  JsonBuilder b("onMicDidReady");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnAudioRouteChanged(trtc_cloud instance,
                         trtc_audio_route new_route,
                         trtc_audio_route old_route,
                         const void*) {
  JsonBuilder b("onAudioRouteChanged");
  b.AddInt("newRoute", static_cast<int>(new_route));
  b.AddInt("oldRoute", static_cast<int>(old_route));
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUserVoiceVolume(trtc_cloud instance,
                       const char* user_volumes,
                       uint32_t total_volume,
                       const void*) {
  JsonBuilder b("onUserVoiceVolume");
  b.AddRawArray("userVolumes", user_volumes);
  b.AddInt("totalVolume", total_volume);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnDeviceChange(trtc_cloud instance,
                    const char* device_id,
                    int device_type,
                    int device_state,
                    const void*) {
  JsonBuilder b("onDeviceChange");
  b.AddString("deviceId", device_id);
  b.AddInt("type", device_type);
  b.AddInt("state", device_state);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnAudioDeviceCaptureVolumeChanged(trtc_cloud instance,
                                       uint32_t volume,
                                       bool muted,
                                       const void*) {
  JsonBuilder b("onAudioDeviceCaptureVolumeChanged");
  b.AddInt("volume", volume);
  b.AddBool("muted", muted);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnAudioDevicePlayoutVolumeChanged(trtc_cloud instance,
                                       uint32_t volume,
                                       bool muted,
                                       const void*) {
  JsonBuilder b("onAudioDevicePlayoutVolumeChanged");
  b.AddInt("volume", volume);
  b.AddBool("muted", muted);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSystemAudioLoopbackError(trtc_cloud instance, int err_code, const void*) {
  JsonBuilder b("onSystemAudioLoopbackError");
  b.AddInt("errCode", err_code);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnScreenCaptureStarted(trtc_cloud instance, const void*) {
  JsonBuilder b("onScreenCaptureStarted");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnScreenCapturePaused(trtc_cloud instance, int reason, const void*) {
  JsonBuilder b("onScreenCapturePaused");
  b.AddInt("reason", reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnScreenCaptureResumed(trtc_cloud instance, int reason, const void*) {
  JsonBuilder b("onScreenCaptureResumed");
  b.AddInt("reason", reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnScreenCaptureStopped(trtc_cloud instance, int reason, const void*) {
  JsonBuilder b("onScreenCaptureStopped");
  b.AddInt("reason", reason);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnScreenCaptureCovered(trtc_cloud instance, const void*) {
  JsonBuilder b("onScreenCaptureCovered");
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnTestMicVolume(trtc_cloud instance, uint32_t volume, const void*) {
  JsonBuilder b("onTestMicVolume");
  b.AddInt("volume", volume);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnTestSpeakerVolume(trtc_cloud instance, uint32_t volume, const void*) {
  JsonBuilder b("onTestSpeakerVolume");
  b.AddInt("volume", volume);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRecvCustomCmdMsg(trtc_cloud instance,
                        const char* user_id,
                        int32_t cmd_id,
                        uint32_t seq,
                        const uint8_t* message,
                        uint32_t message_size,
                        const void*) {
  JsonBuilder b("onRecvCustomCmdMsg");
  b.AddString("userId", user_id);
  b.AddInt("cmdId", cmd_id);
  b.AddInt("seq", seq);
  b.AddBase64("message", message, message_size);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnMissCustomCmdMsg(trtc_cloud instance,
                        const char* user_id,
                        int32_t cmd_id,
                        int32_t err_code,
                        int32_t missed,
                        const void*) {
  JsonBuilder b("onMissCustomCmdMsg");
  b.AddString("userId", user_id);
  b.AddInt("cmdId", cmd_id);
  b.AddInt("errCode", err_code);
  b.AddInt("missed", missed);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnRecvSEIMsg(trtc_cloud instance,
                  const char* user_id,
                  const uint8_t* message,
                  uint32_t message_size,
                  const void*) {
  JsonBuilder b("onRecvSEIMsg");
  b.AddString("userId", user_id);
  b.AddBase64("message", message, message_size);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnStartPublishing(trtc_cloud instance, int err_code, const char* err_msg, const void*) {
  JsonBuilder b("onStartPublishing");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnStopPublishing(trtc_cloud instance, int err_code, const char* err_msg, const void*) {
  JsonBuilder b("onStopPublishing");
  b.AddInt("errCode", err_code);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSetMixTranscodingConfig(trtc_cloud instance, int err, const char* err_msg, const void*) {
  JsonBuilder b("onSetMixTranscodingConfig");
  b.AddInt("errCode", err);
  b.AddString("errMsg", err_msg);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnStartPublishMediaStream(trtc_cloud instance,
                               const char* task_id,
                               int code,
                               const char* message,
                               const char* extra_info,
                               const void*) {
  JsonBuilder b("onStartPublishMediaStream");
  b.AddString("taskId", task_id);
  b.AddInt("code", code);
  b.AddString("message", message);
  b.AddString("extraInfo", extra_info);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnUpdatePublishMediaStream(trtc_cloud instance,
                                const char* task_id,
                                int code,
                                const char* message,
                                const char* extra_info,
                                const void*) {
  JsonBuilder b("onUpdatePublishMediaStream");
  b.AddString("taskId", task_id);
  b.AddInt("code", code);
  b.AddString("message", message);
  b.AddString("extraInfo", extra_info);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnStopPublishMediaStream(trtc_cloud instance,
                              const char* task_id,
                              int code,
                              const char* message,
                              const char* extra_info,
                              const void*) {
  JsonBuilder b("onStopPublishMediaStream");
  b.AddString("taskId", task_id);
  b.AddInt("code", code);
  b.AddString("message", message);
  b.AddString("extraInfo", extra_info);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnCdnStreamStateChanged(trtc_cloud instance,
                             const char* cdn_url,
                             int status,
                             int code,
                             const char* msg,
                             const char* extra_info,
                             const void*) {
  JsonBuilder b("onCdnStreamStateChanged");
  b.AddString("cdnUrl", cdn_url);
  b.AddInt("status", status);
  b.AddInt("code", code);
  b.AddString("msg", msg);
  b.AddString("extraInfo", extra_info);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnLocalRecordBegin(trtc_cloud instance, int err_code, const char* storage_path, const void*) {
  JsonBuilder b("onLocalRecordBegin");
  b.AddInt("errCode", err_code);
  b.AddString("storagePath", storage_path);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnLocalRecording(trtc_cloud instance,
                      int64_t duration,
                      const char* storage_path,
                      const void*) {
  JsonBuilder b("onLocalRecording");
  b.AddInt("duration", duration);
  b.AddString("storagePath", storage_path);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnLocalRecordFragment(trtc_cloud instance, const char* storage_path, const void*) {
  JsonBuilder b("onLocalRecordFragment");
  b.AddString("storagePath", storage_path);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnLocalRecordComplete(trtc_cloud instance,
                           int err_code,
                           const char* storage_path,
                           const void*) {
  JsonBuilder b("onLocalRecordComplete");
  b.AddInt("errCode", err_code);
  b.AddString("storagePath", storage_path);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnSnapshotComplete(trtc_cloud instance,
                        const char* user_id,
                        int stream_type,
                        char* data,
                        uint32_t length,
                        uint32_t width,
                        uint32_t height,
                        int pixel_format,
                        const void*) {
  JsonBuilder b("onSnapshotComplete");
  b.AddString("userId", user_id);
  b.AddInt("streamType", stream_type);
  b.AddInt("width", width);
  b.AddInt("height", height);
  b.AddInt("pixelFormat", pixel_format);
  if (data != nullptr && length > 0) {
    b.AddBase64("data", reinterpret_cast<const uint8_t*>(data), length);
  } else {
    b.AddBase64("data", nullptr, 0);
  }
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

void OnExperimentalEvent(trtc_cloud instance,
                         const char* event_name,
                         const char* params,
                         const void*) {
  JsonBuilder b("onExperimentalEvent");
  b.AddString("eventName", event_name);
  b.AddString("params", params);
  PostJsonToDart(GetSendPort(instance), b.Finish());
}

}  // namespace

intptr_t TRTCInitDartApiDL(void* data) {
  return TrtcDartInitializeApiDL(data);
}

void TRTCEventBindPort(int32_t kind, void* instance, int64_t send_port) {
  trtc_event_dispatcher_common::BindPort(kind, instance, send_port);
}

void TRTCEventUnbindPort(int32_t kind, void* instance, int64_t send_port) {
  // A Dart-side unbind always names its own port; never treat it as "any".
  if (send_port == 0)
    return;
  trtc_event_dispatcher_common::UnbindPort(kind, instance, send_port);
}

void TRTCRegisterObserver(int64_t send_port, trtc_cloud instance) {
  if (instance == nullptr) {
    return;
  }

  trtc_event_dispatcher_common::BindPort(kTRTCEventTypeCloud, instance, send_port);
  {
    std::lock_guard<std::mutex> lock(CallbackMutex());
    if (CloudCallbackMap().count(instance) == 0) {
      auto create_fn = TRTC_SDK_FN(trtc_cloud_create_cloud_callback);
      if (create_fn) {
        CloudCallbackMap()[instance] = create_fn(instance);
      }
    }
  }

  TRTC_SDK_CALL(trtc_cloud_set_on_error_handler, instance, OnError, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_warning_handler, instance, OnWarning, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_enter_room_handler, instance, OnEnterRoom, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_exit_room_handler, instance, OnExitRoom, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_switch_role_handler, instance, OnSwitchRole, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_switch_room_handler, instance, OnSwitchRoom, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_connect_other_room_handler, instance, OnConnectOtherRoom,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_disconnect_other_room_handler, instance, OnDisconnectOtherRoom,
                nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_remote_user_enter_room_handler, instance, OnRemoteUserEnterRoom,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_user_leave_room_handler, instance, OnRemoteUserLeaveRoom,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_video_available_handler, instance, OnUserVideoAvailable,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_sub_stream_available_handler, instance,
                OnUserSubStreamAvailable, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_audio_available_handler, instance, OnUserAudioAvailable,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_first_video_frame_handler, instance, OnFirstVideoFrame, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_send_first_local_video_frame_handler, instance,
                OnSendFirstLocalVideoFrame, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_video_status_updated_handler, instance,
                OnRemoteVideoStatusUpdated, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_video_size_changed_handler, instance, OnUserVideoSizeChanged,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_first_audio_frame_handler, instance, OnFirstAudioFrame, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_send_first_local_audio_frame_handler, instance,
                OnSendFirstLocalAudioFrame, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_audio_status_updated_handler, instance,
                OnRemoteAudioStatusUpdated, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_network_quality_handler, instance, OnNetworkQuality, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_statistics_handler, instance, OnStatistics, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_speed_test_result_handler, instance, OnSpeedTestResult, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_connection_lost_handler, instance, OnConnectionLost, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_try_to_reconnect_handler, instance, OnTryToReconnect, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_connection_recovery_handler, instance, OnConnectionRecovery,
                nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_camera_did_ready_handler, instance, OnCameraDidReady, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_mic_did_ready_handler, instance, OnMicDidReady, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_route_changed_handler, instance, OnAudioRouteChanged,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_voice_volume_handler, instance, OnUserVoiceVolume, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_device_change_handler, instance, OnDeviceChange, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_device_capture_volume_changed_handler, instance,
                OnAudioDeviceCaptureVolumeChanged, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_device_playout_volume_changed_handler, instance,
                OnAudioDevicePlayoutVolumeChanged, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_system_audio_loopback_error_handler, instance,
                OnSystemAudioLoopbackError, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_started_handler, instance, OnScreenCaptureStarted,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_paused_handler, instance, OnScreenCapturePaused,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_resumed_handler, instance, OnScreenCaptureResumed,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_stoped_handler, instance, OnScreenCaptureStopped,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_covered_handler, instance, OnScreenCaptureCovered,
                nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_test_mic_volume_handler, instance, OnTestMicVolume, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_test_speaker_volume_handler, instance, OnTestSpeakerVolume,
                nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_recv_custom_cmd_msg_handler, instance, OnRecvCustomCmdMsg,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_miss_custom_cmd_msg_handler, instance, OnMissCustomCmdMsg,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_recv_sei_msg_handler, instance, OnRecvSEIMsg, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_start_publishing_handler, instance, OnStartPublishing, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_stop_publishing_handler, instance, OnStopPublishing, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_set_mix_transcoding_config_handler, instance,
                OnSetMixTranscodingConfig, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_start_publish_media_stream_handler, instance,
                OnStartPublishMediaStream, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_update_publish_media_stream_handler, instance,
                OnUpdatePublishMediaStream, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_stop_publish_media_stream_handler, instance,
                OnStopPublishMediaStream, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_cdn_stream_state_changed_handler, instance,
                OnCdnStreamStateChanged, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_begin_handler, instance, OnLocalRecordBegin,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_recording_handler, instance, OnLocalRecording, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_fragment_handler, instance, OnLocalRecordFragment,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_complete_handler, instance, OnLocalRecordComplete,
                nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_snapshot_complete_handler, instance, OnSnapshotComplete, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_experimental_event_handler, instance, OnExperimentalEvent,
                nullptr);
}

void TRTCUnRegisterObserver(trtc_cloud instance) {
  if (instance == nullptr) {
    return;
  }

  TRTC_SDK_CALL(trtc_cloud_set_on_error_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_warning_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_enter_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_exit_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_switch_role_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_switch_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_connect_other_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_disconnect_other_room_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_remote_user_enter_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_user_leave_room_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_video_available_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_sub_stream_available_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_audio_available_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_first_video_frame_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_send_first_local_video_frame_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_video_status_updated_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_video_size_changed_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_first_audio_frame_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_send_first_local_audio_frame_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_remote_audio_status_updated_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_network_quality_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_statistics_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_speed_test_result_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_connection_lost_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_try_to_reconnect_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_connection_recovery_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_camera_did_ready_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_mic_did_ready_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_route_changed_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_user_voice_volume_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_device_change_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_device_capture_volume_changed_handler, instance, nullptr,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_audio_device_playout_volume_changed_handler, instance, nullptr,
                nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_system_audio_loopback_error_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_started_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_paused_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_resumed_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_stoped_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_screen_capture_covered_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_test_mic_volume_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_test_speaker_volume_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_recv_custom_cmd_msg_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_miss_custom_cmd_msg_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_recv_sei_msg_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_start_publishing_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_stop_publishing_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_set_mix_transcoding_config_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_start_publish_media_stream_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_update_publish_media_stream_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_stop_publish_media_stream_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_cdn_stream_state_changed_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_begin_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_recording_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_fragment_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_local_record_complete_handler, instance, nullptr, nullptr);

  TRTC_SDK_CALL(trtc_cloud_set_on_snapshot_complete_handler, instance, nullptr, nullptr);
  TRTC_SDK_CALL(trtc_cloud_set_on_experimental_event_handler, instance, nullptr, nullptr);

  trtc_event_dispatcher_common::UnbindPort(kTRTCEventTypeCloud, instance,
                                           trtc_event_dispatcher_common::kUnbindAnyPort);
}

void TRTCReleaseCloudCallback(trtc_cloud instance) {
  if (instance == nullptr)
    return;

  trtc_cloud_callback callback = nullptr;
  {
    std::lock_guard<std::mutex> lock(CallbackMutex());
    auto it = CloudCallbackMap().find(instance);
    if (it == CloudCallbackMap().end())
      return;
    callback = it->second;
    CloudCallbackMap().erase(it);
  }
  if (callback == nullptr)
    return;

#if defined(__APPLE__)
  dispatch_async_f(dispatch_get_main_queue(), callback, [](void* context) {
    auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_cloud_callback);
    if (destroy_fn)
      destroy_fn(context);
  });
#else
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_cloud_callback);
  if (destroy_fn)
    destroy_fn(callback);
#endif
}

void TRTCUnbindVideoStreams(trtc_cloud instance) {
#if defined(__OHOS__)
  (void)instance;
#else
  TRTCVideoStreamManager::GetInstance().UnbindVideoStreams(instance);
#endif
}

int32_t TRTCBindVideoStream(trtc_cloud instance,
                            const char* user_id,
                            int stream_type,
                            int64_t view_id) {
#if defined(__OHOS__)
  return 0;
#else
  return TRTCVideoStreamManager::GetInstance().BindVideoStream(instance, user_id ? user_id : "",
                                                               stream_type, view_id)
             ? 1
             : 0;
#endif
}

void TRTCUnbindVideoStream(trtc_cloud instance, const char* user_id, int stream_type) {
#if !defined(__OHOS__)
  TRTCVideoStreamManager::GetInstance().UnbindVideoStream(instance, user_id ? user_id : "",
                                                          stream_type);
#endif
}

void TRTCUnbindVideoStreamByViewId(int64_t view_id) {
#if !defined(__OHOS__)
  TRTCVideoStreamManager::GetInstance().UnbindVideoStreamByViewId(view_id);
#endif
}

void TRTCSetVideoRenderFillMode(trtc_cloud instance,
                                const char* user_id,
                                int stream_type,
                                int fill_mode) {
#if !defined(__OHOS__)
  TRTCVideoStreamManager::GetInstance().SetFillMode(instance, user_id ? user_id : "", stream_type,
                                                    fill_mode);
#endif
}

void TRTCEventOnLog(trtc_cloud instance, const char* log, int log_level, const char* module) {
  Trtc_Dart_Port port = FindPort(kTRTCEventTypeLog, instance);
  if (port == 0)
    return;
  Message m(1);
  m.AddString(log);
  m.AddInt32(log_level);
  m.AddString(module);
  m.Post(port);
}

void TRTCEventOnCapturedAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame) {
  PostAudioFrame(instance, 1, frame, nullptr);
}

void TRTCEventOnLocalProcessedAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame) {
  PostAudioFrame(instance, 2, frame, nullptr);
}

void TRTCEventOnPlayAudioFrame(trtc_cloud instance,
                               trtc_audio_frame_t* frame,
                               const char* user_id) {
  PostAudioFrame(instance, 3, frame, user_id);
}

void TRTCEventOnMixedPlayAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame) {
  PostAudioFrame(instance, 4, frame, nullptr);
}

void TRTCEventOnMixedAllAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame) {
  PostAudioFrame(instance, 5, frame, nullptr);
}

void TRTCEventOnDeviceChanged(tx_device_manager instance,
                              const char* device_id,
                              tx_media_device_type_e type,
                              tx_media_device_state_e state) {
  Trtc_Dart_Port port = FindPort(kTRTCEventTypeDevice, instance);
  if (port == 0)
    return;
  Message m(1);
  m.AddString(device_id);
  m.AddInt32(static_cast<int32_t>(type));
  m.AddInt32(static_cast<int32_t>(state));
  m.Post(port);
}
