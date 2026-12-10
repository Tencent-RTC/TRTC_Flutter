// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer_windows.h"

#include <d3d11.h>
#include <dxgi.h>
#include <windows.h>

#include <cstdio>

#include "../../lib/native/common/log.h"

namespace liteav {
namespace trtc {
// Defined in liteav_plugin.cpp; returns the ANGLE adapter LUID captured at
// plugin registration, or false when the engine did not expose it. Used to
// anchor our shared-texture device on the same adapter.
bool GetAngleAdapterLuid(LUID* out_luid);
}  // namespace trtc
}  // namespace liteav

namespace {

constexpr UINT kSharedTextureBindFlags = D3D11_BIND_SHADER_RESOURCE | D3D11_BIND_RENDER_TARGET;

bool SameLuid(const LUID& a, const LUID& b) {
  return a.HighPart == b.HighPart && a.LowPart == b.LowPart;
}

// Returns the LUID of the adapter a D3D11 device lives on. Zero LUID on
// failure, which never matches a real adapter.
LUID GetAdapterLuid(ID3D11Device* device) {
  LUID luid = {};
  if (device == nullptr)
    return luid;
  Microsoft::WRL::ComPtr<IDXGIDevice> dxgi_device;
  if (FAILED(device->QueryInterface(IID_PPV_ARGS(&dxgi_device))))
    return luid;
  Microsoft::WRL::ComPtr<IDXGIAdapter> adapter;
  if (FAILED(dxgi_device->GetAdapter(&adapter)))
    return luid;
  DXGI_ADAPTER_DESC desc = {};
  adapter->GetDesc(&desc);
  return desc.AdapterLuid;
}

Microsoft::WRL::ComPtr<IDXGIAdapter> FindAdapterByLuid(const LUID& luid) {
  Microsoft::WRL::ComPtr<IDXGIFactory1> factory;
  if (FAILED(CreateDXGIFactory1(IID_PPV_ARGS(&factory))))
    return nullptr;
  for (UINT i = 0;; ++i) {
    Microsoft::WRL::ComPtr<IDXGIAdapter1> adapter;
    if (FAILED(factory->EnumAdapters1(i, &adapter)))
      break;
    DXGI_ADAPTER_DESC1 desc = {};
    adapter->GetDesc1(&desc);
    if (SameLuid(desc.AdapterLuid, luid))
      return adapter;
  }
  return nullptr;
}

// [diagnostic] Log which GPU adapter a D3D11 device lives on, so we can compare
// it with the ANGLE adapter. If they differ, the legacy DXGI shared handle
// cannot be opened cross-adapter and the preview goes black (P1-9).
void LogDeviceAdapter(ID3D11Device* device, const char* source, int64_t view_id) {
  if (device == nullptr)
    return;
  Microsoft::WRL::ComPtr<IDXGIDevice> dxgi_device;
  if (FAILED(device->QueryInterface(IID_PPV_ARGS(&dxgi_device))))
    return;
  Microsoft::WRL::ComPtr<IDXGIAdapter> adapter;
  if (FAILED(dxgi_device->GetAdapter(&adapter)))
    return;
  DXGI_ADAPTER_DESC desc = {};
  adapter->GetDesc(&desc);
  char name[128] = {};
  WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, name, sizeof(name), nullptr, nullptr);
  TRTCLog("TRTCVideoRendererWindows",
          std::string("[diag] shared device adapter (") + source + "): " + name +
              ", LUID=" + std::to_string(desc.AdapterLuid.HighPart) + ":" +
              std::to_string(static_cast<uint32_t>(desc.AdapterLuid.LowPart)) +
              ", viewId: " + std::to_string(view_id),
          log_error);
}

// [diagnostic] Log the ANGLE adapter (captured at plugin registration as a LUID)
// alongside the shared device adapter, so the two can be compared in the log.
void LogAngleAdapter() {
  LUID angle_luid = {};
  if (!liteav::trtc::GetAngleAdapterLuid(&angle_luid)) {
    TRTCLog("TRTCVideoRendererWindows", "[diag] ANGLE adapter: unavailable", log_error);
    return;
  }
  Microsoft::WRL::ComPtr<IDXGIAdapter> adapter = FindAdapterByLuid(angle_luid);
  if (!adapter)
    return;
  DXGI_ADAPTER_DESC desc = {};
  adapter->GetDesc(&desc);
  char name[128] = {};
  WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, name, sizeof(name), nullptr, nullptr);
  TRTCLog("TRTCVideoRendererWindows",
          std::string("[diag] ANGLE adapter: ") + name +
              ", LUID=" + std::to_string(desc.AdapterLuid.HighPart) + ":" +
              std::to_string(static_cast<uint32_t>(desc.AdapterLuid.LowPart)),
          log_error);
}

}  // namespace

