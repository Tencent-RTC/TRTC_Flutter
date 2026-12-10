// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_TRTCPLATFORMVIEW_H_
#define SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_TRTCPLATFORMVIEW_H_

#import <TargetConditionals.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#import <UIKit/UIKit.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@class VideoPlatformViewFactory;

#if TARGET_OS_OSX
@interface TRTCPlatformView : NSView
#else
@interface TRTCPlatformView : NSObject <FlutterPlatformView>
#endif

@property(nonatomic, readonly) uintptr_t viewHandle;

- (instancetype)initWithFrame:(CGRect)frame
                       viewId:(int64_t)viewId
                        owner:(VideoPlatformViewFactory *)owner;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_TRTCPLATFORMVIEW_H_
