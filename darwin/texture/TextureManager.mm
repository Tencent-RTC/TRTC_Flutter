// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "TextureManager.h"

NS_ASSUME_NONNULL_BEGIN

@implementation FlutterVideoTexture {
  FlutterPixelBufferProvider _pixelBufferProvider;
}

- (instancetype)initWithPixelBufferProvider:(FlutterPixelBufferProvider)provider {
  self = [super init];
  if (self) {
    _textureId = -1;
    _pixelBufferProvider = [provider copy];
  }
  return self;
}

- (CVPixelBufferRef _Nullable)copyPixelBuffer {
  if (_textureId < 0 || !_pixelBufferProvider) {
    return NULL;
  }
  return _pixelBufferProvider(_textureId);
}

@end

@implementation TextureManager {
  NSObject<FlutterTextureRegistry> *_textureRegistry;
  NSMutableDictionary<NSNumber *, FlutterVideoTexture *> *_entries;
}

- (instancetype)initWithTextureRegistry:(NSObject<FlutterTextureRegistry> *)textureRegistry {
  self = [super init];
  if (self) {
    _textureRegistry = textureRegistry;
    _entries = [NSMutableDictionary dictionary];
  }
  return self;
}

- (int64_t)createTextureWithPixelBufferProvider:(FlutterPixelBufferProvider)provider {
  FlutterVideoTexture *texture = [[FlutterVideoTexture alloc] initWithPixelBufferProvider:provider];
  int64_t textureId = [_textureRegistry registerTexture:texture];
  if (textureId < 0) {
    return -1;
  }
  texture.textureId = textureId;
  _entries[@(textureId)] = texture;
  return textureId;
}

- (FlutterVideoTexture *_Nullable)getEntry:(int64_t)textureId {
  return _entries[@(textureId)];
}

- (NSArray<NSNumber *> *)getTextureIds {
  return _entries.allKeys;
}

- (void)notifyFrameAvailable:(int64_t)textureId {
  if (!_entries[@(textureId)]) {
    return;
  }
  [_textureRegistry textureFrameAvailable:textureId];
}

- (void)destroyTexture:(int64_t)textureId {
  if (!_entries[@(textureId)]) {
    return;
  }
  [_entries removeObjectForKey:@(textureId)];
  [_textureRegistry unregisterTexture:textureId];
}

- (void)releaseAllTextures {
  for (NSNumber *textureId in _entries.allKeys) {
    [_textureRegistry unregisterTexture:textureId.longLongValue];
  }
  [_entries removeAllObjects];
}

@end
NS_ASSUME_NONNULL_END
