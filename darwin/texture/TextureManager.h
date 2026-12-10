// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_TEXTURE_TEXTUREMANAGER_H_
#define SDK_TRTC_FLUTTER_DARWIN_TEXTURE_TEXTUREMANAGER_H_

#import <CoreVideo/CoreVideo.h>
#import <TargetConditionals.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

NS_ASSUME_NONNULL_BEGIN

typedef CVPixelBufferRef _Nullable (^FlutterPixelBufferProvider)(int64_t textureId);

@interface FlutterVideoTexture : NSObject <FlutterTexture>

@property(nonatomic, assign) int64_t textureId;

- (instancetype)initWithPixelBufferProvider:(FlutterPixelBufferProvider)provider;

@end

@interface TextureManager : NSObject

- (instancetype)initWithTextureRegistry:(NSObject<FlutterTextureRegistry> *)textureRegistry;

- (int64_t)createTextureWithPixelBufferProvider:(FlutterPixelBufferProvider)provider
    NS_SWIFT_NAME(createTexture(pixelBufferProvider:));

- (nullable FlutterVideoTexture *)getEntry:(int64_t)textureId;

- (NSArray<NSNumber *> *)getTextureIds;

- (void)notifyFrameAvailable:(int64_t)textureId;

- (void)destroyTexture:(int64_t)textureId;

- (void)releaseAllTextures;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_TEXTURE_TEXTUREMANAGER_H_
