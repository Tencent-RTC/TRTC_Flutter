// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer_manager.h"
#include <utility>

TRTCVideoRendererManager& TRTCVideoRendererManager::GetInstance() {
  static TRTCVideoRendererManager instance;
  return instance;
}

void TRTCVideoRendererManager::RegisterVideoRenderer(
    int64_t view_id,
    std::shared_ptr<TRTCVideoRenderer> video_renderer) {
  if (view_id < 0 || !video_renderer)
    return;
  std::lock_guard<std::mutex> lock(mutex_);
  video_renderers_[view_id] = std::move(video_renderer);
}

void TRTCVideoRendererManager::RemoveVideoRenderer(int64_t view_id) {
  std::lock_guard<std::mutex> lock(mutex_);
  video_renderers_.erase(view_id);
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererManager::GetVideoRendererByViewId(
    int64_t view_id) {
  if (view_id < 0)
    return nullptr;
  std::lock_guard<std::mutex> lock(mutex_);
  auto it = video_renderers_.find(view_id);
  return it == video_renderers_.end() ? nullptr : it->second;
}

std::vector<std::shared_ptr<TRTCVideoRenderer>> TRTCVideoRendererManager::GetAllRenderers() {
  std::vector<std::shared_ptr<TRTCVideoRenderer>> renderers;
  std::lock_guard<std::mutex> lock(mutex_);
  renderers.reserve(video_renderers_.size());
  for (const auto& pair : video_renderers_) {
    renderers.push_back(pair.second);
  }
  return renderers;
}
