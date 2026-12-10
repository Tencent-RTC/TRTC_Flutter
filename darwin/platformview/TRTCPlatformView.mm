// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "TRTCPlatformView.h"

#import "VideoPlatformViewFactory.h"

NS_ASSUME_NONNULL_BEGIN

@implementation TRTCPlatformView {
  int64_t _viewId;
  __weak VideoPlatformViewFactory *_owner;
#if !TARGET_OS_OSX
  UIView *_renderView;
#endif
}

- (instancetype)initWithFrame:(CGRect)frame
                       viewId:(int64_t)viewId
                        owner:(VideoPlatformViewFactory *)owner {
#if TARGET_OS_OSX
  self = [super initWithFrame:frame];
#else
  self = [super init];
#endif
  if (self) {
    _viewId = viewId;
    _owner = owner;
#if TARGET_OS_OSX
    self.wantsLayer = YES;
    self.layer.backgroundColor = [NSColor blackColor].CGColor;
#else
    _renderView = [[UIView alloc] initWithFrame:frame];
    _renderView.backgroundColor = [UIColor blackColor];
#endif
  }
  return self;
}

- (uintptr_t)viewHandle {
#if TARGET_OS_OSX
  return (uintptr_t)(__bridge void *)self;
#else
  return (uintptr_t)(__bridge void *)_renderView;
#endif
}

#if !TARGET_OS_OSX
- (UIView *)view {
  return _renderView;
}
#endif

- (void)dealloc {
  [_owner onViewDisposed:_viewId];
}

@end

NS_ASSUME_NONNULL_END
