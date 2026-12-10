// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTC_VIDEO_RENDERER_APPLE_H_
#define SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTC_VIDEO_RENDERER_APPLE_H_

#include "../../lib/native/renderer/trtc_video_renderer.h"

#include <CoreVideo/CoreVideo.h>
#include <memory>
#include <mutex>

class AppleTRTCVideoRenderer : public TRTCVideoRenderer {
 public:
  explicit AppleTRTCVideoRenderer(int64_t view_id) : TRTCVideoRenderer(view_id) {}
  ~AppleTRTCVideoRenderer() override;

  static std::shared_ptr<TRTCVideoRenderer> CreateVideoRenderer(int64_t view_id);

  // Caller must CFRelease the returned pixel buffer.
  CVPixelBufferRef CopyPixelBuffer();

  void SetFrameAvailableCallback(void (*callback)(void*),
                                 void* context,
                                 void (*context_releaser)(void*) = nullptr) {
    std::shared_ptr<void> new_context;
    if (context) {
      if (context_releaser) {
        new_context = std::shared_ptr<void>(context, context_releaser);
      } else {
        new_context = std::shared_ptr<void>(context, [](void*) {});
      }
    }
    std::shared_ptr<void> old_context;
    {
      std::lock_guard<std::mutex> lock(mutex_);
      old_context = std::move(frame_available_context_);
      frame_available_callback_ = callback;
      frame_available_context_ = std::move(new_context);
    }
  }

 protected:
  void OnRenderVideoFrame(const trtc_video_frame_t* frame) override;
  void OnRenderVideoPixelFrame(const uint8_t* rgba, int width, int height) override;

 private:
  void NotifyFrameAvailable() const {
    void (*callback)(void*) = nullptr;
    std::shared_ptr<void> context;
    {
      std::lock_guard<std::mutex> lock(mutex_);
      callback = frame_available_callback_;
      context = frame_available_context_;
    }
    if (callback) {
      callback(context.get());
    }
  }

  mutable std::mutex mutex_;
  CVPixelBufferRef latest_pb_ = nullptr;
  void (*frame_available_callback_)(void*) = nullptr;
  std::shared_ptr<void> frame_available_context_;
};

#endif  // SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTC_VIDEO_RENDERER_APPLE_H_
