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

static void TRTCRenderEventBridge(
    void* handler_block, int64_t view_id, int width, int height, int fill_mode) {
  void (^handler)(int64_t, int32_t, int32_t, int32_t) =
      (__bridge void (^)(int64_t, int32_t, int32_t, int32_t))handler_block;
  if (handler) {
    handler(view_id, (int32_t)width, (int32_t)height, (int32_t)fill_mode);
  }
}

+ (BOOL)createVideoRenderer:(int64_t)viewId
             frameAvailable:(void (^)(void))frameAvailable
         renderEventHandler:(void (^)(int64_t, int32_t, int32_t, int32_t))renderEventHandler {
  auto video_renderer = std::static_pointer_cast<AppleTRTCVideoRenderer>(
      AppleTRTCVideoRenderer::CreateVideoRenderer(viewId));
  if (!video_renderer) return NO;

  void (^copied)(void) = [frameAvailable copy];
  video_renderer->SetFrameAvailableCallback(
      TRTCFrameAvailableBridge, (__bridge_retained void*)copied, TRTCReleaseBlockContext);

  void (^copiedHandler)(int64_t, int32_t, int32_t, int32_t) = [renderEventHandler copy];
  video_renderer->SetRenderEventCallback(
      (__bridge_retained void*)copiedHandler, &TRTCRenderEventBridge, TRTCReleaseBlockContext);
  TRTCVideoRendererManager::GetInstance().RegisterVideoRenderer(viewId, video_renderer);
  return YES;
}

+ (void)destroyVideoRenderer:(int64_t)viewId {
  TRTCVideoRendererManager::GetInstance().RemoveVideoRenderer(viewId);
}

+ (CVPixelBufferRef)copyPixelBufferByViewId:(int64_t)viewId {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(viewId);
  if (!video_renderer) return nullptr;
  CVPixelBufferRef pb =
      std::static_pointer_cast<AppleTRTCVideoRenderer>(video_renderer)->CopyPixelBuffer();
  return pb;
}

@end