void TRTCVideoRendererWindows::SetTextureContext(void* registrar, int64_t texture_id) {
  std::lock_guard<std::mutex> lock(mutex_);
  registrar_ = static_cast<FlutterDesktopTextureRegistrarRef>(registrar);
  texture_id_ = texture_id;
}

void TRTCVideoRendererWindows::OnRenderVideoFrame(const trtc_video_frame_t* frame) {
  if (!frame || !frame->texture)
    return;
  auto* tex = static_cast<ID3D11Texture2D*>(frame->texture->d3d11_texture_id);
  if (!tex)
    return;

  std::lock_guard<std::mutex> lock(mutex_);

  if (frame_pending_)
    return;

  Microsoft::WRL::ComPtr<ID3D11Device> src_device;
  tex->GetDevice(&src_device);
  if (!src_device)
    return;

  // [diagnostic] Log the adapter of the SDK frame texture device whenever it
  // changes, so the log shows all three: SDK source / our own / ANGLE.
  const LUID src_luid = GetAdapterLuid(src_device.Get());
  if (!last_src_luid_valid_ || !SameLuid(src_luid, last_src_luid_)) {
    last_src_luid_ = src_luid;
    last_src_luid_valid_ = true;
    LogDeviceAdapter(src_device.Get(), "sdk-frame", GetViewId());
  }

  D3D11_TEXTURE2D_DESC desc = {};
  tex->GetDesc(&desc);
  if (desc.Format != DXGI_FORMAT_B8G8R8A8_UNORM) {
    TRTCLog("TRTCVideoRendererWindows",
            "drop frame: unsupported texture format: " + std::to_string(desc.Format) +
                ", viewId: " + std::to_string(GetViewId()),
            log_error);
    return;
  }

  // Own device is anchored on the ANGLE adapter, so the shared handle we hand
  // out is always openable by the engine (P1-9).
  if (!EnsureOwnDevice())
    return;
  if (!EnsureSharedTexture(static_cast<int>(desc.Width), static_cast<int>(desc.Height), desc.Format,
                           kSharedTextureBindFlags)) {
    CheckDeviceRemoved();
    return;
  }

  // Dispatch by adapter LUID: same adapter -> reopen the SDK texture on our
  // device and GPU-GPU copy; cross adapter -> staging readback + upload.
  bool copied = false;
  if (SameLuid(src_luid, GetAdapterLuid(device_.Get()))) {
    copied = CopyViaOpenShared(tex);
  }
  if (!copied) {
    copied = CopyViaStagingReadback(tex, src_device.Get(), static_cast<int>(desc.Width),
                                    static_cast<int>(desc.Height));
  }
  if (!copied)
    return;

  context_->Flush();

  width_ = static_cast<int>(frame->width);
  height_ = static_cast<int>(frame->height);
  frame_pending_ = true;
  NotifyFrameAvailableLocked();
}

void TRTCVideoRendererWindows::OnRenderVideoPixelFrame(const uint8_t* bgra, int width, int height) {
  if (!bgra || width <= 0 || height <= 0)
    return;

  std::lock_guard<std::mutex> lock(mutex_);

  if (frame_pending_)
    return;

  if (!EnsureOwnDevice())
    return;
  if (!EnsureSharedTexture(width, height, DXGI_FORMAT_B8G8R8A8_UNORM, kSharedTextureBindFlags)) {
    CheckDeviceRemoved();
    return;
  }

  context_->UpdateSubresource(shared_texture_.Get(), 0, nullptr, bgra, static_cast<UINT>(width) * 4,
                              0);
  context_->Flush();

  width_ = width;
  height_ = height;
  frame_pending_ = true;
  NotifyFrameAvailableLocked();
}

