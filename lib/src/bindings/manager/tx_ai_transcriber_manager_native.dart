import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:tencent_rtc_sdk/src/api/ai_transcriber_manager.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer.dart';
import 'tx_ai_transcriber_manager_ffi.dart';

class TXAITranscriberManagerNative {
  TXAITranscriberManagerNative._(this._handle);

  static final TxAITranscriberManagerFFIBindings _bindings =
      TxAITranscriberManagerFFIBindings.load();

  static final _onStartedHandler = NativeEventPort
      .handler<TxAITranscriberListenerOnStarted>(
          'TRTCEventOnAITranscriberStarted');
  static final _onMessageHandler = NativeEventPort
      .handler<TxAITranscriberListenerOnMessageReceived>(
          'TRTCEventOnAITranscriberMessage');
  static final _onStoppedHandler = NativeEventPort
      .handler<TxAITranscriberListenerOnStopped>(
          'TRTCEventOnAITranscriberStopped');
  static final _onErrorHandler = NativeEventPort
      .handler<TxAITranscriberListenerOnError>('TRTCEventOnAITranscriberError');

  ffi.Pointer<ffi.Void> _handle;

  final Set<AITranscriberListener> _listeners = {};

  tx_ai_transcriber_listener? _nativeListener;

  NativeEventPort? _eventPort;

  static TXAITranscriberManagerNative create(ffi.Pointer<ffi.Void> handle) =>
      TXAITranscriberManagerNative._(handle);

  void startRealtimeTranscriber(TranscriberParams params) {
    ffi.Pointer<tx_ai_transcriber_params_t>? p;
    try {
      p = _buildParams(params);
      _bindings.startRealtimeTranscriber(_handle, p);
    } finally {
      if (p != null) _freeParams(p);
    }
  }

