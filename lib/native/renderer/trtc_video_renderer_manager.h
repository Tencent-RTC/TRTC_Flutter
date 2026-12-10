// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H

#include <stdint.h>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>
#include "trtc_video_renderer.h"

#ifdef __cplusplus

class TRTCVideoRendererManager {
 public:
  static TRTCVideoRendererManager& GetInstance();

  bool BindVideoStreamToRenderer(trtc_cloud instance,
                                 const std::string& user_id,
                                 int stream_type,
                                 std::shared_ptr<TRTCVideoRenderer> video_renderer);

  void UnbindVideoStreamWithRenderer(trtc_cloud instance,
                                     const std::string& user_id,
                                     int stream_type);
  void UnbindVideoStreamWithRenderer(trtc_cloud instance);
  void UnbindVideoStreamWithRenderer(int64_t view_id);

  std::shared_ptr<TRTCVideoRenderer> GetVideoRendererByViewId(int64_t view_id);

  std::shared_ptr<TRTCVideoRenderer> GetVideoRendererByRenderKey(trtc_cloud instance,
                                                                 const std::string& user_id,
                                                                 int stream_type);

  std::vector<std::shared_ptr<TRTCVideoRenderer>> GetAllRenderers();

 private:
  TRTCVideoRendererManager() = default;

  static std::string MakeRenderKey(trtc_cloud instance,
                                   const std::string& user_id,
                                   int stream_type);

  std::shared_ptr<TRTCVideoRenderer> FindByRenderKey(trtc_cloud instance,
                                                     const std::string& user_id,
                                                     int stream_type);

  void DestroyVideoRenderer(const std::shared_ptr<TRTCVideoRenderer>& video_renderer);

  std::mutex mutex_;
  std::unordered_map<std::string, std::shared_ptr<TRTCVideoRenderer>> video_renderers_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H
