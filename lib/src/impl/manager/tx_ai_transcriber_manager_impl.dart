import 'dart:ffi' as ffi;

import 'package:tencent_rtc_sdk/src/bindings/manager/tx_ai_transcriber_manager_native.dart';
import 'package:tencent_rtc_sdk/src/api/ai_transcriber_manager.dart';

class TXAITranscriberManagerImpl implements AITranscriberManager {
  TXAITranscriberManagerImpl._(this._native);

  final TXAITranscriberManagerNative _native;

  static TXAITranscriberManagerImpl create(ffi.Pointer<ffi.Void> handle) =>
      TXAITranscriberManagerImpl._(TXAITranscriberManagerNative.create(handle));

  void dispose() => _native.dispose();

  @override
  void startRealtimeTranscriber(TranscriberParams params) =>
      _native.startRealtimeTranscriber(params);

  @override
  void stopRealtimeTranscriber(String transcriberRobotId) =>
      _native.stopRealtimeTranscriber(transcriberRobotId);

  @override
  void pauseReceivingMessage() => _native.pauseReceivingMessage();

  @override
  void resumeReceivingMessage() => _native.resumeReceivingMessage();

  @override
  void addListener(AITranscriberListener listener) =>
      _native.addListener(listener);

  @override
  void removeListener(AITranscriberListener listener) =>
      _native.removeListener(listener);
}
