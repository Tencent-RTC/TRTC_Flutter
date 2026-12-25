// Copyright (c) 2026 Tencent. All rights reserved.
// Author: kleinjia

#include "trtc_video_stream_manager.h"
#include <utility>
#include "../common/log.h"
#include "trtc_video_renderer_manager.h"

TRTCVideoStreamManager& TRTCVideoStreamManager::GetInstance() {
  static TRTCVideoStreamManager instance;
  return instance;
}

std::string TRTCVideoStreamManager::MakeStreamKey(trtc_cloud instance, const std::string& user_id) {
  return std::to_string(reinterpret_cast<uintptr_t>(instance)) + '|' + user_id;
}

bool TRTCVideoStreamManager::BindVideoStream(trtc_cloud instance,
                                             const std::string& user_id,
                                             int stream_type,
                                             int64_t view_id) {
  if (!instance)
    return false;
  TRTCLog("TRTCVideoStreamManager",
          "bind video stream, instance: " + std::to_string(reinterpret_cast<uintptr_t>(instance)) +
              ", userId: " + user_id + ", streamType: " + std::to_string(stream_type) +
              ", viewId: " + std::to_string(view_id));

  if (!TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(view_id)) {
    TRTCLog("TRTCVideoStreamManager",
            "bind video stream failed, renderer not found, viewId: " + std::to_string(view_id),
            log_error);
    return false;
  }

  const std::string stream_key = MakeStreamKey(instance, user_id);
  std::shared_ptr<TRTCVideoStream> stream;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = video_streams_.find(stream_key);
    if (it != video_streams_.end())
      stream = it->second;
  }

  if (!stream) {
    auto new_stream = std::make_shared<TRTCVideoStream>(instance, user_id);
    if (!new_stream->Start()) {
      TRTCLog(
          "TRTCVideoStreamManager",
          "bind video stream failed, userId: " + user_id + ", viewId: " + std::to_string(view_id),
          log_error);
      return false;
    }
    stream = std::move(new_stream);
  }

  std::shared_ptr<TRTCVideoStream> old_stream;
  bool need_stop_old_stream = false;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto view_it = stream_by_view_id_.find(view_id);
    if (view_it != stream_by_view_id_.end()) {
      old_stream = view_it->second;
      old_stream->RemoveView(view_id);
    }

    const auto replaced_view_ids = stream->GetViewIds(stream_type);
    stream->RemoveViews(stream_type);
    for (const auto replaced_view_id : replaced_view_ids) {
      auto replaced_view = stream_by_view_id_.find(replaced_view_id);
      if (replaced_view != stream_by_view_id_.end() && replaced_view->second == stream)
        stream_by_view_id_.erase(replaced_view);
    }

    stream->AddView(stream_type, view_id);
    video_streams_[stream_key] = stream;
    stream_by_view_id_[view_id] = stream;

    if (old_stream && old_stream != stream && old_stream->Empty()) {
      video_streams_.erase(MakeStreamKey(old_stream->GetTRTCCloud(), old_stream->GetUserId()));
      need_stop_old_stream = true;
    }
  }

  if (need_stop_old_stream)
    old_stream->Stop();
  TRTCLog("TRTCVideoStreamManager", "bind video stream success, userId: " + user_id +
                                        ", streamType: " + std::to_string(stream_type) +
                                        ", viewId: " + std::to_string(view_id));
  return true;
}

void TRTCVideoStreamManager::UnbindVideoStream(trtc_cloud instance,
                                               const std::string& user_id,
                                               int stream_type) {
  if (!instance)
    return;
  TRTCLog(
      "TRTCVideoStreamManager",
      "unbind video stream, instance: " + std::to_string(reinterpret_cast<uintptr_t>(instance)) +
          ", userId: " + user_id + ", streamType: " + std::to_string(stream_type));

  std::shared_ptr<TRTCVideoStream> stream;
  bool stop_stream = false;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = video_streams_.find(MakeStreamKey(instance, user_id));
    if (it == video_streams_.end()) {
      TRTCLog("TRTCVideoStreamManager",
              "unbind video stream ignored, stream not found, userId: " + user_id +
                  ", streamType: " + std::to_string(stream_type));
      return;
    }
    stream = it->second;

    const auto removed_view_ids = stream->GetViewIds(stream_type);
    stream->RemoveViews(stream_type);
    for (const auto view_id : removed_view_ids) {
      auto view_it = stream_by_view_id_.find(view_id);
      if (view_it != stream_by_view_id_.end() && view_it->second == stream)
        stream_by_view_id_.erase(view_it);
    }

    if (stream->Empty()) {
      video_streams_.erase(it);
      stop_stream = true;
    }
  }

  if (stop_stream)
    stream->Stop();
}

