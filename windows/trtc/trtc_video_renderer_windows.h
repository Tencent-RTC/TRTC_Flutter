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
  bool EnsureSharedDevice(ID3D11Device* external_device);
  bool EnsureSharedTexture(int width, int height, DXGI_FORMAT format, UINT bind_flags);
  void ReleaseSharedTexture();
  void ReleaseSharedTarget();
  // 调用方必须持有 mutex_。
  void NotifyFrameAvailableLocked();

  std::mutex mutex_;
  FlutterDesktopGpuSurfaceDescriptor gpu_surface_{};
  int width_ = 0;
  int height_ = 0;
  FlutterDesktopTextureRegistrarRef registrar_ = nullptr;
  int64_t texture_id_ = 0;
  bool frame_pending_ = false;

  // [diagnostic] Multi-GPU (P1-9) logging state: logs the ANGLE adapter once
  // and the SDK frame-texture adapter whenever it changes.
  LUID last_src_luid_{};
  bool last_src_luid_valid_ = false;
  bool angle_adapter_logged_ = false;

  Microsoft::WRL::ComPtr<ID3D11Device> device_;
  Microsoft::WRL::ComPtr<ID3D11DeviceContext> context_;
  Microsoft::WRL::ComPtr<ID3D11Texture2D> shared_texture_;
  Microsoft::WRL::ComPtr<IDXGIResource> shared_resource_;
  HANDLE shared_handle_ = nullptr;
  int shared_width_ = 0;
  int shared_height_ = 0;
  DXGI_FORMAT shared_format_ = DXGI_FORMAT_UNKNOWN;
  UINT shared_bind_flags_ = 0;
};

#endif  // SDK_TRTC_FLUTTER_WINDOWS_TRTC_TRTC_VIDEO_RENDERER_WINDOWS_H_
