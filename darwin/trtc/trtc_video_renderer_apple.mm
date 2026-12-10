// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "trtc_video_renderer_apple.h"

#import <Foundation/Foundation.h>
#include <string.h>

void AppleTRTCVideoRenderer::OnRenderVideoPixelFrame(const uint8_t* rgba, int width, int height) {
  if (!rgba || width <= 0 || height <= 0) return;

  NSDictionary* attrs = @{
    (__bridge NSString*)kCVPixelBufferMetalCompatibilityKey : @YES,
    (__bridge NSString*)kCVPixelBufferIOSurfacePropertiesKey : @{},
  };

  CVPixelBufferRef pb = nullptr;
  CVReturn status = CVPixelBufferCreate(kCFAllocatorDefault,
                                        width,
                                        height,
                                        kCVPixelFormatType_32BGRA,
                                        (__bridge CFDictionaryRef)attrs,
                                        &pb);
  if (status != kCVReturnSuccess || !pb) return;

  CVReturn lock_status = CVPixelBufferLockBaseAddress(pb, 0);
  if (lock_status != kCVReturnSuccess) {
    CFRelease(pb);
    return;
  }
  uint8_t* dst = static_cast<uint8_t*>(CVPixelBufferGetBaseAddress(pb));
  if (!dst) {
    CVPixelBufferUnlockBaseAddress(pb, 0);
    CFRelease(pb);
    return;
  }
  size_t bytes_per_row = CVPixelBufferGetBytesPerRow(pb);
  size_t src_stride = static_cast<size_t>(width) * 4;

  for (int y = 0; y < height; ++y) {
    memcpy(dst + y * bytes_per_row, rgba + y * src_stride, src_stride);
  }
  CVPixelBufferUnlockBaseAddress(pb, 0);

  CVPixelBufferRef old = nullptr;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    old = latest_pb_;
    latest_pb_ = pb;
  }
  if (old) CFRelease(old);
  NotifyFrameAvailable();
}

void AppleTRTCVideoRenderer::OnRenderVideoFrame(const trtc_video_frame_t* frame) {
  if (!frame) return;
  CVPixelBufferRef pb = reinterpret_cast<CVPixelBufferRef>(frame->data);
  if (!pb) return;

  CFRetain(pb);
  CVPixelBufferRef old = nullptr;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    old = latest_pb_;
    latest_pb_ = pb;
  }
  if (old) CFRelease(old);
  NotifyFrameAvailable();
}

AppleTRTCVideoRenderer::~AppleTRTCVideoRenderer() {
  CVPixelBufferRef old = nullptr;
  std::shared_ptr<void> ctx;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    old = latest_pb_;
    latest_pb_ = nullptr;
    ctx = std::move(frame_available_context_);
    frame_available_callback_ = nullptr;
  }
  if (old) CFRelease(old);
}

CVPixelBufferRef AppleTRTCVideoRenderer::CopyPixelBuffer() {
  std::lock_guard<std::mutex> lock(mutex_);
  if (latest_pb_) CFRetain(latest_pb_);
  return latest_pb_;
}

std::shared_ptr<TRTCVideoRenderer> AppleTRTCVideoRenderer::CreateVideoRenderer(int64_t view_id) {
  return std::make_shared<AppleTRTCVideoRenderer>(view_id);
}
