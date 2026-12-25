// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer.h"
#include <mutex>
#include <string>
#include "../common/log.h"

TRTCVideoRenderer::TRTCVideoRenderer(int64_t view_id) : view_id_(view_id) {
  TRTCLog("TRTCVideoRenderer", "constructor, viewId: " + std::to_string(view_id_) + ", renderer: " +
                                   std::to_string(reinterpret_cast<uintptr_t>(this)));
}

TRTCVideoRenderer::~TRTCVideoRenderer() {
  TRTCLog("TRTCVideoRenderer", "destructor, viewId: " + std::to_string(view_id_) + ", renderer: " +
                                   std::to_string(reinterpret_cast<uintptr_t>(this)));
  std::lock_guard<std::mutex> lock(renderer_mutex_);
  if (plugin_global_ref_release_callback_ && trtc_plugin_) {
    plugin_global_ref_release_callback_(trtc_plugin_);
  }
  trtc_plugin_ = nullptr;
  plugin_global_ref_release_callback_ = nullptr;
  render_event_callback_ = nullptr;
}

void TRTCVideoRenderer::RenderVideoFrame(const trtc_video_frame_t* frame) {
  if (!frame)
    return;
  const int width = static_cast<int>(frame->width);
  const int height = static_cast<int>(frame->height);
  if (width <= 0 || height <= 0) {
    return;
  }

  std::lock_guard<std::mutex> lock(renderer_mutex_);
  if (frame->buffer_type != trtc_video_consts::TRTCVideoBufferType_Buffer) {
    ReportSizeIfChanged(width, height);
    OnRenderVideoFrame(frame);
    return;
  }

  ReportSizeIfChanged(width, height);
  if (frame->data == nullptr) {
    return;
  }
  if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_I420) {
    bgra_scratch_.resize(static_cast<size_t>(width) * height * 4);
    I420ToBgra(reinterpret_cast<const uint8_t*>(frame->data), width, height, bgra_scratch_.data());
    OnRenderVideoPixelFrame(bgra_scratch_.data(), width, height);
    return;
  }
  if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_BGRA32) {
    OnRenderVideoPixelFrame(reinterpret_cast<const uint8_t*>(frame->data), width, height);
    return;
  }
  if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_RGBA32) {
    bgra_scratch_.resize(static_cast<size_t>(width) * height * 4);
    RgbaToBgra(reinterpret_cast<const uint8_t*>(frame->data), static_cast<size_t>(width) * height,
               bgra_scratch_.data());
    OnRenderVideoPixelFrame(bgra_scratch_.data(), width, height);
    return;
  }

  TRTCLog("TRTCVideoRenderer",
          "drop frame: unsupported buffer pixel format: " + std::to_string(frame->video_format) +
              ", viewId: " + std::to_string(view_id_),
          log_error);
}

void TRTCVideoRenderer::SetFillMode(int fill_mode) {
  std::lock_guard<std::mutex> lock(renderer_mutex_);
  if (fill_mode_ == fill_mode)
    return;
  fill_mode_ = fill_mode;
  EmitRenderEvent();
}

void TRTCVideoRenderer::SetRenderEventCallback(
    void* plugin,
    TRTCRenderEventCallback callback,
    ReleasePluginGlobalRefCallback plugin_global_ref_release_callback) {
  std::lock_guard<std::mutex> lock(renderer_mutex_);
  if (plugin_global_ref_release_callback_ && trtc_plugin_ && trtc_plugin_ != plugin) {
    plugin_global_ref_release_callback_(trtc_plugin_);
  }
  render_event_callback_ = callback;
  trtc_plugin_ = plugin;
  plugin_global_ref_release_callback_ = plugin_global_ref_release_callback;
}

void TRTCVideoRenderer::I420ToBgra(const uint8_t* src, int width, int height, uint8_t* dst) {
  const int y_stride = width;
  const int c_stride = width / 2;
  const uint8_t* y_plane = src;
  const uint8_t* u_plane = y_plane + y_stride * height;
  const uint8_t* v_plane = u_plane + c_stride * (height / 2);

  auto clip = [](int v) -> uint8_t {
    if (v < 0)
      return 0;
    if (v > 255)
      return 255;
    return static_cast<uint8_t>(v);
  };

  for (int j = 0; j < height; ++j) {
    const uint8_t* y_row = y_plane + j * y_stride;
    const uint8_t* u_row = u_plane + (j / 2) * c_stride;
    const uint8_t* v_row = v_plane + (j / 2) * c_stride;
    uint8_t* dst_row = dst + j * width * 4;
    for (int i = 0; i < width; ++i) {
      const int c = static_cast<int>(y_row[i]) - 16;
      const int d = static_cast<int>(u_row[i / 2]) - 128;
      const int e = static_cast<int>(v_row[i / 2]) - 128;
      const int r = (298 * c + 409 * e + 128) >> 8;
      const int g = (298 * c - 100 * d - 208 * e + 128) >> 8;
      const int b = (298 * c + 516 * d + 128) >> 8;
      uint8_t* p = dst_row + i * 4;
      p[0] = clip(b);
      p[1] = clip(g);
      p[2] = clip(r);
      p[3] = 255;
    }
  }
}

void TRTCVideoRenderer::RgbaToBgra(const uint8_t* src, size_t pixel_count, uint8_t* dst) {
  const uint32_t* src32 = reinterpret_cast<const uint32_t*>(src);
  uint32_t* dst32 = reinterpret_cast<uint32_t*>(dst);
  for (size_t i = 0; i < pixel_count; ++i) {
    const uint32_t pixel = src32[i];
    // Swap the R and B bytes (symmetric: converts RGBA32 <-> BGRA32).
    dst32[i] =
        (pixel & 0xFF00FF00u) | ((pixel & 0x00FF0000u) >> 16) | ((pixel & 0x000000FFu) << 16);
  }
}

void TRTCVideoRenderer::ReportSizeIfChanged(int width, int height) {
  if (width <= 0 || height <= 0)
    return;
  if (last_width_ == width && last_height_ == height)
    return;
  last_width_ = width;
  last_height_ = height;

  EmitRenderEvent();
}

void TRTCVideoRenderer::EmitRenderEvent() {
  TRTCRenderEventCallback callback = render_event_callback_;
  if (callback == nullptr || view_id_ < 0)
    return;
  callback(trtc_plugin_, view_id_, last_width_, last_height_, fill_mode_);
}
