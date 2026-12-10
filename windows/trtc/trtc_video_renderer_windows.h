// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_VIDEO_RENDERER_WINDOWS_H_
#define SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_VIDEO_RENDERER_WINDOWS_H_

#include "../../lib/native/renderer/trtc_video_renderer.h"

#include <flutter_texture_registrar.h>

#include <d3d11.h>
#include <dxgi.h>
#include <windows.h>
#include <wrl/client.h>

#include <cstdint>
#include <memory>
#include <mutex>

class TRTCVideoRendererWindows : public TRTCVideoRenderer {
 public:
  explicit TRTCVideoRendererWindows(int64_t view_id) : TRTCVideoRenderer(view_id) {}
  ~TRTCVideoRendererWindows() override;

  TRTCVideoRendererWindows(const TRTCVideoRendererWindows&) = delete;
  TRTCVideoRendererWindows& operator=(const TRTCVideoRendererWindows&) = delete;
  TRTCVideoRendererWindows(TRTCVideoRendererWindows&&) = delete;
  TRTCVideoRendererWindows& operator=(TRTCVideoRendererWindows&&) = delete;

  static std::shared_ptr<TRTCVideoRenderer> CreateVideoRenderer(int64_t view_id);

  void SetTextureContext(void* registrar, int64_t texture_id);

  const FlutterDesktopGpuSurfaceDescriptor* GetGpuSurfaceDescriptor(
      void (*release_callback)(void* release_context),
      void* release_context);

 protected:
  void OnRenderVideoFrame(const trtc_video_frame_t* frame) override;
  void OnRenderVideoPixelFrame(const uint8_t* bgra, int width, int height) override;

 private:
  // Creates (once) our own D3D11 device anchored on the ANGLE adapter LUID, so
  // the legacy shared handle we hand out is always openable by the engine.
  // Falls back to the default hardware adapter, then WARP. (P1-9)
  bool EnsureOwnDevice();
  bool EnsureSharedTexture(int width, int height, DXGI_FORMAT format, UINT bind_flags);
  void ReleaseSharedTexture();
  void ReleaseSharedTarget();
  // 调用方必须持有 mutex_。
  void NotifyFrameAvailableLocked();

  // Same-adapter path: reopen the SDK frame texture on our device via its
  // shared handle, then GPU-GPU copy. Returns false when the texture is not
  // shareable or the open fails (caller then falls back to staging readback).
  bool CopyViaOpenShared(ID3D11Texture2D* source);
  // Cross-adapter path: stage the frame back to CPU on the source device, then
  // upload into our shared texture. Slower but always produces a picture.
  bool CopyViaStagingReadback(ID3D11Texture2D* source,
                              ID3D11Device* source_device,
                              int width,
                              int height);
  // P1-10: on failure paths, recreate the device if it was removed (TDR etc.).
  void CheckDeviceRemoved();

  std::mutex mutex_;
  FlutterDesktopGpuSurfaceDescriptor gpu_surface_{};
  int width_ = 0;
  int height_ = 0;
  FlutterDesktopTextureRegistrarRef registrar_ = nullptr;
  int64_t texture_id_ = 0;
  bool frame_pending_ = false;

  Microsoft::WRL::ComPtr<ID3D11Device> device_;
  Microsoft::WRL::ComPtr<ID3D11DeviceContext> context_;
  Microsoft::WRL::ComPtr<ID3D11Texture2D> shared_texture_;
  Microsoft::WRL::ComPtr<IDXGIResource> shared_resource_;
  HANDLE shared_handle_ = nullptr;
  int shared_width_ = 0;
  int shared_height_ = 0;
  DXGI_FORMAT shared_format_ = DXGI_FORMAT_UNKNOWN;
  UINT shared_bind_flags_ = 0;

  // CPU_READ staging texture used by the cross-adapter readback path. Cached
  // and recreated when the source device or the frame size/format changes.
  Microsoft::WRL::ComPtr<ID3D11Texture2D> staging_texture_;
  Microsoft::WRL::ComPtr<ID3D11Device> staging_device_;
  int staging_width_ = 0;
  int staging_height_ = 0;

  // [diagnostic] Adapter LUID of the last SDK frame texture device, logged once
  // whenever it changes (the SDK pool keeps it stable per stream).
  LUID last_src_luid_ = {};
  bool last_src_luid_valid_ = false;
};

#endif  // SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_VIDEO_RENDERER_WINDOWS_H_
