// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "TRTCReplayKitPlugin.h"

#if TRTC_HAS_REPLAYKIT_SUBPLUGIN

#if __has_include(<TXLiteAVSDK_Professional/TXLiteAVSDK.h>)
#import <TXLiteAVSDK_Professional/TXLiteAVSDK.h>
#elif __has_include(<TXLiteAVSDK_TRTC/TXLiteAVSDK.h>)
#import <TXLiteAVSDK_TRTC/TXLiteAVSDK.h>
#else
#error "TRTCReplayKitPlugin requires one of TXLiteAVSDK_Professional or TXLiteAVSDK_TRTC"
#endif

static NSString *const kTRTCReplayKitNamespace NS_ASSUME_NONNULL_BEGIN = @"trtc";
static NSString *const kMethodStartScreenCaptureByReplaykit = @"trtc.startScreenCaptureByReplaykit";

@implementation TRTCReplayKitPlugin

#pragma mark - BasePlugin

- (NSString *_Nullable)getPluginName {
  return kTRTCReplayKitNamespace;
}

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar {
}

- (void)handleMethod:(FlutterMethodCall *)call result:(FlutterResult)result {
  if ([call.method isEqualToString:kMethodStartScreenCaptureByReplaykit]) {
    [self startScreenCaptureByReplaykitWithCall:call result:result];
    return;
  }
  result(FlutterMethodNotImplemented);
}

#pragma mark - 方法实现

- (void)startScreenCaptureByReplaykitWithCall:(FlutterMethodCall *)call
                                       result:(FlutterResult)result {
  NSDictionary<NSString *, id> *args = [call.arguments isKindOfClass:[NSDictionary class]] ?
      (NSDictionary<NSString *, id> *)call.arguments :
      nil;
  id streamTypeValue = args[@"streamType"];
  id encParamValue = args[@"encParam"];
  if (![streamTypeValue isKindOfClass:[NSNumber class]] ||
      ![encParamValue isKindOfClass:[NSDictionary class]]) {
    result([FlutterError errorWithCode:@"-1001" message:@"invalid arguments" details:nil]);
    return;
  }
  NSDictionary<NSString *, id> *encParamMap = (NSDictionary<NSString *, id> *)encParamValue;
  id appGroupValue = args[@"appGroup"];
  NSString *appGroup = [appGroupValue isKindOfClass:[NSString class]] ? appGroupValue : @"";

  TRTCVideoEncParam *encParam = [[TRTCVideoEncParam alloc] init];
  id value = nil;
  if ([(value = encParamMap[@"videoResolution"]) isKindOfClass:[NSNumber class]]) {
    encParam.videoResolution = (TRTCVideoResolution)((NSNumber *)value).intValue;
  }
  if ([(value = encParamMap[@"videoResolutionMode"]) isKindOfClass:[NSNumber class]]) {
    encParam.resMode = (TRTCVideoResolutionMode)((NSNumber *)value).intValue;
  }
  if ([(value = encParamMap[@"videoFps"]) isKindOfClass:[NSNumber class]]) {
    encParam.videoFps = ((NSNumber *)value).intValue;
  }
  if ([(value = encParamMap[@"videoBitrate"]) isKindOfClass:[NSNumber class]]) {
    encParam.videoBitrate = ((NSNumber *)value).intValue;
  }
  if ([(value = encParamMap[@"minVideoBitrate"]) isKindOfClass:[NSNumber class]]) {
    encParam.minVideoBitrate = ((NSNumber *)value).intValue;
  }
  if ([(value = encParamMap[@"enableAdjustRes"]) isKindOfClass:[NSNumber class]]) {
    encParam.enableAdjustRes = ((NSNumber *)value).boolValue;
  }

  TRTCVideoStreamType streamType = TRTCVideoStreamTypeSub;
  const int rawStreamType = ((NSNumber *)streamTypeValue).intValue;
  if (rawStreamType >= TRTCVideoStreamTypeBig && rawStreamType <= TRTCVideoStreamTypeSub) {
    streamType = (TRTCVideoStreamType)rawStreamType;
  }

  [[TRTCCloud sharedInstance] startScreenCaptureByReplaykit:streamType
                                                   encParam:encParam
                                                   appGroup:appGroup];
  result(@0);
}

@end

NS_ASSUME_NONNULL_END

#endif  // TRTC_HAS_REPLAYKIT_SUBPLUGIN
