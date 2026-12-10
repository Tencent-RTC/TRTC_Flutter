// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer_android.h"

#include <android/native_window.h>
#include <string>

#include "common/log.h"

namespace {
const EGLint kEglRecordableAndroid = 0x3142;
const char* kVertexShader =
    "attribute vec4 position;\n"
    "attribute vec4 inputTextureCoordinate;\n"
    "varying vec2 textureCoordinate;\n"
    "void main() { gl_Position = position; textureCoordinate = inputTextureCoordinate.xy; }";

const char* kFragmentShader =
    "varying highp vec2 textureCoordinate;\n"
    "uniform sampler2D inputImageTexture;\n"
    "void main() { gl_FragColor = texture2D(inputImageTexture, textureCoordinate); }";

const float kVertices[8] = {-1, -1, 1, -1, -1, 1, 1, 1};
const float kTexCoordFlipped[8] = {0, 1, 1, 1, 0, 0, 1, 0};

GLuint compile_shader(GLenum type, const char* source) {
  GLuint shader = glCreateShader(type);
  glShaderSource(shader, 1, &source, nullptr);
  glCompileShader(shader);
  GLint compiled = 0;
  glGetShaderiv(shader, GL_COMPILE_STATUS, &compiled);
  if (!compiled) {
    GLint log_length = 0;
    glGetShaderiv(shader, GL_INFO_LOG_LENGTH, &log_length);
    std::string info_log(log_length > 0 ? static_cast<size_t>(log_length) : 1, '\0');
    glGetShaderInfoLog(shader, static_cast<GLsizei>(info_log.size()), nullptr, &info_log[0]);
    TRTCLog("AndroidVideoRender",
            "compileShader fail, type: " + std::to_string(type) + ", infoLog: " + info_log,
            log_error);
    glDeleteShader(shader);
    return 0;
  }
  return shader;
}

}  // namespace

void ANativeWindowDeleter::operator()(ANativeWindow* window) const {
  if (window) {
    ANativeWindow_release(window);
  }
}

std::shared_ptr<TRTCVideoRenderer> TRTCVideoRendererAndroid::CreateVideoRenderer(int64_t view_id) {
  return std::shared_ptr<TRTCVideoRendererAndroid>(new TRTCVideoRendererAndroid(view_id));
}

TRTCVideoRendererAndroid::~TRTCVideoRendererAndroid() {
  TeardownEgl();
  std::lock_guard<std::mutex> lock(pending_mutex_);
  has_pending_render_window_ = false;
}

