// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "LiteAVPlugin.h"
#import "BasePlugin.h"
#import "FlutterEventBus.h"
#import "platformview/VideoPlatformViewFactory.h"
#import "trtc/TRTCPlugin.h"
#import "trtc/TRTCReplayKitPlugin.h"

#if !TARGET_OS_OSX
#import <UIKit/UIKit.h>
#import <objc/message.h>
#endif

NS_ASSUME_NONNULL_BEGIN

static NSString *const kMainMethodChannelName = @"trtc_flutter_sdk/main_method_channel";
static NSString *const kMainEventChannelName = @"trtc_flutter_sdk/main_event_channel";
static NSString *const kMethodGetPlatformVersion = @"getPlatformVersion";
static NSString *const kNamespaceSeparator = @".";

@interface LiteAVPlugin ()

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar;

- (void)registerSubPlugin:(id<BasePlugin>)subPlugin;

@end

@implementation LiteAVPlugin {
  NSMutableDictionary<NSString *, id<BasePlugin>> *_subPlugins;
  FlutterEventBus *_mainEventBus;
}

#if !TARGET_OS_OSX
+ (int32_t)enableVideoProcess:(BOOL)enable {
  Class beautyClass = NSClassFromString(@"TencentRTCCloud");
  SEL selector = NSSelectorFromString(@"enableVideoProcess:");
  if (!beautyClass || ![beautyClass respondsToSelector:selector]) {
    return enable ? -1 : 0;
  }
  int32_t (*invoke)(id, SEL, BOOL) = (int32_t(*)(id, SEL, BOOL))objc_msgSend;
  return invoke(beautyClass, selector, enable);
}

- (void)detachFromEngineForRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
  [LiteAVPlugin enableVideoProcess:NO];
}
#endif

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
  LiteAVPlugin *instance = [[LiteAVPlugin alloc] init];
  [instance onAttachedToEngine:registrar];

  FlutterMethodChannel *channel =
      [FlutterMethodChannel methodChannelWithName:kMainMethodChannelName
                                  binaryMessenger:[registrar messenger]];
  [registrar addMethodCallDelegate:instance channel:channel];
}

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar {
  _subPlugins = [NSMutableDictionary dictionary];

  FlutterEventBus *eventBus = [[FlutterEventBus alloc] initWithChannelName:kMainEventChannelName];
  [eventBus setupWithMessenger:[registrar messenger]];
  _mainEventBus = eventBus;

  [self registerSubPlugin:[[TRTCPlugin alloc] initWithEventBus:eventBus]];
  [self registerSubPlugin:[[VideoPlatformViewFactory alloc] init]];

#if TRTC_HAS_REPLAYKIT_SUBPLUGIN
  [self registerSubPlugin:[[TRTCReplayKitPlugin alloc] init]];
#endif

  for (id<BasePlugin> subPlugin in _subPlugins.allValues) {
    [subPlugin onAttachedToEngine:registrar];
  }
}

#pragma mark - FlutterPlugin 方法通道

- (void)handleMethodCall:(FlutterMethodCall *)call result:(FlutterResult)result {
  NSString *method = call.method;

  if ([method isEqualToString:kMethodGetPlatformVersion]) {
#if TARGET_OS_OSX
    result([@"macOS "
        stringByAppendingString:[NSProcessInfo processInfo].operatingSystemVersionString]);
#else
    result([@"iOS " stringByAppendingString:[[UIDevice currentDevice] systemVersion]]);
#endif
    return;
  }

  // 按 "namespace.method" 分发到子插件。
  NSRange separator = [method rangeOfString:kNamespaceSeparator];
  if (separator.location != NSNotFound && separator.location > 0) {
    NSString *pluginName = [method substringToIndex:separator.location];
    id<BasePlugin> subPlugin = _subPlugins[pluginName];
    if (subPlugin) {
      [subPlugin handleMethod:call result:result];
      return;
    }
  }

  result(FlutterMethodNotImplemented);
}

#pragma mark - 子插件注册

- (void)registerSubPlugin:(id<BasePlugin>)subPlugin {
  NSString *pluginName = [subPlugin getPluginName];
  if (pluginName) {
    _subPlugins[pluginName] = subPlugin;
  }
}

@end
NS_ASSUME_NONNULL_END
