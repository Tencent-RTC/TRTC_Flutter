// Copyright (c) 2026 Tencent. All rights reserved.
// Author: kleinjia

#include "trtc_video_stream.h"
#include <algorithm>
#include <string>
#include <utility>
#include "../common/log.h"
#include "../common/sdk_symbol.h"
#include "../sdk/trtc_cloud.h"
#include "../sdk/tx_device_manager.h"
#include "trtc_video_stream_manager.h"

namespace {

bool is_camera_test_user(const std::string& user_id) {
  return user_id == kDeviceCameraTestUserId;
}

#if defined(__ANDROID__)
const int kTRTCVideoPixelFormat = trtc_video_consts::TRTCVideoPixelFormat_Texture_2D;
#else
const int kTRTCVideoPixelFormat = trtc_video_consts::TRTCVideoPixelFormat_BGRA32;
#endif

#if defined(_WIN32)
const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_TextureD3D11;
#elif defined(__ANDROID__)
const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_Texture;
#elif defined(__APPLE__)
const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_PixelBuffer;
#else
const int kTRTCVideoBufferType = trtc_video_consts::TRTCVideoBufferType_Buffer;
#endif

void DestroyVideoRenderCallback(trtc_video_render_callback callback) {
  if (!callback)
    return;
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (destroy_fn)
    destroy_fn(callback);
}

void trtc_on_video_frame(trtc_cloud instance,
                         const char* user_id,
                         int stream_type,
                         trtc_video_frame_t* frame) {
  TRTCVideoStreamManager::GetInstance().OnVideoFrame(instance, user_id ? user_id : "", stream_type,
                                                     frame);
}

#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
void trtc_on_camera_test_frame(trtc_cloud instance,
                               const char* /*user_id*/,
                               int /*stream_type*/,
                               trtc_video_frame_t* frame) {
  TRTCVideoStreamManager::GetInstance().OnVideoFrame(instance, std::string(kDeviceCameraTestUserId),
                                                     0, frame);
}

int StartCameraDeviceTest(trtc_cloud instance, trtc_video_render_callback* out_callback) {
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
    TRTCLog("TRTCVideoStream",
            "start camera device test fail, native error: " + std::to_string(ret), log_error);
    destroy_cb(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}
#endif

int RegisterRemoteVideoRenderCallback(trtc_cloud instance,
                                      const std::string& user_id,
                                      trtc_video_render_callback* out_callback) {
  auto create_fn = TRTC_SDK_FN(trtc_cloud_create_video_render_callback);
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_remote_video_render_callback);
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (!create_fn || !set_fn || !destroy_fn)
    return -1;

  trtc_video_render_callback cb = create_fn(instance, trtc_on_video_frame);
  if (!cb)
    return -1;
  int ret = set_fn(instance, user_id.c_str(), kTRTCVideoPixelFormat, kTRTCVideoBufferType, cb);
  if (ret != 0) {
    TRTCLog("TRTCVideoStream",
            "set video render callback fail, native error: " + std::to_string(ret), log_error);
    destroy_fn(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}

int RegisterLocalVideoRenderCallback(trtc_cloud instance,
                                     trtc_video_render_callback* out_callback) {
  auto create_fn = TRTC_SDK_FN(trtc_cloud_create_video_render_callback);
  auto set_fn = TRTC_SDK_FN(trtc_cloud_set_local_video_render_callback);
  auto destroy_fn = TRTC_SDK_FN(trtc_cloud_destroy_video_render_callback);
  if (!create_fn || !set_fn || !destroy_fn)
    return -1;

  trtc_video_render_callback cb = create_fn(instance, trtc_on_video_frame);
  if (!cb)
    return -1;
  int ret = set_fn(instance, kTRTCVideoPixelFormat, kTRTCVideoBufferType, cb);
  if (ret != 0) {
    TRTCLog("TRTCVideoStream",
            "set video render callback fail, native error: " + std::to_string(ret), log_error);
    destroy_fn(cb);
    return -2;
  }
  *out_callback = cb;
  return 0;
}

}  // namespace

TRTCVideoStream::TRTCVideoStream(trtc_cloud instance, std::string user_id)
    : instance_(instance), user_id_(std::move(user_id)) {
  TRTCLog("TRTCVideoStream",
          "constructor, instance: " + std::to_string(reinterpret_cast<uintptr_t>(instance_)) +
              ", userId: " + user_id_ +
              ", stream: " + std::to_string(reinterpret_cast<uintptr_t>(this)));
}

TRTCVideoStream::~TRTCVideoStream() {
  TRTCLog("TRTCVideoStream",
          "destructor, instance: " + std::to_string(reinterpret_cast<uintptr_t>(instance_)) +
              ", userId: " + user_id_ +
              ", stream: " + std::to_string(reinterpret_cast<uintptr_t>(this)));
  Stop();
}

bool TRTCVideoStream::Start() {
  if (!instance_ || video_render_callback_) {
    TRTCLog("TRTCVideoStream",
            "start stream fail: instance is null or stream already started, userId: " + user_id_,
            log_error);
    return false;
  }

  int ret = 0;
  if (is_camera_test_user(user_id_)) {
#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
    ret = StartCameraDeviceTest(instance_, &video_render_callback_);
#else
    ret = -1;
#endif
  } else if (user_id_.empty()) {
    ret = RegisterLocalVideoRenderCallback(instance_, &video_render_callback_);
  } else {
    ret = RegisterRemoteVideoRenderCallback(instance_, user_id_, &video_render_callback_);
  }

  TRTCLog("TRTCVideoStream", "start stream, userId: " + user_id_ + " ret: " + std::to_string(ret));
  return ret == 0;
}

void TRTCVideoStream::Stop() {
  if (!video_render_callback_) {
    instance_ = nullptr;
    return;
  }

  TRTCLog("TRTCVideoStream", "stop stream, userId: " + user_id_);

  if (is_camera_test_user(user_id_)) {
#if defined(_WIN32) || (defined(__APPLE__) && TARGET_OS_OSX)
    auto get_dm = TRTC_SDK_FN(trtc_cloud_get_device_manager);
    auto stop_fn = TRTC_SDK_FN(tx_device_manager_stop_camera_device_test);
    if (get_dm && stop_fn && instance_) {
      tx_device_manager dm = get_dm(instance_);
      if (dm != nullptr)
        stop_fn(dm);
    }
#endif
  } else if (instance_ && !user_id_.empty()) {
    auto set_fn = TRTC_SDK_FN(trtc_cloud_set_remote_video_render_callback);
    if (set_fn)
      set_fn(instance_, user_id_.c_str(), 0, 0, nullptr);
  } else if (instance_) {
    auto set_fn = TRTC_SDK_FN(trtc_cloud_set_local_video_render_callback);
    if (set_fn)
      set_fn(instance_, 0, 0, nullptr);
  }

  DestroyVideoRenderCallback(video_render_callback_);
  video_render_callback_ = nullptr;
  instance_ = nullptr;
}

void TRTCVideoStream::AddView(int stream_type, int64_t view_id) {
  if (view_id < 0)
    return;
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  auto& view_ids = view_ids_[stream_type];
  if (std::find(view_ids.begin(), view_ids.end(), view_id) == view_ids.end())
    view_ids.push_back(view_id);
}

void TRTCVideoStream::RemoveView(int64_t view_id) {
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  for (auto it = view_ids_.begin(); it != view_ids_.end();) {
    auto& view_ids = it->second;
    view_ids.erase(std::remove(view_ids.begin(), view_ids.end(), view_id), view_ids.end());
    if (view_ids.empty()) {
      it = view_ids_.erase(it);
    } else {
      ++it;
    }
  }
}

void TRTCVideoStream::RemoveViews(int stream_type) {
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  view_ids_.erase(stream_type);
}

void TRTCVideoStream::RemoveAllViews() {
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  view_ids_.clear();
}

bool TRTCVideoStream::Empty() const {
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  return view_ids_.empty();
}

std::vector<int64_t> TRTCVideoStream::GetViewIds(int stream_type) const {
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  const auto it = view_ids_.find(stream_type);
  return it == view_ids_.end() ? std::vector<int64_t>{} : it->second;
}

std::vector<int64_t> TRTCVideoStream::GetAllViewIds() const {
  std::vector<int64_t> view_ids;
  std::lock_guard<std::mutex> lock(view_ids_mutex_);
  for (const auto& stream_pair : view_ids_) {
    view_ids.insert(view_ids.end(), stream_pair.second.begin(), stream_pair.second.end());
  }
  return view_ids;
}