void TRTCVideoRendererAndroid::TeardownEgl() {
  if (display_ != EGL_NO_DISPLAY) {
    eglMakeCurrent(display_, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    if (surface_ != EGL_NO_SURFACE)
      eglDestroySurface(display_, surface_);
    if (context_ != EGL_NO_CONTEXT)
      eglDestroyContext(display_, context_);
    eglReleaseThread();
    eglTerminate(display_);
  }
  if (program_ > 0)
    glDeleteProgram(program_);
  display_ = EGL_NO_DISPLAY;
  context_ = EGL_NO_CONTEXT;
  surface_ = EGL_NO_SURFACE;
  config_ = nullptr;
  program_ = 0;
  egl_initialized_ = false;
}

void TRTCVideoRendererAndroid::OnRenderVideoFrame(const trtc_video_frame_t* frame) {
  ApplyPendingWindow();
  if (!frame || !frame->texture)
    return;
  const int gl_texture_id = frame->texture->gl_texture_id;
  void* gl_context = frame->texture->gl_context;
  const int width = static_cast<int>(frame->width);
  const int height = static_cast<int>(frame->height);

  if (gl_texture_id == 0 || width <= 0 || height <= 0) {
    return;
  }

  if (buffer_width_ <= 0 || buffer_height_ <= 0) {
    ApplyBufferSize(width, height);
  }
  if (!EnsureEgl(reinterpret_cast<EGLContext>(gl_context))) {
    return;
  }
  if (!MakeCurrent(buffer_width_, buffer_height_)) {
    return;
  }
  Draw(static_cast<GLuint>(gl_texture_id), kTexCoordFlipped);
  if (!SwapBuffers()) {
    return;
  }
  ApplyBufferSize(width, height);
}

// Ownership contract: this renderer keeps its own reference on |native_window|.
// It calls ANativeWindow_acquire here and ANativeWindow_release when the window is
// replaced or the renderer is destroyed. The caller retains ownership of the
// reference it passed in and is responsible for releasing that one independently.
void TRTCVideoRendererAndroid::SetRenderWindow(void* native_window) {
  ANativeWindow* window = static_cast<ANativeWindow*>(native_window);
  if (window) {
    ANativeWindow_acquire(window);
  }
  std::lock_guard<std::mutex> lock(pending_mutex_);
  pending_render_window_.reset(window);
  has_pending_render_window_ = true;
}

void TRTCVideoRendererAndroid::ApplyPendingWindow() {
  ScopedANativeWindow next_window;
  {
    std::lock_guard<std::mutex> lock(pending_mutex_);
    if (!has_pending_render_window_)
      return;
    next_window = std::move(pending_render_window_);
    has_pending_render_window_ = false;
  }
  if (display_ != EGL_NO_DISPLAY) {
    eglMakeCurrent(display_, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    if (surface_ != EGL_NO_SURFACE) {
      eglDestroySurface(display_, surface_);
      surface_ = EGL_NO_SURFACE;
    }
    if (context_ != EGL_NO_CONTEXT) {
      eglDestroyContext(display_, context_);
      context_ = EGL_NO_CONTEXT;
    }
  }
  program_ = 0;
  egl_initialized_ = false;
  buffer_width_ = 0;
  buffer_height_ = 0;
  render_window_ = std::move(next_window);
}

void TRTCVideoRendererAndroid::ApplyBufferSize(int w, int h) {
  if (!render_window_ || w <= 0 || h <= 0)
    return;
  if (w == buffer_width_ && h == buffer_height_)
    return;
  ANativeWindow_setBuffersGeometry(render_window_.get(), w, h, WINDOW_FORMAT_RGBA_8888);
  buffer_width_ = w;
  buffer_height_ = h;
}

bool TRTCVideoRendererAndroid::EnsureEgl(EGLContext shared) {
  if (egl_initialized_)
    return true;
  if (!render_window_) {
    TRTCLog("AndroidVideoRender",
            "EnsureEgl fail, render_window_ is null, viewId: " + std::to_string(GetViewId()),
            log_error);
    return false;
  }
  display_ = eglGetDisplay(EGL_DEFAULT_DISPLAY);
  if (display_ == EGL_NO_DISPLAY) {
    TRTCLog("AndroidVideoRender",
            "eglGetDisplay fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    return false;
  }
  EGLint v[2];
  if (!eglInitialize(display_, &v[0], &v[1])) {
    TRTCLog("AndroidVideoRender",
            "eglInitialize fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    TeardownEgl();
    return false;
  }
  const EGLint attribs[] = {EGL_RED_SIZE,
                            8,
                            EGL_GREEN_SIZE,
                            8,
                            EGL_BLUE_SIZE,
                            8,
                            EGL_ALPHA_SIZE,
                            8,
                            EGL_RENDERABLE_TYPE,
                            EGL_OPENGL_ES2_BIT,
                            kEglRecordableAndroid,
                            1,
                            EGL_NONE};
  EGLint nc = 0;
  if (!eglChooseConfig(display_, attribs, &config_, 1, &nc) || nc < 1) {
    TRTCLog("AndroidVideoRender",
            "eglChooseConfig fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    TeardownEgl();
    return false;
  }
  const EGLint ctx_attr[] = {EGL_CONTEXT_CLIENT_VERSION, 2, EGL_NONE};
  context_ = eglCreateContext(display_, config_, shared, ctx_attr);
  if (context_ == EGL_NO_CONTEXT) {
    TRTCLog("AndroidVideoRender",
            "eglCreateContext fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    TeardownEgl();
    return false;
  }
  surface_ = eglCreateWindowSurface(display_, config_, render_window_.get(), nullptr);
  if (surface_ == EGL_NO_SURFACE) {
    TRTCLog("AndroidVideoRender",
            "eglCreateWindowSurface fail, eglGetError: " + std::to_string(eglGetError()),
            log_error);
    TeardownEgl();
    return false;
  }
  if (!eglMakeCurrent(display_, surface_, surface_, context_)) {
    TRTCLog("AndroidVideoRender",
            "eglMakeCurrent fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    TeardownEgl();
    return false;
  }
  if (!BuildProgram()) {
    TRTCLog("AndroidVideoRender", "buildProgram fail, viewId: " + std::to_string(GetViewId()),
            log_error);
    TeardownEgl();
    return false;
  }
  egl_initialized_ = true;
  TRTCLog("AndroidVideoRender", "eglReady viewId: " + std::to_string(GetViewId()));
  return true;
}

bool TRTCVideoRendererAndroid::MakeCurrent(int w, int h) {
  if (!eglMakeCurrent(display_, surface_, surface_, context_)) {
    TRTCLog("AndroidVideoRender",
            "eglMakeCurrent fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    return false;
  }
  glViewport(0, 0, w, h);
  glClearColor(0, 0, 0, 1);
  glClear(GL_COLOR_BUFFER_BIT);
  return true;
}

bool TRTCVideoRendererAndroid::SwapBuffers() {
  glFinish();
  if (!eglSwapBuffers(display_, surface_)) {
    TRTCLog("AndroidVideoRender",
            "eglSwapBuffers fail, eglGetError: " + std::to_string(eglGetError()), log_error);
    return false;
  }
  return true;
}

bool TRTCVideoRendererAndroid::BuildProgram() {
  GLuint vert = compile_shader(GL_VERTEX_SHADER, kVertexShader);
  GLuint frag = compile_shader(GL_FRAGMENT_SHADER, kFragmentShader);
  if (!vert || !frag)
    return false;
  program_ = glCreateProgram();
  glAttachShader(program_, vert);
  glAttachShader(program_, frag);
  glLinkProgram(program_);
  glDeleteShader(vert);
  glDeleteShader(frag);
  GLint linked = 0;
  glGetProgramiv(program_, GL_LINK_STATUS, &linked);
  if (!linked) {
    GLint log_length = 0;
    glGetProgramiv(program_, GL_INFO_LOG_LENGTH, &log_length);
    std::string info_log(log_length > 0 ? static_cast<size_t>(log_length) : 1, '\0');
    glGetProgramInfoLog(program_, static_cast<GLsizei>(info_log.size()), nullptr, &info_log[0]);
    TRTCLog("AndroidVideoRender", "linkProgram fail, infoLog: " + info_log, log_error);
    glDeleteProgram(program_);
    program_ = 0;
    return false;
  }
  pos_ = glGetAttribLocation(program_, "position");
  tex_ = glGetAttribLocation(program_, "inputTextureCoordinate");
  uni_ = glGetUniformLocation(program_, "inputImageTexture");
  return true;
}

void TRTCVideoRendererAndroid::Draw(GLuint texture_id, const float* tex_coord) {
  glUseProgram(program_);
  glVertexAttribPointer(pos_, 2, GL_FLOAT, GL_FALSE, 0, kVertices);
  glEnableVertexAttribArray(pos_);
  glVertexAttribPointer(tex_, 2, GL_FLOAT, GL_FALSE, 0, tex_coord);
  glEnableVertexAttribArray(tex_);
  glActiveTexture(GL_TEXTURE0);
  glBindTexture(GL_TEXTURE_2D, texture_id);
  glUniform1i(uni_, 0);
  glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
  glDisableVertexAttribArray(pos_);
  glDisableVertexAttribArray(tex_);
}
