// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer.h"
#include <mutex>
#include <string>
#include "../common/log.h"
#include "../common/sdk_symbol.h"
#include "../sdk/trtc_cloud.h"
#include "../sdk/trtc_cloud_callback.h"
#include "../sdk/tx_device_manager.h"
#include "trtc_video_renderer_manager.h"

static bool is_camera_test_user(const char* user_id) {
  return user_id != nullptr && kDeviceCameraTestUserId == std::string_view(user_id);
}

// Mirrored from sdk/api/trtc/cpp/TRTCTypeDef.h: the frame fields arriving via
// the C API carry these C++-core values (the C layer normalizes them; Apple
// NS_ENUM headers use a different numbering and must NOT be mirrored here).
// Wrapped in a namespace because Apple SDK headers declare identically named
// global enums — a global redefinition breaks the iOS/macOS build.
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

#if defined(__ANDROID__)
static const int kTRTCVideoPixelFormat = trtc_video_consts::TRTCVideoPixelFormat_Texture_2D;
#else
static const int kTRTCVideoPixelFormat = trtc_video_consts::TRTCVideoPixelFormat_BGRA32;
#endif

#if defined(_WIN32)
static const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_TextureD3D11;
#elif defined(__ANDROID__)
static const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_Texture;
#elif defined(__APPLE__)
static const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_PixelBuffer;
#else
static const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_Buffer;
#endif

typedef trtc_video_render_callback_on_render_video_frame_handler trtc_remote_frame_callback;
typedef trtc_video_render_callback_on_render_video_frame_handler trtc_local_frame_callback;

static void trtc_video_render_destroy_callback(trtc_video_render_callback callback) {
  if (!callback)
    return;
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (destroy_fn)
    destroy_fn(callback);
}

int trtc_video_render_register_remote(trtc_cloud instance,
                                      const char* user_id,
                                      int pixel_format,
                                      trtc_remote_frame_callback callback,
                                      trtc_video_render_callback* out_callback) {
  if (!out_callback || !instance || !user_id || !callback)
    return -1;

  *out_callback = nullptr;

  auto create_fn = TRTC_SDK_FN(trtc_cloud_create_video_render_callback);
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_remote_video_render_callback);
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (!create_fn || !set_fn || !destroy_fn)
    return -1;

  trtc_video_render_callback cb = create_fn(instance, callback);
  if (!cb)
    return -1;
  int ret = set_fn(instance, user_id, pixel_format, kTRTCVideoBufferType, cb);
  if (ret != 0) {
    TRTCLog("TRTCVideoRenderer",
            "set video render callback fail, native error: " + std::to_string(ret), log_error);
    destroy_fn(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}

int trtc_video_render_register_local(trtc_cloud instance,
                                     int pixel_format,
                                     trtc_local_frame_callback callback,
                                     trtc_video_render_callback* out_callback) {
  if (!out_callback || !instance || !callback)
    return -1;

  *out_callback = nullptr;
  auto create_fn = TRTC_SDK_FN(trtc_cloud_create_video_render_callback);
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_local_video_render_callback);
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (!create_fn || !set_fn || !destroy_fn)
    return -1;

  trtc_video_render_callback cb = create_fn(instance, callback);
  if (!cb)
    return -1;
  int ret = set_fn(instance, pixel_format, kTRTCVideoBufferType, cb);
  if (ret != 0) {
    TRTCLog("TRTCVideoRenderer",
            "set video render callback fail, native error: " + std::to_string(ret), log_error);
    destroy_fn(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}

static void trtc_video_render_unregister_remote(trtc_cloud instance, const char* user_id) {
  if (!instance || !user_id)
    return;
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_remote_video_render_callback);
  if (set_fn)
    set_fn(instance, user_id, 0, 0, nullptr);
}

static void trtc_video_render_unregister_local(trtc_cloud instance) {
  if (!instance)
    return;
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_local_video_render_callback);
  if (set_fn)
    set_fn(instance, 0, 0, nullptr);
}

static void trtc_on_video_frame(trtc_cloud instance,
                                const char* user_id,
                                int stream_type,
                                trtc_video_frame_t* frame) {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByRenderKey(
      instance, std::string(user_id ? user_id : ""), stream_type);
  if (!video_renderer)
    return;
  video_renderer->RenderVideoFrame(frame);
}

#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
static void trtc_on_camera_test_frame(trtc_cloud instance,
                                      const char* user_id,
                                      int stream_type,
                                      trtc_video_frame_t* frame) {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByRenderKey(
      instance, std::string(kDeviceCameraTestUserId), 0);
  if (!video_renderer)
    return;
  video_renderer->RenderVideoFrame(frame);
}