  void stopRealtimeTranscriber(String transcriberRobotId) {
    final idPtr = transcriberRobotId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.stopRealtimeTranscriber(_handle, idPtr);
    } finally {
      calloc.free(idPtr);
    }
  }

  void pauseReceivingMessage() => _bindings.pauseReceivingMessage(_handle);

  void resumeReceivingMessage() => _bindings.resumeReceivingMessage(_handle);

  void addListener(AITranscriberListener listener) {
    if (!_listeners.add(listener)) return;
    if (_nativeListener == null) _attachNativeListener();
  }

  void removeListener(AITranscriberListener listener) {
    if (!_listeners.remove(listener)) return;
    if (_listeners.isEmpty) _detachNativeListener();
  }

  void dispose() => disposeAll();

  void disposeAll() {
    try {
      _listeners.clear();
      _detachNativeListener();
    } finally {
      _handle = ffi.nullptr;
    }
  }

  void _attachNativeListener() {
    _eventPort = NativeEventPort(
        NativeEventKind.aiTranscriber, _handle, _dispatchEvent);
    _nativeListener = _bindings.createTranscriberListener(
      _handle,
      _onStartedHandler,
      _onMessageHandler,
      _onStoppedHandler,
      _onErrorHandler,
    );
    _bindings.addTranscriberListener(_handle, _nativeListener!);
  }

  void _detachNativeListener() {
    final listener = _nativeListener;
    _nativeListener = null;
    if (listener != null) {
      _bindings.removeTranscriberListener(_handle, listener);
      _bindings.destroyTranscriberListener(listener);
    }
    _eventPort?.close();
    _eventPort = null;
  }

  /// 快照迭代派发：回调中注册/反注册 listener 安全。
  /// 不做 try/catch 隔离：listener 自身的异常原样上抛，便于客户定位问题。
  void _forEachListener(void Function(AITranscriberListener l) action) {
    for (final l in List<AITranscriberListener>.of(_listeners)) {
      action(l);
    }
  }

  void _dispatchEvent(List<Object?> m) {
    switch (m[0]) {
      case 1:
        final roomId = NativeEventPort.string(m[1]);
        final robotId = NativeEventPort.string(m[2]);
        _forEachListener(
            (l) => l.onRealtimeTranscriberStarted?.call(roomId, robotId));
        break;
      case 2:
        final roomId = NativeEventPort.string(m[1]);
        final message = _readMessage(m);
        _forEachListener(
            (l) => l.onReceiveTranscriberMessage?.call(roomId, message));
        break;
      case 3:
        final roomId = NativeEventPort.string(m[1]);
        final robotId = NativeEventPort.string(m[2]);
        final reason =
            TranscriberStopReason.fromValue(NativeEventPort.integer(m[3]));
        _forEachListener((l) =>
            l.onRealtimeTranscriberStopped?.call(roomId, robotId, reason));
        break;
      case 4:
        final roomId = NativeEventPort.string(m[1]);
        final robotId = NativeEventPort.string(m[2]);
        final error = NativeEventPort.integer(m[3]);
        final errorInfo = NativeEventPort.string(m[4]);
        _forEachListener((l) => l.onRealtimeTranscriberError
            ?.call(roomId, robotId, error, errorInfo));
        break;
    }
  }

  static TranscriberMessage _readMessage(List<Object?> m) {
    final translationTexts = <String, String>{};
    final pairs = m[5];
    if (pairs is List) {
      for (var i = 0; i + 1 < pairs.length; i += 2) {
        translationTexts[NativeEventPort.string(pairs[i])] =
            NativeEventPort.string(pairs[i + 1]);
      }
    }
    return TranscriberMessage(
      segmentId: NativeEventPort.string(m[2]),
      speakerUserId: NativeEventPort.string(m[3]),
      sourceText: NativeEventPort.string(m[4]),
      translationTexts: translationTexts,
      timestamp: NativeEventPort.integer(m[6]),
      isCompleted: m[7] == true,
    );
  }

  ffi.Pointer<tx_ai_transcriber_params_t> _buildParams(TranscriberParams params) {
    final p = calloc<tx_ai_transcriber_params_t>();
    p.ref.transcriber_robot_id = _toChar(params.transcriberRobotId);
    p.ref.source_language = _toChar(params.sourceLanguage);

    final userIds = params.userIdsToTranscribe ?? const <String>[];
    if (userIds.isNotEmpty) {
      final arr = calloc<ffi.Pointer<ffi.Char>>(userIds.length);
      for (var i = 0; i < userIds.length; i++) {
        arr[i] = userIds[i].toNativeUtf8().cast<ffi.Char>();
      }
      p.ref.user_ids_to_transcribe = arr;
      p.ref.user_ids_count = userIds.length;
    } else {
      p.ref.user_ids_to_transcribe = ffi.nullptr;
      p.ref.user_ids_count = 0;
    }

    final langs = params.translationLanguages ?? const <String>[];
    if (langs.isNotEmpty) {
      final arr = calloc<ffi.Pointer<ffi.Char>>(langs.length);
      for (var i = 0; i < langs.length; i++) {
        arr[i] = langs[i].toNativeUtf8().cast<ffi.Char>();
      }
      p.ref.translation_languages = arr;
      p.ref.translation_languages_count = langs.length;
    } else {
      p.ref.translation_languages = ffi.nullptr;
      p.ref.translation_languages_count = 0;
    }
    return p;
  }

  void _freeParams(ffi.Pointer<tx_ai_transcriber_params_t> p) {
    _freeChar(p.ref.transcriber_robot_id);
    _freeChar(p.ref.source_language);
    if (p.ref.user_ids_to_transcribe != ffi.nullptr) {
      for (var i = 0; i < p.ref.user_ids_count; i++) {
        calloc.free(p.ref.user_ids_to_transcribe[i]);
      }
      calloc.free(p.ref.user_ids_to_transcribe);
    }
    if (p.ref.translation_languages != ffi.nullptr) {
      for (var i = 0; i < p.ref.translation_languages_count; i++) {
        calloc.free(p.ref.translation_languages[i]);
      }
      calloc.free(p.ref.translation_languages);
    }
    calloc.free(p);
  }

  ffi.Pointer<ffi.Char> _toChar(String? s) {
    if (s == null) return ffi.nullptr;
    return s.toNativeUtf8().cast<ffi.Char>();
  }

  void _freeChar(ffi.Pointer<ffi.Char> ptr) {
    if (ptr != ffi.nullptr) calloc.free(ptr);
  }
}
