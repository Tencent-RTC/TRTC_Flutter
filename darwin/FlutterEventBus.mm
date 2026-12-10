// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#import "FlutterEventBus.h"

NS_ASSUME_NONNULL_BEGIN

/// Weak proxy that forwards FlutterStreamHandler callbacks to the owning event bus,
/// so the event channel does not retain the bus.
@interface FlutterEventBusWeakHandler : NSObject <FlutterStreamHandler>

/// The event bus that receives the forwarded stream handler callbacks.
@property(nonatomic, weak, nullable) FlutterEventBus *target;

+ (instancetype)handlerWithTarget:(FlutterEventBus *)target;

@end

@interface FlutterEventBus ()

- (void)deliver:(NSDictionary<NSString *, id> *)event;

@end

@implementation FlutterEventBusWeakHandler

+ (instancetype)handlerWithTarget:(FlutterEventBus *)target {
  FlutterEventBusWeakHandler *handler = [[self alloc] init];
  handler.target = target;
  return handler;
}

- (FlutterError *_Nullable)onListenWithArguments:(id _Nullable)arguments
                                       eventSink:(FlutterEventSink)events {
  return [self.target onListenWithArguments:arguments eventSink:events];
}

- (FlutterError *_Nullable)onCancelWithArguments:(id _Nullable)arguments {
  return [self.target onCancelWithArguments:arguments];
}

@end

@implementation FlutterEventBus {
  NSString *_channelName;
  FlutterEventChannel *_eventChannel;
  FlutterEventSink _eventSink;
}

- (instancetype)initWithChannelName:(NSString *)channelName {
  self = [super init];
  if (self) {
    _channelName = [channelName copy];
  }
  return self;
}

- (void)dealloc {
  [self dispose];
}

- (void)setupWithMessenger:(NSObject<FlutterBinaryMessenger> *)messenger {
  [self dispose];
  FlutterEventChannel *channel = [FlutterEventChannel eventChannelWithName:_channelName
                                                           binaryMessenger:messenger];
  [channel setStreamHandler:[FlutterEventBusWeakHandler handlerWithTarget:self]];
  _eventChannel = channel;
}

- (void)dispose {
  [_eventChannel setStreamHandler:nil];
  _eventChannel = nil;
  _eventSink = nil;
}

- (void)post:(NSDictionary<NSString *, id> *)event {
  __weak __typeof__(self) weakSelf = self;
  [self runOnMain:^{
    [weakSelf deliver:event];
  }];
}

- (void)runOnMain:(dispatch_block_t)action {
  dispatch_async(dispatch_get_main_queue(), action);
}

- (void)deliver:(NSDictionary<NSString *, id> *)event {
  if (_eventSink) {
    _eventSink(event);
  }
}

- (FlutterError *_Nullable)onListenWithArguments:(id _Nullable)arguments
                                       eventSink:(FlutterEventSink)events {
  _eventSink = events;
  return nil;
}

- (FlutterError *_Nullable)onCancelWithArguments:(id _Nullable)arguments {
  _eventSink = nil;
  return nil;
}

@end
NS_ASSUME_NONNULL_END
