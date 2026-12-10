// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "VideoPlatformViewFactory.h"

#import "TRTCPlatformView.h"

NS_ASSUME_NONNULL_BEGIN

static NSString *const kVideoPlatformViewNamespace = @"platformView";
static NSString *const kPlatformViewType = @"trtc_flutter_sdk/platform_view";
static NSString *const kMethodGetPlatformViewHandle = @"platformView.getPlatformViewHandle";
static NSString *const kMethodReleasePlatformViewHandle = @"platformView.releasePlatformViewHandle";

@implementation VideoPlatformViewFactory {
  NSMutableDictionary<NSNumber *, TRTCPlatformView *> *_views;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _views = [NSMutableDictionary dictionary];
  }
  return self;
}

#pragma mark - BasePlugin

- (NSString *_Nullable)getPluginName {
  return kVideoPlatformViewNamespace;
}

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar {
  [registrar registerViewFactory:self withId:kPlatformViewType];
}

- (void)handleMethod:(FlutterMethodCall *)call result:(FlutterResult)result {
  NSDictionary<NSString *, id> *args = [call.arguments isKindOfClass:[NSDictionary class]] ?
      (NSDictionary<NSString *, id> *)call.arguments :
      nil;

  if ([call.method isEqualToString:kMethodGetPlatformViewHandle]) {
    id viewIdValue = args[@"viewId"];
    if (![viewIdValue isKindOfClass:[NSNumber class]]) {
      result(@0);
      return;
    }
    result(@([self viewHandleForViewId:((NSNumber *)viewIdValue).longLongValue]));
    return;
  }

  if ([call.method isEqualToString:kMethodReleasePlatformViewHandle]) {
    id handleValue = args[@"handle"];
    if ([handleValue isKindOfClass:[NSNumber class]]) {
      [self releaseViewHandle:(uintptr_t)((NSNumber *)handleValue).unsignedLongLongValue];
    }
    result(nil);
    return;
  }

  result(FlutterMethodNotImplemented);
}

#pragma mark - FlutterPlatformViewFactory

#if TARGET_OS_OSX
- (NSView *)createWithViewIdentifier:(int64_t)viewId arguments:(id _Nullable)args {
  TRTCPlatformView *view = [[TRTCPlatformView alloc] initWithFrame:CGRectZero
                                                            viewId:viewId
                                                             owner:self];
  _views[@(viewId)] = view;
  return view;
}
#else
- (NSObject<FlutterPlatformView> *)createWithFrame:(CGRect)frame
                                    viewIdentifier:(int64_t)viewId
                                         arguments:(id _Nullable)args {
  TRTCPlatformView *view = [[TRTCPlatformView alloc] initWithFrame:frame viewId:viewId owner:self];
  _views[@(viewId)] = view;
  return view;
}
#endif

#if TARGET_OS_OSX
- (nullable NSObject<FlutterMessageCodec> *)createArgsCodec {
  return [FlutterStandardMessageCodec sharedInstance];
}
#else
- (NSObject<FlutterMessageCodec> *)createArgsCodec {
  return [FlutterStandardMessageCodec sharedInstance];
}
#endif

#pragma mark - 视图句柄

- (uintptr_t)viewHandleForViewId:(int64_t)viewId {
  return _views[@(viewId)].viewHandle;
}

- (void)releaseViewHandle:(uintptr_t)handle {
  for (NSNumber *viewId in _views.allKeys) {
    TRTCPlatformView *view = _views[viewId];
    if (view.viewHandle == handle) {
      [_views removeObjectForKey:viewId];
      return;
    }
  }
}

- (void)onViewDisposed:(int64_t)viewId {
  [_views removeObjectForKey:@(viewId)];
}

@end

NS_ASSUME_NONNULL_END
