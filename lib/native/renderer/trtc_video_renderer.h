// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H

#include <stdint.h>
#include <mutex>
#include <string>
#include <vector>
#include "../sdk/trtc_cloud_callback.h"
#include "../sdk/trtc_cloud_type.h"

#ifdef __cplusplus
typedef void (
    *TRTCRenderEventCallback)(void* plugin, int64_t view_id, int width, int height, int fill_mode);
typedef void (*ReleasePluginGlobalRefCallback)(void* plugin);
constexpr char kDeviceCameraTestUserId[] = "trtcDeviceCameraTest";

// Mirrored from sdk/api/trtc/cpp/TRTCTypeDef.h. Apple NS_ENUM headers use a
// different numbering, so these values must remain in a C++ namespace.
namespace trtc_video_consts {
enum TRTCVideoPixelFormat {
  TRTCVideoPixelFormat_Unknown = 0,
  TRTCVideoPixelFormat_I420 = 1,
  TRTCVideoPixelFormat_Texture_2D = 2,
  TRTCVideoPixelFormat_BGRA32 = 3,
  TRTCVideoPixelFormat_NV21 = 4,
  TRTCVideoPixelFormat_RGBA32 = 5,
};

enum TRTCVideoBufferType {
  TRTCVideoBufferType_Unknown = 0,
  TRTCVideoBufferType_Buffer = 1,
  TRTCVideoBufferType_Texture = 3,
  TRTCVideoBufferType_TextureD3D11 = 4,
  TRTCVideoBufferType_PixelBuffer = 5,
};
}  // namespace trtc_video_consts

class TRTCVideoRenderer {
 public:
  explicit TRTCVideoRenderer(int64_t view_id);
  virtual ~TRTCVideoRenderer();

  TRTCVideoRenderer(const TRTCVideoRenderer&) = delete;
  TRTCVideoRenderer& operator=(const TRTCVideoRenderer&) = delete;
  TRTCVideoRenderer(TRTCVideoRenderer&&) = delete;
  TRTCVideoRenderer& operator=(TRTCVideoRenderer&&) = delete;

  void RenderVideoFrame(const trtc_video_frame_t* frame);

  void SetFillMode(int fill_mode);
  void SetRenderEventCallback(
      void* plugin = nullptr,
      TRTCRenderEventCallback callback = nullptr,
      ReleasePluginGlobalRefCallback plugin_global_ref_release_callback = nullptr);
  virtual void SetRenderWindow(void*) {}

  int64_t GetViewId() const { return view_id_; }

 protected:
  virtual void OnRenderVideoFrame(const trtc_video_frame_t* frame) = 0;
  virtual void OnRenderVideoPixelFrame(const uint8_t*, int, int) {}

 private:
  void I420ToBgra(const uint8_t* src, int width, int height, uint8_t* dst);
  void RgbaToBgra(const uint8_t* src, size_t pixel_count, uint8_t* dst);

  void ReportSizeIfChanged(int width, int height);
  void EmitRenderEvent();

  int last_width_ = 0;
  int last_height_ = 0;
  int fill_mode_ = 0;
  int64_t view_id_ = -1;
  std::vector<uint8_t> bgra_scratch_;
  TRTCRenderEventCallback render_event_callback_ = nullptr;
  void* trtc_plugin_ = nullptr;
  ReleasePluginGlobalRefCallback plugin_global_ref_release_callback_ = nullptr;
  std::mutex renderer_mutex_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H
