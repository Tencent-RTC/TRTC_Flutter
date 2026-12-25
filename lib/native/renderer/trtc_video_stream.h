// Copyright (c) 2026 Tencent. All rights reserved.
// Author: kleinjia

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_H_
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_H_

#include <stdint.h>
#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>
#include "trtc_video_renderer.h"

#ifdef __cplusplus

class TRTCVideoStream {
 public:
  TRTCVideoStream(trtc_cloud instance, std::string user_id);
  ~TRTCVideoStream();

  TRTCVideoStream(const TRTCVideoStream&) = delete;
  TRTCVideoStream& operator=(const TRTCVideoStream&) = delete;

  bool Start();
  void Stop();

  void AddView(int stream_type, int64_t view_id);
  void RemoveView(int64_t view_id);
  void RemoveViews(int stream_type);
  void RemoveAllViews();

  bool Empty() const;
  trtc_cloud GetTRTCCloud() const { return instance_; }
  const std::string& GetUserId() const { return user_id_; }

  std::vector<int64_t> GetViewIds(int stream_type) const;
  std::vector<int64_t> GetAllViewIds() const;

 private:
  using ViewIdList = std::vector<int64_t>;

  trtc_cloud instance_;
  std::string user_id_;
  trtc_video_render_callback video_render_callback_ = nullptr;
  std::unordered_map<int, ViewIdList> view_ids_;
  mutable std::mutex view_ids_mutex_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_H_
