// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCNATIVEBRIDGE_H_
#define SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCNATIVEBRIDGE_H_

#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <stdint.h>

NS_ASSUME_NONNULL_BEGIN

/// Bridging layer that forwards video rendering and texture requests to the native TRTC SDK.
@interface TRTCNativeBridge : NSObject

+ (BOOL)createVideoRenderer:(int64_t)viewId
             frameAvailable:(void (^)(void))frameAvailable
         renderEventHandler:
             (void (^_Nullable)(int64_t viewId, int32_t width, int32_t height, int32_t fillMode))
                 renderEventHandler;

+ (void)destroyVideoRenderer:(int64_t)viewId;

+ (CVPixelBufferRef _Nullable)copyPixelBufferByViewId:(int64_t)viewId;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCNATIVEBRIDGE_H_
