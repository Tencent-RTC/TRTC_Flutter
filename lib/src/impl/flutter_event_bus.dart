import 'package:flutter/services.dart';

class FlutterEventBus {
  FlutterEventBus._();

  static const String _channelName = 'trtc_flutter_sdk/main_event_channel';

  static final FlutterEventBus instance = FlutterEventBus._();

  late final Stream<Map<String, dynamic>> _rawStream =
      const EventChannel(_channelName)
          .receiveBroadcastStream()
          .where((e) => e is Map)
          .cast<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .asBroadcastStream();

  Stream<T> on<T extends Object>(T? Function(Map<String, dynamic> raw) parse) {
    return _rawStream.map(parse).where((e) => e != null).cast<T>();
  }
}
