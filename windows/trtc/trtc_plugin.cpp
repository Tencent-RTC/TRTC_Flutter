// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_plugin.h"

#include <flutter/standard_method_codec.h>

#include <windows.h>

#include <cassert>
#include <cinttypes>
#include <cstdio>
#include <memory>
#include <string>
#include <utility>

#include "../../lib/native/common/log.h"
#include "../../lib/native/sdk/trtc_cloud.h"
#include "trtc_video_renderer.h"
#include "trtc_video_renderer_manager.h"
#include "trtc_video_renderer_windows.h"

namespace liteav {
namespace trtc {

// Defined in liteav_plugin.cpp; returns the ANGLE adapter LUID captured at
// plugin registration, or false when the engine did not expose it.
bool GetAngleAdapterLuid(LUID* out_luid);

namespace {

TRTCPlugin* g_instance = nullptr;

// Anchors the TRTC SDK on the same adapter ANGLE uses (P1-9): the legacy
// DXGI shared handle handed to the engine is only openable when the SDK frame
// texture lives on ANGLE's adapter. Done once at plugin attach:
// trtc_cloud_get_instance returns the process-wide shared instance (the same
// handle Dart later receives from createMainInstance), and every D3D11 device
// the SDK creates afterwards (decoder / preprocessor / encoder) lands on the
// preferred adapter; the SDK custom renderer also transfers frames to the
// preferred adapter per frame for sources it cannot steer (e.g. WGC capture).
void SetPreferredAdapterLuidOnce() {
  static bool s_done = false;
  if (s_done)
    return;
  LUID luid = {};
  if (!GetAngleAdapterLuid(&luid))
    return;
  s_done = true;

  trtc_cloud instance = trtc_cloud_get_instance(nullptr);
  if (instance == nullptr) {
    TRTCLog("TRTCPlugin", "set preferred adapter luid failed: no instance", log_error);
    return;
  }

  // Same packing as LUID_TO_INT64 in the SDK: (HighPart << 32) | LowPart.
  const int64_t packed = (static_cast<int64_t>(luid.HighPart) << 32) | luid.LowPart;
  // Pass the values as strings on purpose: the SDK's setPrivateConfig parses
  // numeric JSON values via DictionaryValue::GetInteger (int32), and numbers
  // beyond int32 are stored as double by the JSON reader, so the config would
  // be silently skipped (or truncated) for a LUID with a nonzero HighPart.
  // The string form goes through base::StringToInt64 and is exact.
  char json[256] = {};
  snprintf(json, sizeof(json),
           "{\"api\":\"setPrivateConfig\",\"params\":{\"configs\":[{\"key\":"
           "\"Liteav.Video.windows.preferred.adapter.luid\",\"default\":\"0\",\"value\":\"%" PRId64
           "\"}]}}",
           packed);
  const char* ret = trtc_cloud_call_experimental_api(instance, json);
  TRTCLog("TRTCPlugin", std::string("set preferred adapter luid: ") + std::to_string(packed) +
                            ", ret: " + (ret != nullptr ? ret : "null"));
}

void OnGpuSurfaceReleased(void* context) {
  delete static_cast<std::shared_ptr<TRTCVideoRenderer>*>(context);
}

const FlutterDesktopGpuSurfaceDescriptor* ProvideTextureSurface(int64_t texture_id,
                                                                size_t,
                                                                size_t) {
  auto video_renderer =
      TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(texture_id);
  if (!video_renderer)
    return nullptr;

  auto* win = static_cast<TRTCVideoRendererWindows*>(video_renderer.get());
  auto* release_context = new std::shared_ptr<TRTCVideoRenderer>(video_renderer);
  const FlutterDesktopGpuSurfaceDescriptor* desc =
      win->GetGpuSurfaceDescriptor(&OnGpuSurfaceReleased, release_context);
  if (!desc) {
    delete release_context;
    return nullptr;
  }
  return desc;
}

std::string GetStringArg(const flutter::EncodableMap& map, const char* key) {
  auto it = map.find(flutter::EncodableValue(std::string(key)));
  if (it == map.end())
    return std::string();
  const auto* v = std::get_if<std::string>(&it->second);
  return v ? *v : std::string();
}

int64_t GetInt64Arg(const flutter::EncodableMap& map, const char* key) {
  auto it = map.find(flutter::EncodableValue(std::string(key)));
  if (it == map.end())
    return 0;
  if (const auto* v = std::get_if<int64_t>(&it->second))
    return *v;
  if (const auto* v = std::get_if<int32_t>(&it->second))
    return *v;
  return 0;
}

std::string GetSnapshotDefaultDirectory() {
  wchar_t buffer[MAX_PATH] = {0};
  const DWORD length = ::GetTempPathW(MAX_PATH, buffer);
  if (length == 0 || length >= MAX_PATH)
    return std::string();

  const int required = ::WideCharToMultiByte(CP_UTF8, 0, buffer, static_cast<int>(length), nullptr,
                                             0, nullptr, nullptr);
  if (required <= 0)
    return std::string();

  std::string path;
  path.resize(static_cast<size_t>(required));
  const int converted = ::WideCharToMultiByte(CP_UTF8, 0, buffer, static_cast<int>(length),
                                              &path[0], required, nullptr, nullptr);
  if (converted <= 0)
    return std::string();

  path.resize(static_cast<size_t>(converted));
  while (!path.empty() && (path.back() == '\\' || path.back() == '/'))
    path.pop_back();
  return path;
}

}  // namespace

TRTCPlugin::TRTCPlugin(FlutterDesktopTextureRegistrarRef texture_registrar,
                       FlutterEventBus* event_bus)
    : texture_registrar_(texture_registrar),
      event_bus_(event_bus),
      texture_manager_(std::make_unique<TextureManager>(texture_registrar)) {
  assert(texture_registrar != nullptr);
  assert(event_bus != nullptr);
}

TRTCPlugin::~TRTCPlugin() {
  OnDetachedFromEngine();
}

std::string TRTCPlugin::GetPluginName() {
  return "trtcPlugin";
}

void TRTCPlugin::OnAttachedToEngine(flutter::BinaryMessenger*) {
  g_instance = this;
  SetPreferredAdapterLuidOnce();
}

void TRTCPlugin::OnDetachedFromEngine() {
  // P0-3：先清掉所有 renderer 持有的 registrar/texture_id，防止 detach 后
  // SDK 继续回调时 NotifyFrameAvailable 访问悬垂的 registrar。
  for (auto& renderer : TRTCVideoRendererManager::GetInstance().GetAllRenderers()) {
    if (auto* win = static_cast<TRTCVideoRendererWindows*>(renderer.get())) {
      win->SetTextureContext(nullptr, 0);
    }
  }
  if (texture_manager_) {
    texture_manager_->Release();
  }
  texture_registrar_ = nullptr;
  event_bus_ = nullptr;
  if (g_instance == this) {
    g_instance = nullptr;
  }
}

void TRTCPlugin::OnNativeRenderEvent(int64_t view_id, int width, int height, int fill_mode) {
  TRTCPlugin* self = g_instance;
  if (self == nullptr || self->event_bus_ == nullptr)
    return;
  flutter::EncodableMap event;
  event[flutter::EncodableValue("type")] = flutter::EncodableValue(std::string("trtcPlugin"));
  event[flutter::EncodableValue("viewId")] = flutter::EncodableValue(view_id);
  event[flutter::EncodableValue("width")] = flutter::EncodableValue(width);
  event[flutter::EncodableValue("height")] = flutter::EncodableValue(height);
  event[flutter::EncodableValue("fillMode")] = flutter::EncodableValue(fill_mode);
  self->event_bus_->Post(std::move(event));
}

void TRTCPlugin::HandleMethod(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  static const flutter::EncodableMap kEmptyArgs;
  const auto* args_ptr = std::get_if<flutter::EncodableMap>(method_call.arguments());
  const flutter::EncodableMap& args = args_ptr != nullptr ? *args_ptr : kEmptyArgs;

  const std::string& method = method_call.method_name();

  if (method == "trtcPlugin.createTexture") {
    const int64_t texture_id = texture_manager_->CreateTexture(&ProvideTextureSurface);
    if (texture_id < 0) {
      result->Error("create_failed", "Failed to create texture entry", nullptr);
      return;
    }

    flutter::EncodableMap ret;
    ret[flutter::EncodableValue("textureId")] = flutter::EncodableValue(texture_id);
    result->Success(flutter::EncodableValue(ret));
    return;
  }

  if (method == "trtcPlugin.bindVideoStream") {
    const int64_t texture_id = GetInt64Arg(args, "textureId");
    const std::string user_id = GetStringArg(args, "userId");
    const int64_t stream_type = GetInt64Arg(args, "streamType");
    const int64_t trtc_cloud_address = GetInt64Arg(args, "trtcCloud");

    if (texture_id <= 0) {
      result->Success(flutter::EncodableValue(false));
      return;
    }

    auto video_renderer = std::static_pointer_cast<TRTCVideoRendererWindows>(
        TRTCVideoRendererWindows::CreateVideoRenderer(texture_id));
    if (!video_renderer) {
      result->Success(flutter::EncodableValue(false));
      return;
    }
    video_renderer->SetTextureContext(texture_registrar_, texture_id);
    video_renderer->SetRenderEventCallback(&TRTCPlugin::OnNativeRenderEvent);

    trtc_cloud instance = reinterpret_cast<trtc_cloud>(static_cast<uintptr_t>(trtc_cloud_address));
    const bool ok = TRTCVideoRendererManager::GetInstance().BindVideoStreamToRenderer(
        instance, user_id, static_cast<int>(stream_type), video_renderer);
    result->Success(flutter::EncodableValue(ok));
    return;
  }

  if (method == "trtcPlugin.unbindVideoStream") {
    const std::string user_id = GetStringArg(args, "userId");
    const int64_t stream_type = GetInt64Arg(args, "streamType");
    const int64_t trtc_cloud_address = GetInt64Arg(args, "trtcCloud");
    TRTCVideoRendererManager::GetInstance().UnbindVideoStreamWithRenderer(
        reinterpret_cast<trtc_cloud>(static_cast<uintptr_t>(trtc_cloud_address)), user_id,
        static_cast<int>(stream_type));
    result->Success(flutter::EncodableValue());
    return;
  }

  if (method == "trtcPlugin.destroyTexture") {
    const int64_t texture_id = GetInt64Arg(args, "textureId");
    TRTCVideoRendererManager::GetInstance().UnbindVideoStreamWithRenderer(texture_id);
    texture_manager_->DestroyTexture(texture_id);
    result->Success(flutter::EncodableValue());
    return;
  }

  if (method == "trtcPlugin.setFillMode") {
    const std::string user_id = GetStringArg(args, "userId");
    const int64_t stream_type = GetInt64Arg(args, "streamType");
    const int64_t trtc_cloud_address = GetInt64Arg(args, "trtcCloud");
    const int64_t fill_mode = GetInt64Arg(args, "fillMode");
    auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByRenderKey(
        reinterpret_cast<trtc_cloud>(static_cast<uintptr_t>(trtc_cloud_address)), user_id,
        static_cast<int>(stream_type));
    if (video_renderer) {
      video_renderer->SetFillMode(static_cast<int>(fill_mode));
    }
    result->Success(flutter::EncodableValue());
    return;
  }

  if (method == "trtcPlugin.handleSnapshotPath") {
    const std::string path = GetStringArg(args, "path");
    if (path.empty()) {
      result->Success(flutter::EncodableValue(GetSnapshotDefaultDirectory()));
    } else {
      result->Success(flutter::EncodableValue(path));
    }
    return;
  }

  result->NotImplemented();
}

}  // namespace trtc
}  // namespace liteav
