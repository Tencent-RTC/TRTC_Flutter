// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "TRTCPlugin.h"

#import <TargetConditionals.h>

#import "../texture/TextureManager.h"
#import "LiteAVPlugin.h"
#import "TRTCNativeBridge.h"

NS_ASSUME_NONNULL_BEGIN

static NSString *const kTRTCPluginNamespace = @"trtcPlugin";

static NSString *const kMethodCreateTexture = @"trtcPlugin.createTexture";
static NSString *const kMethodBindVideoStream = @"trtcPlugin.bindVideoStream";
static NSString *const kMethodUnbindVideoStream = @"trtcPlugin.unbindVideoStream";
static NSString *const kMethodSetFillMode = @"trtcPlugin.setFillMode";
static NSString *const kMethodDestroyTexture = @"trtcPlugin.destroyTexture";
static NSString *const kMethodHandleSnapshotPath = @"trtcPlugin.handleSnapshotPath";
static NSString *const kMethodEnableVideoProcessByNative = @"trtcPlugin.enableVideoProcessByNative";

static FlutterError *trtcBadArgumentsError(void) {
  return [FlutterError errorWithCode:@"BAD_ARGS" message:nil details:nil];
}

static NSNumber *_Nullable trtcNumberValue(id value) {
  return [value isKindOfClass:[NSNumber class]] ? (NSNumber *)value : nil;
}

static NSString *_Nullable trtcStringValue(id value) {
  return [value isKindOfClass:[NSString class]] ? (NSString *)value : nil;
}

static int32_t trtcInt32Value(NSNumber *_Nullable value) {
  return value ? value.intValue : 0;
}

static NSString *trtcStandardizedPath(NSString *path) {
  if (path.length == 0) {
    return @"";
  }
  NSURL *url = [NSURL fileURLWithPath:path];
  NSString *standardized = url.standardizedURL.path;
  return standardized.length > 0 ? standardized : path;
}

static BOOL trtcIsPathInsideDirectory(NSString *path, NSString *directory) {
  if (path.length == 0 || directory.length == 0) {
    return NO;
  }
  if ([path isEqualToString:directory]) {
    return YES;
  }
  if (![path hasPrefix:directory]) {
    return NO;
  }
  return [path characterAtIndex:directory.length] == '/';
}

static NSString *trtcDefaultSnapshotDirectory(void) {
  NSArray<NSString *> *paths =
      NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
  NSString *directory = paths.firstObject ?: NSTemporaryDirectory();
  return trtcStandardizedPath(directory);
}

@interface TRTCPlugin ()

/// Event bus used to push render callbacks to the Dart side.
@property(nonatomic, strong) FlutterEventBus *eventBus;

/// Texture manager that owns the textures created for video streams.
@property(nonatomic, strong, nullable) TextureManager *textureManager;

@end

@implementation TRTCPlugin

- (instancetype)initWithEventBus:(FlutterEventBus *)eventBus {
  self = [super init];
  if (self) {
    _eventBus = eventBus;
  }
  return self;
}

- (NSString *_Nullable)getPluginName {
  return kTRTCPluginNamespace;
}

- (void)onAttachedToEngine:(NSObject<FlutterPluginRegistrar> *)registrar {
  self.textureManager = [[TextureManager alloc] initWithTextureRegistry:[registrar textures]];

  __weak __typeof__(self) weakSelf = self;
  [TRTCNativeBridge
      setRenderEventHandler:^(int64_t viewId, int32_t width, int32_t height, int32_t fillMode) {
        [weakSelf.eventBus post:@{
          @"type" : kTRTCPluginNamespace,
          @"viewId" : @(viewId),
          @"width" : @(width),
          @"height" : @(height),
          @"fillMode" : @(fillMode),
        }];
      }];
}

- (void)handleMethod:(FlutterMethodCall *)call result:(FlutterResult)result {
  NSDictionary<NSString *, id> *args = [call.arguments isKindOfClass:[NSDictionary class]] ?
      (NSDictionary<NSString *, id> *)call.arguments :
      nil;

  if ([call.method isEqualToString:kMethodCreateTexture]) {
    [self handleCreateTextureWithResult:result];
  } else if ([call.method isEqualToString:kMethodBindVideoStream]) {
    [self handleBindVideoStreamWithArguments:args result:result];
  } else if ([call.method isEqualToString:kMethodUnbindVideoStream]) {
    [self handleUnbindVideoStreamWithArguments:args result:result];
  } else if ([call.method isEqualToString:kMethodSetFillMode]) {
    [self handleSetFillModeWithArguments:args result:result];
  } else if ([call.method isEqualToString:kMethodDestroyTexture]) {
    [self handleDestroyTextureWithArguments:args result:result];
  } else if ([call.method isEqualToString:kMethodHandleSnapshotPath]) {
    [self handleSnapshotPath:args result:result];
  } else if ([call.method isEqualToString:kMethodEnableVideoProcessByNative]) {
    [self handleEnableVideoProcessByNative:args result:result];
  } else {
    result(FlutterMethodNotImplemented);
  }
}

#pragma mark - 方法实现

- (void)handleCreateTextureWithResult:(FlutterResult)result {
  TextureManager *textureManager = self.textureManager;
  if (!textureManager) {
    result(trtcBadArgumentsError());
    return;
  }
  int64_t textureId = [textureManager
      createTextureWithPixelBufferProvider:^CVPixelBufferRef _Nullable(int64_t viewId) {
        return [TRTCNativeBridge copyPixelBufferByViewId:viewId];
      }];
  result(@{@"textureId" : @(textureId)});
}