void TRTCVideoStreamManager::UnbindVideoStreams(trtc_cloud instance) {
  if (!instance)
    return;
  TRTCLog("TRTCVideoStreamManager", "unbind all video streams, instance: " +
                                        std::to_string(reinterpret_cast<uintptr_t>(instance)));

  std::vector<std::shared_ptr<TRTCVideoStream>> stopped_streams;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto it = video_streams_.begin(); it != video_streams_.end();) {
      if (it->second->GetTRTCCloud() != instance) {
        ++it;
        continue;
      }

      const auto& stream = it->second;
      for (const auto view_id : stream->GetAllViewIds()) {
        auto view_it = stream_by_view_id_.find(view_id);
        if (view_it != stream_by_view_id_.end() && view_it->second == stream)
          stream_by_view_id_.erase(view_it);
      }
      stream->RemoveAllViews();
      stopped_streams.push_back(stream);
      it = video_streams_.erase(it);
    }
  }

  for (const auto& stream : stopped_streams) {
    stream->Stop();
  }
  TRTCLog("TRTCVideoStreamManager", "unbind all video streams finished, stoppedStreamCount: " +
                                        std::to_string(stopped_streams.size()));
}

void TRTCVideoStreamManager::UnbindVideoStreamByViewId(int64_t view_id) {
  TRTCLog("TRTCVideoStreamManager", "unbind video stream by viewId: " + std::to_string(view_id));
  std::shared_ptr<TRTCVideoStream> stream;
  bool stop_stream = false;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto view_it = stream_by_view_id_.find(view_id);
    if (view_it == stream_by_view_id_.end()) {
      TRTCLog("TRTCVideoStreamManager",
              "unbind video stream by viewId ignored, binding not found, viewId: " +
                  std::to_string(view_id));
      return;
    }
    stream = view_it->second;
    stream_by_view_id_.erase(view_it);
    stream->RemoveView(view_id);

    if (stream->Empty()) {
      video_streams_.erase(MakeStreamKey(stream->GetTRTCCloud(), stream->GetUserId()));
      stop_stream = true;
    }
  }

  if (stop_stream)
    stream->Stop();
}

void TRTCVideoStreamManager::SetFillMode(trtc_cloud instance,
                                         const std::string& user_id,
                                         int stream_type,
                                         int fill_mode) {
  if (!instance)
    return;
  std::shared_ptr<TRTCVideoStream> stream;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = video_streams_.find(MakeStreamKey(instance, user_id));
    if (it == video_streams_.end())
      return;
    stream = it->second;
  }
  const auto view_ids = stream->GetViewIds(stream_type);
  for (const auto view_id : view_ids) {
    auto renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(view_id);
    if (renderer)
      renderer->SetFillMode(fill_mode);
  }
}

void TRTCVideoStreamManager::OnVideoFrame(trtc_cloud instance,
                                          const std::string& user_id,
                                          int stream_type,
                                          const trtc_video_frame_t* frame) {
  if (!instance || !frame)
    return;

  std::shared_ptr<TRTCVideoStream> stream;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = video_streams_.find(MakeStreamKey(instance, user_id));
    if (it == video_streams_.end())
      return;
    stream = it->second;
  }

  const auto view_ids = stream->GetViewIds(stream_type);
  for (const auto view_id : view_ids) {
    auto renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(view_id);
    if (renderer)
      renderer->RenderVideoFrame(frame);
  }
}