const FlutterDesktopGpuSurfaceDescriptor* TRTCVideoRendererWindows::GetGpuSurfaceDescriptor(
    void (*release_callback)(void* release_context),
    void* release_context) {
  std::lock_guard<std::mutex> lock(mutex_);

  frame_pending_ = false;

  if (!shared_handle_)
    return nullptr;

  gpu_surface_.struct_size = sizeof(gpu_surface_);
  gpu_surface_.handle = shared_handle_;
  gpu_surface_.width = static_cast<size_t>(width_);
  gpu_surface_.height = static_cast<size_t>(height_);
  gpu_surface_.visible_width = static_cast<size_t>(width_);
  gpu_surface_.visible_height = static_cast<size_t>(height_);
  gpu_surface_.format = kFlutterDesktopPixelFormatBGRA8888;
  gpu_surface_.release_callback = release_callback;
  gpu_surface_.release_context = release_context;
  return &gpu_surface_;
}

bool TRTCVideoRendererWindows::EnsureOwnDevice() {
  if (device_ && context_)
    return true;

  const UINT flags = D3D11_CREATE_DEVICE_BGRA_SUPPORT;
  Microsoft::WRL::ComPtr<ID3D11Device> device;
  Microsoft::WRL::ComPtr<ID3D11DeviceContext> context;

  // Preferred: create on the same adapter ANGLE uses, so the legacy shared
  // handle we hand out is always openable by the engine (P1-9).
  LUID angle_luid = {};
  if (liteav::trtc::GetAngleAdapterLuid(&angle_luid)) {
    Microsoft::WRL::ComPtr<IDXGIAdapter> adapter = FindAdapterByLuid(angle_luid);
    if (adapter) {
      D3D11CreateDevice(adapter.Get(), D3D_DRIVER_TYPE_UNKNOWN, nullptr, flags, nullptr, 0,
                        D3D11_SDK_VERSION, &device, nullptr, &context);
    }
  }

  // Fallback: default hardware adapter (behaves like before), then WARP.
  if (!device || !context) {
    if (FAILED(D3D11CreateDevice(nullptr, D3D_DRIVER_TYPE_HARDWARE, nullptr, flags, nullptr, 0,
                                 D3D11_SDK_VERSION, &device, nullptr, &context))) {
      D3D11CreateDevice(nullptr, D3D_DRIVER_TYPE_WARP, nullptr, flags, nullptr, 0,
                        D3D11_SDK_VERSION, &device, nullptr, &context);
    }
  }

  if (!device || !context) {
    TRTCLog("TRTCVideoRendererWindows",
            "D3D11 device creation failed, viewId: " + std::to_string(GetViewId()), log_error);
    return false;
  }
  device_ = device;
  context_ = context;
  LogDeviceAdapter(device_.Get(), "own", GetViewId());
  LogAngleAdapter();
  return true;
}

bool TRTCVideoRendererWindows::CopyViaOpenShared(ID3D11Texture2D* source) {
  Microsoft::WRL::ComPtr<IDXGIResource> resource;
  if (FAILED(source->QueryInterface(IID_PPV_ARGS(&resource))))
    return false;
  HANDLE handle = nullptr;
  if (FAILED(resource->GetSharedHandle(&handle)) || handle == nullptr)
    return false;

  Microsoft::WRL::ComPtr<ID3D11Texture2D> opened;
  if (FAILED(device_->OpenSharedResource(handle, IID_PPV_ARGS(&opened))) || !opened)
    return false;

  context_->CopySubresourceRegion(shared_texture_.Get(), 0, 0, 0, 0, opened.Get(), 0, nullptr);
  return true;
}

bool TRTCVideoRendererWindows::CopyViaStagingReadback(ID3D11Texture2D* source,
                                                      ID3D11Device* source_device,
                                                      int width,
                                                      int height) {
  // (Re)create the staging texture when the source device or size changed.
  if (!staging_texture_ || staging_device_.Get() != source_device || staging_width_ != width ||
      staging_height_ != height) {
    D3D11_TEXTURE2D_DESC desc = {};
    desc.Width = static_cast<UINT>(width);
    desc.Height = static_cast<UINT>(height);
    desc.MipLevels = 1;
    desc.ArraySize = 1;
    desc.Format = DXGI_FORMAT_B8G8R8A8_UNORM;
    desc.SampleDesc.Count = 1;
    desc.Usage = D3D11_USAGE_STAGING;
    desc.CPUAccessFlags = D3D11_CPU_ACCESS_READ;

    Microsoft::WRL::ComPtr<ID3D11Texture2D> staging;
    if (FAILED(source_device->CreateTexture2D(&desc, nullptr, &staging)) || !staging)
      return false;
    staging_texture_ = staging;
    staging_device_ = source_device;
    staging_width_ = width;
    staging_height_ = height;
  }

  Microsoft::WRL::ComPtr<ID3D11DeviceContext> src_context;
  source_device->GetImmediateContext(&src_context);
  if (!src_context)
    return false;

  // Copy GPU -> staging on the source device, wait for it (Map blocks), then
  // upload the pixels into our shared texture on our own device.
  src_context->CopyResource(staging_texture_.Get(), source);
  src_context->Flush();

  D3D11_MAPPED_SUBRESOURCE mapped = {};
  if (FAILED(src_context->Map(staging_texture_.Get(), 0, D3D11_MAP_READ, 0, &mapped)))
    return false;
  context_->UpdateSubresource(shared_texture_.Get(), 0, nullptr, mapped.pData, mapped.RowPitch, 0);
  src_context->Unmap(staging_texture_.Get(), 0);
  return true;
}

