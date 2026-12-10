// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include <windows.h>

#include <VersionHelpers.h>
#include <dxgi.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <sstream>
#include <string>
#include <typeinfo>
#include <utility>

#include "../lib/native/common/log.h"
#include "tencent_rtc_sdk/liteav_plugin.h"
#include "trtc/trtc_plugin.h"

namespace {

// The ANGLE adapter LUID must be captured here: the plugin registrar handle
// required by the graphics-adapter query is only available at registration
// time, and the texture registrar the renderer uses is a different opaque
// object that cannot be back-cast (see FlutterDesktopRegistrarGetTextureRegistrar).
LUID g_angle_adapter_luid = {};
bool g_angle_adapter_luid_valid = false;

}  // namespace

namespace liteav {
namespace trtc {

// Uses the C API pair FlutterDesktopPluginRegistrarGetView +
// FlutterDesktopViewGetGraphicsAdapter: exported by flutter_windows.dll since
// Flutter 3.22 (deprecated in newer versions but still exported), whereas the
// C++ wrapper method PluginRegistrarWindows::GetGraphicsAdapter only exists in
// Flutter 3.47+ and would break the build against older SDKs. (P1-9)
void CaptureAngleAdapterLuid(FlutterDesktopPluginRegistrarRef registrar) {
  if (registrar == nullptr)
    return;
  FlutterDesktopViewRef view = FlutterDesktopPluginRegistrarGetView(registrar);
  if (view == nullptr)
    return;
  IDXGIAdapter* adapter = FlutterDesktopViewGetGraphicsAdapter(view);
  if (adapter == nullptr)
    return;
  DXGI_ADAPTER_DESC desc = {};
  adapter->GetDesc(&desc);
  g_angle_adapter_luid = desc.AdapterLuid;
  g_angle_adapter_luid_valid = true;
  adapter->Release();
}

// Returns the captured ANGLE adapter LUID, or false when the engine did not
// expose it.
bool GetAngleAdapterLuid(LUID* out_luid) {
  if (out_luid == nullptr || !g_angle_adapter_luid_valid)
    return false;
  *out_luid = g_angle_adapter_luid;
  return true;
}

}  // namespace trtc
}  // namespace liteav

extern "C" {
FLUTTER_PLUGIN_EXPORT void LiteavPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  if (registrar == nullptr) {
    return;
  }

  auto* windows_registrar =
      flutter::PluginRegistrarManager::GetInstance()->GetRegistrar<flutter::PluginRegistrarWindows>(
          registrar);
  if (windows_registrar == nullptr) {
    return;
  }

  auto* texture_registrar = FlutterDesktopRegistrarGetTextureRegistrar(registrar);
  if (texture_registrar == nullptr) {
    return;
  }

  liteav::trtc::CaptureAngleAdapterLuid(registrar);

  liteav::trtc::LiteAVPlugin::RegisterWithRegistrar(windows_registrar, texture_registrar);
}
}  // extern "C"

namespace liteav {
namespace trtc {

namespace {

const char kMainMethodChannelName[] = "trtc_flutter_sdk/main_method_channel";
const char kMainEventChannelName[] = "trtc_flutter_sdk/main_event_channel";
const char kMethodGetPlatformVersion[] = "getPlatformVersion";
const char kNamespaceSeparator = '.';

}  // namespace

void LiteAVPlugin::RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar,
                                         FlutterDesktopTextureRegistrarRef texture_registrar) {
  auto plugin = std::make_unique<LiteAVPlugin>(texture_registrar);

  plugin->OnAttachedToEngine(registrar->messenger());

  plugin->main_method_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      registrar->messenger(), kMainMethodChannelName, &flutter::StandardMethodCodec::GetInstance());
  plugin->main_method_channel_->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto& call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

LiteAVPlugin::LiteAVPlugin(FlutterDesktopTextureRegistrarRef texture_registrar)
    : texture_registrar_(texture_registrar) {}

LiteAVPlugin::~LiteAVPlugin() {
  DetachAndCleanup();
}

void LiteAVPlugin::OnAttachedToEngine(flutter::BinaryMessenger* messenger) {
  main_event_bus_ = std::make_unique<FlutterEventBus>(kMainEventChannelName);
  main_event_bus_->Init(messenger);

  RegisterSubPlugin(std::make_unique<TRTCPlugin>(texture_registrar_, main_event_bus_.get()));

  for (auto& entry : sub_plugins_) {
    entry.second->OnAttachedToEngine(messenger);
  }
}

void LiteAVPlugin::RegisterSubPlugin(std::unique_ptr<BasePlugin> sub_plugin) {
  std::string plugin_name = sub_plugin->GetPluginName();
  std::string key = !plugin_name.empty() ? plugin_name : typeid(*sub_plugin).name();
  sub_plugins_[key] = std::move(sub_plugin);
}

void LiteAVPlugin::DetachAndCleanup() {
  main_method_channel_.reset();

  for (auto& entry : sub_plugins_) {
    entry.second->OnDetachedFromEngine();
  }
  sub_plugins_.clear();
  if (main_event_bus_) {
    main_event_bus_->Dispose();
    main_event_bus_.reset();
  }
}

void LiteAVPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method = method_call.method_name();

  if (method == kMethodGetPlatformVersion) {
    std::ostringstream version_stream;
    version_stream << "Windows ";
    if (IsWindows10OrGreater()) {
      version_stream << "10+";
    } else if (IsWindows8OrGreater()) {
      version_stream << "8";
    } else if (IsWindows7OrGreater()) {
      version_stream << "7";
    }
    result->Success(flutter::EncodableValue(version_stream.str()));
    return;
  }

  auto pos = method.find(kNamespaceSeparator);
  if (pos != std::string::npos && pos > 0) {
    auto it = sub_plugins_.find(method.substr(0, pos));
    if (it != sub_plugins_.end()) {
      it->second->HandleMethod(method_call, std::move(result));
      return;
    }
  }

  result->NotImplemented();
}

}  // namespace trtc
}  // namespace liteav
