// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_IOS_TENCENT_RTC_SDK_SOURCES_TENCENT_RTC_SDK_CORE_INCLUDE_LITEAVPLUGIN_H_
#define SDK_TRTC_FLUTTER_IOS_TENCENT_RTC_SDK_SOURCES_TENCENT_RTC_SDK_CORE_INCLUDE_LITEAVPLUGIN_H_

#import <Flutter/Flutter.h>
#import <TargetConditionals.h>

NS_ASSUME_NONNULL_BEGIN

/// Entry point of the LiteAV Flutter plugin, registered through the FlutterPlugin protocol.
@interface LiteAVPlugin : NSObject <FlutterPlugin>

#if !TARGET_OS_OSX
+ (int32_t)enableVideoProcess:(BOOL)enable;
#endif

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_IOS_TENCENT_RTC_SDK_SOURCES_TENCENT_RTC_SDK_CORE_INCLUDE_LITEAVPLUGIN_H_
