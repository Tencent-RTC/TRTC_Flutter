// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_DARWIN_FLUTEREVENTBUS_H_
#define SDK_TRTC_FLUTTER_DARWIN_FLUTEREVENTBUS_H_

#import <TargetConditionals.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@interface FlutterEventBus : NSObject <FlutterStreamHandler>

/// Creates an event bus that publishes events on the given event channel.
- (instancetype)initWithChannelName:(NSString *)channelName NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

- (void)setupWithMessenger:(NSObject<FlutterBinaryMessenger> *)messenger
    NS_SWIFT_NAME(setup(messenger:));

- (void)dispose;

- (void)post:(NSDictionary<NSString *, id> *)event;

- (void)runOnMain:(dispatch_block_t)action;

@end

NS_ASSUME_NONNULL_END

#endif  // SDK_TRTC_FLUTTER_DARWIN_FLUTEREVENTBUS_H_
