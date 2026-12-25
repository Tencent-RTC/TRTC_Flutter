// Copyright (c) 2026 Tencent. All rights reserved.
// Author: kleinjia

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_MANAGER_H_
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_MANAGER_H_

#include <stdint.h>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>
#include "trtc_video_stream.h"

#ifdef __cplusplus

class TRTCVideoStreamManager {
 public:
  static TRTCVideoStreamManager& GetInstance();

  bool BindVideoStream(trtc_cloud instance,
                       const std::string& user_id,
                       int stream_type,
                       int64_t view_id);

  void UnbindVideoStream(trtc_cloud instance, const std::string& user_id, int stream_type);
  void UnbindVideoStreams(trtc_cloud instance);
  void UnbindVideoStreamByViewId(int64_t view_id);
  void SetFillMode(trtc_cloud instance, const std::string& user_id, int stream_type, int fill_mode);

  void OnVideoFrame(trtc_cloud instance,
                    const std::string& user_id,
                    int stream_type,
                    const trtc_video_frame_t* frame);

 private:
  TRTCVideoStreamManager() = default;

  static std::string MakeStreamKey(trtc_cloud instance, const std::string& user_id);

  std::mutex mutex_;
  std::unordered_map<std::string, std::shared_ptr<TRTCVideoStream>> video_streams_;
  std::unordered_map<int64_t, std::shared_ptr<TRTCVideoStream>> stream_by_view_id_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_STREAM_MANAGER_H_
