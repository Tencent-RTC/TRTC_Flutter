// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_BASEPLUGIN_H_
#define SDK_TRTC_FLUTTER_DARWIN_BASEPLUGIN_H_

#import <TargetConditionals.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@protocol BasePlugin <NSObject>

- (nullable NSString *)getPluginName NS_SWIFT_NAME(getPluginName());

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar
    NS_SWIFT_NAME(onAttachedToEngine(_:));

- (void)handleMethod:(FlutterMethodCall *)call result:(FlutterResult)result;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_BASEPLUGIN_H_
