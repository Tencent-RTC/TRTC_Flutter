import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:isolate';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'trtc_observer_ffi.dart';

final TRTCObserverFFIBindings _bindings = TRTCObserverFFIBindings.instance;

bool _dartApiInitialized = false;

void _ensureDartApiInitialized() {
  if (_dartApiInitialized) return;
  _bindings.initDartApiDL(ffi.NativeApi.initializeApiDLData);
  _dartApiInitialized = true;
}

class TRTCObserver {
  TRTCObserver(this._handle);

  final ffi.Pointer<ffi.Void> _handle;

  ReceivePort? _receivePort;

  void Function(String type, Map<String, dynamic> params)? _onEvent;

  void registerObserver(
      void Function(String type, Map<String, dynamic> params) onEvent) {
    _onEvent = onEvent;

    _ensureDartApiInitialized();

    _receivePort?.close();
    _receivePort = ReceivePort();
    _receivePort!.listen((message) {
      if (message is! String) return;
      final data = jsonDecode(message) as Map<String, dynamic>;
      final type = data['type'] as String? ?? '';
      final params = (data['params'] as Map?)?.cast<String, dynamic>() ??
          <String, dynamic>{};
      _onEvent?.call(type, params);
    });

    _bindings.registerObserver(_receivePort!.sendPort.nativePort, _handle);
  }

  void unRegisterObserver() {
    if (_receivePort != null) {
      _bindings.unRegisterObserver(_handle);
      _receivePort!.close();
      _receivePort = null;
    }
    _onEvent = null;
  }

  void releaseCloudCallback() {
    _bindings.releaseCloudCallback(_handle);
  }

  void unbindVideoStreams() {
    _bindings.unbindVideoStreams(_handle);
  }

  bool bindVideoStream(String? userId, int streamType, int viewId) {
    final nativeUserId = _toNativeUserId(userId);
    try {
      return _bindings.bindVideoStream(_handle, nativeUserId, streamType, viewId) != 0;
    } finally {
      calloc.free(nativeUserId);
    }
  }

  void unbindVideoStream(String? userId, int streamType) {
    final nativeUserId = _toNativeUserId(userId);
    try {
      _bindings.unbindVideoStream(_handle, nativeUserId, streamType);
    } finally {
      calloc.free(nativeUserId);
    }
  }

  void setVideoRenderFillMode(String? userId, int streamType, int fillMode) {
    final nativeUserId = _toNativeUserId(userId);
    try {
      _bindings.setVideoRenderFillMode(_handle, nativeUserId, streamType, fillMode);
    } finally {
      calloc.free(nativeUserId);
    }
  }

  static ffi.Pointer<ffi.Char> _toNativeUserId(String? userId) {
    return userId == null
        ? ffi.nullptr.cast<ffi.Char>()
        : userId.toNativeUtf8().cast<ffi.Char>();
  }
}

abstract final class NativeEventKind {
  static const int cloud = 0;
  static const int log = 1;
  static const int audioFrame = 2;
  static const int device = 3;
  static const int chorus = 4;
  static const int aiTranscriber = 5;
  static const int audioEffect = 6;
}

class NativeEventPort {
  NativeEventPort(this._kind, this._instance,
      void Function(List<Object?> message) onMessage)
      : _port = ReceivePort() {
    _ensureDartApiInitialized();
    _port.listen((message) {
      if (message is List && message.isNotEmpty) onMessage(message);
    });
    _bindings.bindEventPort(_kind, _instance, _port.sendPort.nativePort);
  }

  final int _kind;
  final ffi.Pointer<ffi.Void> _instance;
  final ReceivePort _port;
  bool _closed = false;

  static ffi.Pointer<ffi.NativeFunction<T>> handler<T extends Function>(
          String symbol) =>
      _bindings.lookupHandler<T>(symbol);

  void close() {
    if (_closed) return;
    _closed = true;
    _bindings.unbindEventPort(_kind, _instance, _port.sendPort.nativePort);
    _port.close();
  }

  static String string(Object? value) => value is Uint8List
      ? utf8.decode(value, allowMalformed: true)
      : (value is String ? value : '');

  static Uint8List bytes(Object? value) =>
      value is Uint8List ? value : Uint8List(0);

  static int integer(Object? value) => value is int ? value : 0;

  static double float(Object? value) =>
      value is double ? value : (value is int ? value.toDouble() : 0.0);
}
