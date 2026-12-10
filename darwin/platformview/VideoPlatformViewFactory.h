// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_VIDEOPLATFORMVIEWFACTORY_H_
#define SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_VIDEOPLATFORMVIEWFACTORY_H_

#import <TargetConditionals.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#import <UIKit/UIKit.h>
#endif

#import "../BasePlugin.h"

NS_ASSUME_NONNULL_BEGIN

/// Factory that creates the TRTC video platform view and manages its native view handles.
@interface VideoPlatformViewFactory : NSObject <FlutterPlatformViewFactory, BasePlugin>

- (uintptr_t)viewHandleForViewId:(int64_t)viewId;

- (void)releaseViewHandle:(uintptr_t)handle;

- (void)onViewDisposed:(int64_t)viewId;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_PLATFORMVIEW_VIDEOPLATFORMVIEWFACTORY_H_
