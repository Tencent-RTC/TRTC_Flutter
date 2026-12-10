// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCPLUGIN_H_
#define SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCPLUGIN_H_

#import "../BasePlugin.h"
#import "../FlutterEventBus.h"

NS_ASSUME_NONNULL_BEGIN

/// Flutter plugin that handles texture and video stream methods for the TRTC module.
@interface TRTCPlugin : NSObject <BasePlugin>

- (instancetype)initWithEventBus:(FlutterEventBus *)eventBus;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCPLUGIN_H_