- (void)handleBindVideoStreamWithArguments:(nullable NSDictionary<NSString *, id> *)args
                                    result:(FlutterResult)result {
  NSNumber *textureIdValue = trtcNumberValue(args[@"textureId"]);
  NSNumber *trtcCloudValue = trtcNumberValue(args[@"trtcCloud"]);
  if (!textureIdValue || !trtcCloudValue || trtcCloudValue.unsignedLongLongValue == 0 ||
      ![self.textureManager getEntry:textureIdValue.longLongValue]) {
    result(trtcBadArgumentsError());
    return;
  }

  const int64_t textureId = textureIdValue.longLongValue;
  __weak __typeof__(self) weakSelf = self;
  BOOL ok = [TRTCNativeBridge
      bindVideoStreamToRenderer:textureId
                       instance:(uintptr_t)trtcCloudValue.unsignedLongLongValue
                         userId:trtcStringValue(args[@"userId"])
                     streamType:trtcInt32Value(trtcNumberValue(args[@"streamType"]))
                 frameAvailable:^{
                   [weakSelf.textureManager notifyFrameAvailable:textureId];
                 }];
  result(@(ok));
}

- (void)handleUnbindVideoStreamWithArguments:(nullable NSDictionary<NSString *, id> *)args
                                      result:(FlutterResult)result {
  NSNumber *trtcCloudValue = trtcNumberValue(args[@"trtcCloud"]);
  if (!trtcCloudValue) {
    result(trtcBadArgumentsError());
    return;
  }

  [TRTCNativeBridge
      unbindVideoStreamWithRenderer:(uintptr_t)trtcCloudValue.unsignedLongLongValue
                             userId:trtcStringValue(args[@"userId"])
                         streamType:trtcInt32Value(trtcNumberValue(args[@"streamType"]))];
  result(@YES);
}

- (void)handleSetFillModeWithArguments:(nullable NSDictionary<NSString *, id> *)args
                                result:(FlutterResult)result {
  NSNumber *trtcCloudValue = trtcNumberValue(args[@"trtcCloud"]);
  if (!trtcCloudValue) {
    result(trtcBadArgumentsError());
    return;
  }

  [TRTCNativeBridge setFillMode:(uintptr_t)trtcCloudValue.unsignedLongLongValue
                         userId:trtcStringValue(args[@"userId"])
                     streamType:trtcInt32Value(trtcNumberValue(args[@"streamType"]))
                       fillMode:trtcInt32Value(trtcNumberValue(args[@"fillMode"]))];
  result(@YES);
}

- (void)handleDestroyTextureWithArguments:(nullable NSDictionary<NSString *, id> *)args
                                   result:(FlutterResult)result {
  NSNumber *textureIdValue = trtcNumberValue(args[@"textureId"]);
  if (!textureIdValue) {
    result(trtcBadArgumentsError());
    return;
  }

  const int64_t textureId = textureIdValue.longLongValue;
  if (![self.textureManager getEntry:textureId]) {
    result(@YES);
    return;
  }

  [TRTCNativeBridge destroyTexture:textureId];
  [self.textureManager destroyTexture:textureId];
  result(@YES);
}

- (void)handleEnableVideoProcessByNative:(nullable NSDictionary<NSString *, id> *)args
                                  result:(FlutterResult)result {
#if !TARGET_OS_OSX
  NSNumber *enableValue = trtcNumberValue(args[@"enable"]);
  BOOL enable = enableValue ? enableValue.boolValue : NO;
  int32_t code = [LiteAVPlugin enableVideoProcess:enable];
  result(@(code));
#else
  result(@(-2));
#endif
}

- (void)handleSnapshotPath:(nullable NSDictionary<NSString *, id> *)args
                    result:(FlutterResult)result {
  NSString *path = trtcStringValue(args[@"path"]);
  if (path.length == 0) {
    result(trtcDefaultSnapshotDirectory());
    return;
  }

  NSString *home = trtcStandardizedPath(NSHomeDirectory());

  if ([path hasPrefix:@"/"]) {
    NSString *standardized = trtcStandardizedPath(path);
    result(trtcIsPathInsideDirectory(standardized, home) ? standardized :
                                                           trtcDefaultSnapshotDirectory());
    return;
  }

  NSMutableArray<NSString *> *parts = [NSMutableArray array];
  for (NSString *component in [path componentsSeparatedByString:@"/"]) {
    if (component.length > 0) {
      [parts addObject:component];
    }
  }
  if (parts.count == 0) {
    result(trtcDefaultSnapshotDirectory());
    return;
  }

  NSString *base = nil;
  NSString *first = [parts[0] lowercaseString];
  if ([first isEqualToString:@"documents"]) {
    base =
        NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
  } else if ([first isEqualToString:@"library"]) {
    base =
        NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES).firstObject;
  } else if ([first isEqualToString:@"caches"]) {
    base =
        NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
  } else if ([first isEqualToString:@"tmp"]) {
    base = NSTemporaryDirectory();
  }

  if (base.length == 0) {
    base = trtcDefaultSnapshotDirectory();
  } else {
    [parts removeObjectAtIndex:0];
  }

  NSString *resolved = base;
  for (NSString *component in parts) {
    resolved = [resolved stringByAppendingPathComponent:component];
  }

  NSString *standardized = trtcStandardizedPath(resolved);
  NSString *standardizedBase = trtcStandardizedPath(base);
  result(trtcIsPathInsideDirectory(standardized, standardizedBase) ?
             standardized :
             trtcDefaultSnapshotDirectory());
}

@end
NS_ASSUME_NONNULL_END
