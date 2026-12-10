// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "TRTCNativeBridge.h"

#include "../../lib/native/renderer/trtc_video_renderer.h"
#include "../../lib/native/renderer/trtc_video_renderer_manager.h"
#include "trtc_video_renderer_apple.h"

#include <CoreVideo/CoreVideo.h>

@implementation TRTCNativeBridge

static void TRTCFrameAvailableBridge(void* context) {
  @autoreleasepool {
    void (^block)(void) = (__bridge void (^)(void))context;
    if (block) block();
  }
}

static void TRTCReleaseBlockContext(void* context) {
  if (context) {
    void (^released)(void) = (__bridge_transfer void (^)(void))context;
    (void)released;
  }
}

static void (^g_render_event_handler)(int64_t, int32_t, int32_t, int32_t) = nil;

static void TRTCRenderEventBridge(int64_t view_id, int width, int height, int fill_mode) {
  void (^handler)(int64_t, int32_t, int32_t, int32_t) = g_render_event_handler;
  if (handler) {
    handler(view_id, (int32_t)width, (int32_t)height, (int32_t)fill_mode);
  }
}

+ (BOOL)bindVideoStreamToRenderer:(int64_t)viewId
                         instance:(uintptr_t)instance
                           userId:(NSString* _Nullable)userId
                       streamType:(int32_t)streamType
                   frameAvailable:(void (^)(void))frameAvailable {
  auto video_renderer = std::static_pointer_cast<AppleTRTCVideoRenderer>(
      AppleTRTCVideoRenderer::CreateVideoRenderer(viewId));
  if (!video_renderer) return NO;

  void (^copied)(void) = [frameAvailable copy];
  video_renderer->SetFrameAvailableCallback(
      TRTCFrameAvailableBridge, (__bridge_retained void*)copied, TRTCReleaseBlockContext);
  video_renderer->SetRenderEventCallback(&TRTCRenderEventBridge);

  const bool ok = TRTCVideoRendererManager::GetInstance().BindVideoStreamToRenderer(
      reinterpret_cast<trtc_cloud>(instance),
      userId ? userId.UTF8String : "",
      streamType,
      video_renderer);
  return ok ? YES : NO;
}

+ (void)unbindVideoStreamWithRenderer:(uintptr_t)instance
                               userId:(NSString* _Nullable)userId
                           streamType:(int32_t)streamType {
  TRTCVideoRendererManager::GetInstance().UnbindVideoStreamWithRenderer(
      reinterpret_cast<trtc_cloud>(instance), userId ? userId.UTF8String : "", streamType);
}

+ (void)setFillMode:(uintptr_t)instance
             userId:(NSString* _Nullable)userId
         streamType:(int32_t)streamType
           fillMode:(int32_t)fillMode {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByRenderKey(
      reinterpret_cast<trtc_cloud>(instance), userId ? userId.UTF8String : "", streamType);
  if (video_renderer) {
    video_renderer->SetFillMode((int)fillMode);
  }
}

+ (void)destroyTexture:(int64_t)viewId {
  TRTCVideoRendererManager::GetInstance().UnbindVideoStreamWithRenderer(viewId);
}

+ (CVPixelBufferRef)copyPixelBufferByViewId:(int64_t)viewId {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(viewId);
  if (!video_renderer) return nullptr;
  CVPixelBufferRef pb =
      std::static_pointer_cast<AppleTRTCVideoRenderer>(video_renderer)->CopyPixelBuffer();
  return pb;
}

+ (void)setRenderEventHandler:(void (^)(int64_t, int32_t, int32_t, int32_t))handler {
  g_render_event_handler = [handler copy];
}

@end
