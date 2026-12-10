// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer_manager.h"
#include <vector>

TRTCVideoRendererManager& TRTCVideoRendererManager::GetInstance() {
  static TRTCVideoRendererManager instance;
  return instance;
}

std::string TRTCVideoRendererManager::MakeRenderKey(trtc_cloud instance,
                                                    const std::string& user_id,
                                                    int stream_type) {
  return std::to_string(reinterpret_cast<uintptr_t>(instance)) + '|' + std::to_string(stream_type) +
         '|' + user_id;
}

bool TRTCVideoRendererManager::BindVideoStreamToRenderer(
    trtc_cloud instance,
    const std::string& user_id,
    int stream_type,
    std::shared_ptr<TRTCVideoRenderer> video_renderer) {
  if (!video_renderer || instance == nullptr)
    return false;

  const std::string key = MakeRenderKey(instance, user_id, stream_type);

  std::vector<std::shared_ptr<TRTCVideoRenderer>> obsolete_renderers;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto it = video_renderers_.begin(); it != video_renderers_.end();) {
      if (it->first == key || it->second->GetViewId() == video_renderer->GetViewId()) {
        if (it->second != video_renderer) {
          obsolete_renderers.push_back(it->second);
        }
        it = video_renderers_.erase(it);
      } else {
        ++it;
      }
    }
  }

  for (auto& obsolete_renderer : obsolete_renderers) {
    obsolete_renderer->UnbindVideoStream();
  }

  if (!video_renderer->BindVideoStream(instance, user_id, stream_type)) {
    return false;
  }

  {
    std::lock_guard<std::mutex> lock(mutex_);
    video_renderers_[key] = video_renderer;
  }

  return true;
}

void TRTCVideoRendererManager::UnbindVideoStreamWithRenderer(trtc_cloud instance,
                                                             const std::string& user_id,
                                                             int stream_type) {
  std::shared_ptr<TRTCVideoRenderer> video_renderer =
      FindByRenderKey(instance, user_id, stream_type);
  if (video_renderer)
    DestroyVideoRenderer(video_renderer);
}

void TRTCVideoRendererManager::UnbindVideoStreamWithRenderer(trtc_cloud instance) {
  if (!instance)
    return;

  std::vector<std::shared_ptr<TRTCVideoRenderer>> video_renderers;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto it = video_renderers_.begin(); it != video_renderers_.end();) {
      if (it->second->GetTRTCCloud() == instance) {
        video_renderers.push_back(it->second);
        it = video_renderers_.erase(it);
      } else {
        ++it;
      }
    }
  }

  for (auto& video_renderer : video_renderers) {
    video_renderer->UnbindVideoStream();
  }
}

void TRTCVideoRendererManager::UnbindVideoStreamWithRenderer(int64_t view_id) {
  std::vector<std::shared_ptr<TRTCVideoRenderer>> video_renderers;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto it = video_renderers_.begin(); it != video_renderers_.end();) {
      if (it->second->GetViewId() == view_id) {
        video_renderers.push_back(it->second);
        it = video_renderers_.erase(it);
      } else {
        ++it;
      }
    }
  }

  for (auto& video_renderer : video_renderers) {
    video_renderer->UnbindVideoStream();
  }
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererManager::FindByRenderKey(
    trtc_cloud instance,
    const std::string& user_id,
    int stream_type) {
  if (!instance)
    return nullptr;
  const std::string key = MakeRenderKey(instance, user_id, stream_type);
  std::lock_guard<std::mutex> lock(mutex_);
  auto it = video_renderers_.find(key);
  return it == video_renderers_.end() ? nullptr : it->second;
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererManager::GetVideoRendererByViewId(
    int64_t view_id) {
  if (view_id < 0)
    return nullptr;
  std::lock_guard<std::mutex> lock(mutex_);
  for (auto& pair : video_renderers_) {
    if (pair.second->GetViewId() == view_id) {
      return pair.second;
    }
  }
  return nullptr;
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererManager::GetVideoRendererByRenderKey(
    trtc_cloud instance,
    const std::string& user_id,
    int stream_type) {
  if (!instance)
    return nullptr;
  const std::string key = MakeRenderKey(instance, user_id, stream_type);
  std::lock_guard<std::mutex> lock(mutex_);
  auto it = video_renderers_.find(key);
  if (it == video_renderers_.end())
    return nullptr;
  return it->second;
}

std::vector<std::shared_ptr<TRTCVideoRenderer>> TRTCVideoRendererManager::GetAllRenderers() {
  std::vector<std::shared_ptr<TRTCVideoRenderer>> renderers;
  std::lock_guard<std::mutex> lock(mutex_);
  renderers.reserve(video_renderers_.size());
  for (auto& pair : video_renderers_) {
    renderers.push_back(pair.second);
  }
  return renderers;
}

void TRTCVideoRendererManager::DestroyVideoRenderer(
    const std::shared_ptr<TRTCVideoRenderer>& video_renderer) {
  if (!video_renderer)
    return;

  bool removed = false;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = video_renderers_.find(MakeRenderKey(video_renderer->GetTRTCCloud(),
                                                  video_renderer->GetUserId(),
                                                  video_renderer->GetStreamType()));
    if (it != video_renderers_.end() && it->second == video_renderer) {
      video_renderers_.erase(it);
      removed = true;
    }
  }

  if (removed)
    video_renderer->UnbindVideoStream();
}
