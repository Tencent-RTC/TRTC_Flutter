// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H

#include <stdint.h>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>
#include "../sdk/trtc_cloud_callback.h"
#include "../sdk/trtc_cloud_type.h"

#ifdef __cplusplus
typedef void (*TRTCRenderEventCallback)(int64_t view_id, int width, int height, int fill_mode);
static const std::string_view kDeviceCameraTestUserId = "trtcDeviceCameraTest";

class TRTCVideoRenderer {
 public:
  explicit TRTCVideoRenderer(int64_t view_id) { view_id_ = view_id; }
  virtual ~TRTCVideoRenderer();

  TRTCVideoRenderer(const TRTCVideoRenderer&) = delete;
  TRTCVideoRenderer& operator=(const TRTCVideoRenderer&) = delete;
  TRTCVideoRenderer(TRTCVideoRenderer&&) = delete;
  TRTCVideoRenderer& operator=(TRTCVideoRenderer&&) = delete;

  bool BindVideoStream(trtc_cloud trtc_instance, const std::string& user_id, int stream_type);
  void UnbindVideoStream();
  void RenderVideoFrame(const trtc_video_frame_t* frame);

  void SetFillMode(int fill_mode);
  void SetRenderEventCallback(TRTCRenderEventCallback callback);
  virtual void SetRenderWindow(void*) {}

  trtc_cloud GetTRTCCloud() const { return trtc_instance_; }
  const std::string& GetUserId() const { return user_id_; }
  int GetStreamType() const { return stream_type_; }
  int64_t GetViewId() const { return view_id_; }

 protected:
  virtual void OnRenderVideoFrame(const trtc_video_frame_t* frame) = 0;
  virtual void OnRenderVideoPixelFrame(const uint8_t*, int, int) {}

 private:
  void I420ToBgra(const uint8_t* src, int width, int height, uint8_t* dst);
  void RgbaToBgra(const uint8_t* src, size_t pixel_count, uint8_t* dst);

  void ReportSizeIfChanged(int width, int height);
  void EmitRenderEvent();

  int stream_type_ = 0;
  int last_width_ = 0;
  int last_height_ = 0;
  int fill_mode_ = 0;
  int64_t view_id_ = -1;
  std::string user_id_;
  std::vector<uint8_t> bgra_scratch_;
  trtc_cloud trtc_instance_ = nullptr;
  trtc_video_render_callback video_render_callback_ = nullptr;
  TRTCRenderEventCallback render_event_callback_ = nullptr;
  std::mutex renderer_mutex_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_H