void TRTCVideoRendererWindows::CheckDeviceRemoved() {
  if (!device_)
    return;
  const HRESULT reason = device_->GetDeviceRemovedReason();
  if (reason == S_OK)
    return;
  char reason_hex[16] = {};
  snprintf(reason_hex, sizeof(reason_hex), "0x%08X", static_cast<uint32_t>(reason));
  TRTCLog("TRTCVideoRendererWindows",
          std::string("D3D11 device removed, reason=") + reason_hex +
              ", viewId: " + std::to_string(GetViewId()) + ", recreating next frame",
          log_error);
  ReleaseSharedTarget();
}

bool TRTCVideoRendererWindows::EnsureSharedTexture(int width,
                                                   int height,
                                                   DXGI_FORMAT format,
                                                   UINT bind_flags) {
  if (shared_texture_ && shared_width_ == width && shared_height_ == height &&
      shared_format_ == format && shared_bind_flags_ == bind_flags) {
    return true;
  }

  ReleaseSharedTexture();

  if (!device_) {
    return false;
  }

  D3D11_TEXTURE2D_DESC desc = {};
  desc.Width = static_cast<UINT>(width);
  desc.Height = static_cast<UINT>(height);
  desc.MipLevels = 1;
  desc.ArraySize = 1;
  desc.Format = format;
  desc.SampleDesc.Count = 1;
  desc.Usage = D3D11_USAGE_DEFAULT;
  desc.BindFlags = bind_flags;
  desc.MiscFlags = D3D11_RESOURCE_MISC_SHARED;

  // 事务式初始化：全部成功后才提交到成员，避免半初始化状态。
  Microsoft::WRL::ComPtr<ID3D11Texture2D> texture;
  Microsoft::WRL::ComPtr<IDXGIResource> resource;
  HANDLE shared_handle = nullptr;

  if (FAILED(device_->CreateTexture2D(&desc, nullptr, &texture)) || !texture) {
    return false;
  }
  if (FAILED(texture.As(&resource))) {
    return false;
  }
  if (FAILED(resource->GetSharedHandle(&shared_handle)) || shared_handle == nullptr) {
    return false;
  }

  shared_texture_ = texture;
  shared_resource_ = resource;
  shared_handle_ = shared_handle;
  shared_width_ = width;
  shared_height_ = height;
  shared_format_ = format;
  shared_bind_flags_ = bind_flags;
  return true;
}

void TRTCVideoRendererWindows::ReleaseSharedTexture() {
  shared_resource_.Reset();
  shared_texture_.Reset();
  shared_handle_ = nullptr;
  shared_width_ = 0;
  shared_height_ = 0;
  shared_format_ = DXGI_FORMAT_UNKNOWN;
  shared_bind_flags_ = 0;
}

void TRTCVideoRendererWindows::ReleaseSharedTarget() {
  ReleaseSharedTexture();
  staging_texture_.Reset();
  staging_device_.Reset();
  staging_width_ = 0;
  staging_height_ = 0;
  context_.Reset();
  device_.Reset();
}

void TRTCVideoRendererWindows::NotifyFrameAvailableLocked() {
  if (registrar_ != nullptr && texture_id_ != 0) {
    FlutterDesktopTextureRegistrarMarkExternalTextureFrameAvailable(registrar_, texture_id_);
  }
}

TRTCVideoRendererWindows::~TRTCVideoRendererWindows() {
  std::lock_guard<std::mutex> lock(mutex_);
  ReleaseSharedTarget();
  width_ = 0;
  height_ = 0;
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererWindows::CreateVideoRenderer(int64_t view_id) {
  return std::make_shared<TRTCVideoRendererWindows>(view_id);
}
