// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H
#define LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H

#include <stdint.h>
#include <memory>
#include <mutex>
#include <unordered_map>
#include <vector>
#include "trtc_video_renderer.h"

#ifdef __cplusplus

class TRTCVideoRendererManager {
 public:
  static TRTCVideoRendererManager& GetInstance();

  void RegisterVideoRenderer(int64_t view_id, std::shared_ptr<TRTCVideoRenderer> video_renderer);
  void RemoveVideoRenderer(int64_t view_id);

  std::shared_ptr<TRTCVideoRenderer> GetVideoRendererByViewId(int64_t view_id);
  std::vector<std::shared_ptr<TRTCVideoRenderer>> GetAllRenderers();

 private:
  TRTCVideoRendererManager() = default;

  std::mutex mutex_;
  std::unordered_map<int64_t, std::shared_ptr<TRTCVideoRenderer>> video_renderers_;
};

#endif  // __cplusplus

#endif  // LIB_NATIVE_RENDERER_TRTC_VIDEO_RENDERER_MANAGER_H
