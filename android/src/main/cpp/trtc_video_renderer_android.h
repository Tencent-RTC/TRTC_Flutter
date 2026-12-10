// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_ANDROID_MAIN_CPP_TRTC_VIDEO_RENDERER_ANDROID_H_
#define SDK_TRTC_FLUTTER_ANDROID_MAIN_CPP_TRTC_VIDEO_RENDERER_ANDROID_H_

#include <EGL/egl.h>
#include <GLES2/gl2.h>

#include <memory>
#include <mutex>

#include "trtc_video_renderer.h"

struct ANativeWindowDeleter {
  void operator()(ANativeWindow* window) const;
};
using ScopedANativeWindow = std::unique_ptr<ANativeWindow, ANativeWindowDeleter>;

class TRTCVideoRendererAndroid : public TRTCVideoRenderer {
 public:
  ~TRTCVideoRendererAndroid() override;

  static std::shared_ptr<TRTCVideoRenderer> CreateVideoRenderer(int64_t view_id);

 protected:
  void OnRenderVideoFrame(const trtc_video_frame_t* frame) override;
  void SetRenderWindow(void* native_window) override;

 private:
  explicit TRTCVideoRendererAndroid(int64_t view_id) : TRTCVideoRenderer(view_id) {}

  void ApplyPendingWindow();
  void ApplyBufferSize(int w, int h);
  bool EnsureEgl(EGLContext shared);
  void TeardownEgl();
  bool MakeCurrent(int w, int h);
  bool SwapBuffers();
  bool BuildProgram();
  void Draw(GLuint texture_id, const float* tex_coord);

  EGLDisplay display_ = EGL_NO_DISPLAY;
  EGLContext context_ = EGL_NO_CONTEXT;
  EGLSurface surface_ = EGL_NO_SURFACE;
  EGLConfig config_ = nullptr;
  ScopedANativeWindow render_window_;
  GLuint program_ = 0;
  GLint pos_ = -1, tex_ = -1, uni_ = -1;
  bool egl_initialized_ = false;
  int buffer_width_ = 0;
  int buffer_height_ = 0;

  std::mutex pending_mutex_;
  ScopedANativeWindow pending_render_window_;
  bool has_pending_render_window_ = false;
};

#endif  // SDK_TRTC_FLUTTER_ANDROID_MAIN_CPP_TRTC_VIDEO_RENDERER_ANDROID_H_