int trtc_camera_test_start(trtc_cloud instance, trtc_video_render_callback* out_callback) {
  if (!out_callback || !instance)
    return -1;

  *out_callback = nullptr;
  auto get_dm = TRTC_SDK_FN(trtc_cloud_get_device_manager);
  auto create_cb = TRTC_SDK_FN(trtc_cloud_create_video_render_callback);
  auto start_fn = TRTC_SDK_FN(tx_device_manager_start_camera_device_test_and_callback);
  auto destroy_cb = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (!get_dm || !create_cb || !start_fn || !destroy_cb)
    return -1;

  tx_device_manager dm = get_dm(instance);
  if (dm == nullptr)
    return -1;

  trtc_video_render_callback cb = create_cb(instance, trtc_on_camera_test_frame);
  if (!cb)
    return -1;
  int ret = start_fn(dm, cb);
  if (ret != 0) {
    TRTCLog("TRTCVideoRenderer",
            "start camera device test fail, native error: " + std::to_string(ret), log_error);
    destroy_cb(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}

void trtc_camera_test_stop(trtc_cloud instance) {
  if (!instance)
    return;

  auto get_dm = TRTC_SDK_FN(trtc_cloud_get_device_manager);
  auto stop_fn = TRTC_SDK_FN(tx_device_manager_stop_camera_device_test);
  if (get_dm && stop_fn) {
    tx_device_manager dm = get_dm(instance);
    if (dm != nullptr)
      stop_fn(dm);
  }
}
#endif

TRTCVideoRenderer::~TRTCVideoRenderer() {
  UnbindVideoStream();
}

bool TRTCVideoRenderer::BindVideoStream(trtc_cloud trtc_instance,
                                        const std::string& user_id,
                                        int stream_type) {
  if (!trtc_instance) {
    TRTCLog("TRTCVideoRenderer", "BindVideoStream fail: instance is null", log_error);
    return false;
  }

  UnbindVideoStream();

  const bool is_camera_test = is_camera_test_user(user_id.c_str());
  const bool is_remote = !is_camera_test && !user_id.empty();
  const int pixel_format = kTRTCVideoPixelFormat;

  trtc_instance_ = trtc_instance;
  stream_type_ = stream_type;
  user_id_ = user_id;

  int ret = 0;
  if (is_camera_test) {
#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
    ret = trtc_camera_test_start(trtc_instance, &video_render_callback_);
#else
    ret = -1;
#endif
  } else {
    ret = is_remote
              ? trtc_video_render_register_remote(trtc_instance, user_id.c_str(), pixel_format,
                                                  trtc_on_video_frame, &video_render_callback_)
              : trtc_video_render_register_local(trtc_instance, pixel_format, trtc_on_video_frame,
                                                 &video_render_callback_);
  }

  TRTCLog("TRTCVideoRenderer", "subscribeStream, userId: " + user_id + " streamType: " +
                                   std::to_string(stream_type) + " ret: " + std::to_string(ret));

  if (ret != 0) {
    trtc_instance_ = nullptr;
    user_id_.clear();
    stream_type_ = 0;
  }

  return ret == 0;
}

void TRTCVideoRenderer::UnbindVideoStream() {
  if (trtc_instance_ == nullptr && video_render_callback_ == nullptr)
    return;

  TRTCLog("TRTCVideoRenderer", "unbindVideoStream userId: " + user_id_ +
                                   " streamType: " + std::to_string(stream_type_) +
                                   " viewId: " + std::to_string(view_id_));

  if (is_camera_test_user(user_id_.c_str())) {
#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
    trtc_camera_test_stop(trtc_instance_);
#endif
  } else if (!user_id_.empty()) {
    trtc_video_render_unregister_remote(trtc_instance_, user_id_.c_str());
  } else {
    trtc_video_render_unregister_local(trtc_instance_);
  }

  trtc_video_render_destroy_callback(video_render_callback_);
  video_render_callback_ = nullptr;
  trtc_instance_ = nullptr;
  user_id_.clear();
  stream_type_ = 0;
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
  } else {
    ReportSizeIfChanged(width, height);
    if (frame->data == nullptr) {
      return;
    }
    if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_I420) {
      bgra_scratch_.resize(static_cast<size_t>(width) * height * 4);
      I420ToBgra(reinterpret_cast<const uint8_t*>(frame->data), width, height,
                 bgra_scratch_.data());
      OnRenderVideoPixelFrame(bgra_scratch_.data(), width, height);
      return;
    } else if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_BGRA32) {
      OnRenderVideoPixelFrame(reinterpret_cast<const uint8_t*>(frame->data), width, height);
      return;
    } else if (frame->video_format == trtc_video_consts::TRTCVideoPixelFormat_RGBA32) {
      bgra_scratch_.resize(static_cast<size_t>(width) * height * 4);
      RgbaToBgra(reinterpret_cast<const uint8_t*>(frame->data), static_cast<size_t>(width) * height,
                 bgra_scratch_.data());
      OnRenderVideoPixelFrame(bgra_scratch_.data(), width, height);
      return;
    } else {
      TRTCLog("TRTCVideoRenderer",
              "drop frame: unsupported buffer pixel format: " +
                  std::to_string(frame->video_format) + ", viewId: " + std::to_string(view_id_),
              log_error);
    }
  }
}

void TRTCVideoRenderer::SetFillMode(int fill_mode) {
  {
    std::lock_guard<std::mutex> lock(renderer_mutex_);
    if (fill_mode_ == fill_mode)
      return;
    fill_mode_ = fill_mode;
  }
  EmitRenderEvent();
}

void TRTCVideoRenderer::SetRenderEventCallback(TRTCRenderEventCallback callback) {
  render_event_callback_ = callback;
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
  callback(view_id_, last_width_, last_height_, fill_mode_);
}
