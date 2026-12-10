// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCREPLAYKITPLUGIN_H_
#define SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCREPLAYKITPLUGIN_H_

#import <TargetConditionals.h>

#if !TARGET_OS_OSX && (__has_include(<TXLiteAVSDK_Professional/TXLiteAVSDK.h>) ||             \
     __has_include(<TXLiteAVSDK_Professional_Player_Premium/TXLiteAVSDK.h>))
#define TRTC_HAS_REPLAYKIT_SUBPLUGIN 1
#else
#define TRTC_HAS_REPLAYKIT_SUBPLUGIN 0
#endif

#if TRTC_HAS_REPLAYKIT_SUBPLUGIN

#import "../BasePlugin.h"

NS_ASSUME_NONNULL_BEGIN

/// Flutter plugin that bridges the ReplayKit screen sharing subplugin of the TRTC SDK.
@interface TRTCReplayKitPlugin : NSObject <BasePlugin>
@end

NS_ASSUME_NONNULL_END

#endif  // TRTC_HAS_REPLAYKIT_SUBPLUGIN

#endif  // SDK_TRTC_FLUTTER_DARWIN_TRTC_TRTCREPLAYKITPLUGIN_H_
