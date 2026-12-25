import 'dart:convert' show utf8;
import 'dart:ffi' as ffi;
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_listener.dart';
import 'package:tencent_rtc_sdk/src/bindings/base/tx_liteav_base_ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/chorus_music_player/tx_chorus_music_player_ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/manager/tx_ai_transcriber_manager_ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/manager/tx_audio_effect_manager_ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/manager/tx_device_manager_ffi.dart';
import 'trtc_cloud_ffi.dart';
import 'trtc_observer.dart';
import 'trtc_observer_ffi.dart';

class TRTCCloudNative {
  static const int logLevelInfo = 0;
  static const int logLevelWarning = 1;
  static const int logLevelError = 2;
  static const int logLevelFatal = 3;

  TRTCCloudNative._(this._handle) : _observer = TRTCObserver(_handle);

  static final TRTCFFIBindings _bindings = TRTCFFIBindings.load();

  static final _onLogHandler = NativeEventPort
      .handler<TRTCLogCallbackOnLog>('TRTCEventOnLog');
  static final _onCapturedHandler = NativeEventPort
      .handler<TRTCAudioFrameCallbackOnCaptured>(
          'TRTCEventOnCapturedAudioFrame');
  static final _onLocalProcessedHandler = NativeEventPort
      .handler<TRTCAudioFrameCallbackOnLocalProcessed>(
          'TRTCEventOnLocalProcessedAudioFrame');
  static final _onPlayHandler = NativeEventPort
      .handler<TRTCAudioFrameCallbackOnPlay>('TRTCEventOnPlayAudioFrame');
  static final _onMixedPlayHandler = NativeEventPort
      .handler<TRTCAudioFrameCallbackOnMixedPlay>(
          'TRTCEventOnMixedPlayAudioFrame');
  static final _onMixedAllHandler = NativeEventPort
      .handler<TRTCAudioFrameCallbackOnMixedAll>(
          'TRTCEventOnMixedAllAudioFrame');

  ffi.Pointer<ffi.Void> _handle;

  final TRTCObserver _observer;

  NativeEventPort? _logPort;

  trtc_log_callback? _logCallback;

  NativeEventPort? _audioFramePort;

  trtc_audio_frame_callback? _audioFrameCallback;

  int get handleAddress => _handle.address;

  ffi.Pointer<ffi.Void> get instancePointer => _handle;

  static ffi.Pointer<ffi.Void> get sharedInstanceNativePointer =>
      _bindings.getInstance(ffi.nullptr);

  static TRTCCloudNative createMainInstance() {
    return TRTCCloudNative._(_bindings.getInstance(ffi.nullptr));
  }

  /// Probes every bound native symbol once and logs a warning listing those
  /// missing from the loaded native library (binary/SDK version skew).
  ///
  /// Symbol lookups are lazy (per symbol, on first use), so a missing symbol
  /// only breaks the API that needs it; this is a diagnostic aid, not a gate.
  static void logMissingNativeSymbols() {
    final missing = <String, List<String>>{
      'trtc_cloud': TRTCFFIBindings.load().findMissingSymbols(),
      'observer': TRTCObserverFFIBindings.load().findMissingSymbols(),
      'device_manager': TxDeviceManagerFFIBindings.load().findMissingSymbols(),
      'audio_effect_manager':
          TxAudioEffectManagerFFIBindings.load().findMissingSymbols(),
      'ai_transcriber_manager':
          TxAITranscriberManagerFFIBindings.load().findMissingSymbols(),
      'chorus_music_player':
          TxChorusMusicPlayerFFIBindings.load().findMissingSymbols(),
      'liteav_base': TxLiteAvBaseFFIBindings.load().findMissingSymbols(),
    }..removeWhere((_, symbols) => symbols.isEmpty);
    if (missing.isEmpty) return;
    final total =
        missing.values.fold<int>(0, (sum, symbols) => sum + symbols.length);
    final message =
        'native library is missing $total bound symbol(s): $missing. '
        'The related APIs will fail on first call; check that the liteav '
        'binary version matches this plugin.';
    try {
      writeLog(logLevelError, 'tencent_rtc_sdk', 'TRTCCloudNative', message);
    } catch (_) {
      // trtc_cloud_write_log itself may be the missing symbol.
      debugPrint(message);
    }
  }

  bool bindVideoStream(int viewId, String? userId, int streamType) =>
      _observer.bindVideoStream(userId, streamType, viewId);

  void unbindVideoStream(String? userId, int streamType) =>
      _observer.unbindVideoStream(userId, streamType);

  void setVideoRenderFillMode(String? userId, int streamType, int fillMode) =>
      _observer.setVideoRenderFillMode(userId, streamType, fillMode);

  void destroyInstance() {
    final handle = _handle;
    try {
      _observer.unbindVideoStreams();
      _disposeLogCallback();
      _disposeAudioFrameCallback();
      _bindings.destroyInstance(handle);
    } finally {
      _handle = ffi.nullptr;
      _observer.releaseCloudCallback();
    }
  }

  TRTCCloudNative? createSubCloud() {
    final handle = _bindings.createSubCloud(_handle);
    if (handle == ffi.nullptr) return null;
    return TRTCCloudNative._(handle);
  }

  void destroySubCloud(TRTCCloudNative subCloud) {
    final subHandle = subCloud._handle;
    try {
      subCloud._observer.unbindVideoStreams();
      subCloud._disposeLogCallback();
      subCloud._disposeAudioFrameCallback();
      _bindings.destroySubCloud(_handle, subHandle);
    } finally {
      subCloud._handle = ffi.nullptr;
      subCloud._observer.releaseCloudCallback();
    }
  }

  void registerObserver(
          void Function(String type, Map<String, dynamic> params) onEvent) =>
      _observer.registerObserver(onEvent);

  void unRegisterObserver() => _observer.unRegisterObserver();

  void enterRoom(TRTCParams params, TRTCAppScene scene) {
    final p = _buildParams(params);
    try {
      _bindings.enterRoom(_handle, p.ref, scene.value());
    } finally {
      _freeParams(p);
    }
  }

  void exitRoom() {
    _bindings.exitRoom(_handle);
  }

  void switchRole(TRTCRoleType role) {
    _bindings.switchRole(_handle, role.value());
  }

  void switchRoom(TRTCSwitchRoomConfig config) {
    final p = calloc<trtc_switch_room_config_t>();
    p.ref.room_id = config.roomId;
    p.ref.str_room_id = _toChar(config.strRoomId);
    p.ref.user_sig = _toChar(config.userSig);
    p.ref.private_map_key = _toChar(config.privateMapKey);
    try {
      _bindings.switchRoom(_handle, p.ref);
    } finally {
      _freeChar(p.ref.str_room_id);
      _freeChar(p.ref.user_sig);
      _freeChar(p.ref.private_map_key);
      calloc.free(p);
    }
  }

  void connectOtherRoom(String jsonParams) {
    final jsonPtr = jsonParams.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.connectOtherRoom(_handle, jsonPtr);
    } finally {
      calloc.free(jsonPtr);
    }
  }

  void disconnectOtherRoom() {
    _bindings.disconnectOtherRoom(_handle);
  }

  void setDefaultStreamRecvMode(bool autoRecvAudio, bool autoRecvVideo) {
    _bindings.setDefaultStreamRecvMode(_handle, autoRecvAudio, autoRecvVideo);
  }

  void startPublishMediaStream(
    TRTCPublishTarget target,
    TRTCStreamEncoderParam params,
    TRTCStreamMixingConfig config,
  ) {
    final t = _buildPublishTarget(target);
    final e = _buildStreamEncoderParam(params);
    final c = _buildStreamMixingConfig(config);
    try {
      _bindings.startPublishMediaStream(_handle, t, e, c);
    } finally {
      _freePublishTarget(t);
      _freeStreamEncoderParam(e);
      _freeStreamMixingConfig(c);
    }
  }

  void updatePublishMediaStream(
    String taskId,
    TRTCPublishTarget target,
    TRTCStreamEncoderParam params,
    TRTCStreamMixingConfig config,
  ) {
    final taskIdPtr = taskId.toNativeUtf8().cast<ffi.Char>();
    final t = _buildPublishTarget(target);
    final e = _buildStreamEncoderParam(params);
    final c = _buildStreamMixingConfig(config);
    try {
      _bindings.updatePublishMediaStream(_handle, taskIdPtr, t, e, c);
    } finally {
      calloc.free(taskIdPtr);
      _freePublishTarget(t);
      _freeStreamEncoderParam(e);
      _freeStreamMixingConfig(c);
    }
  }

  void stopPublishMediaStream(String taskId) {
    final taskIdPtr = taskId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.stopPublishMediaStream(_handle, taskIdPtr);
    } finally {
      calloc.free(taskIdPtr);
    }
  }

  void startLocalAudio(TRTCAudioQuality quality) {
    _bindings.startLocalAudio(_handle, quality.value());
  }

  void stopLocalAudio() {
    _bindings.stopLocalAudio(_handle);
  }

  void muteLocalAudio(bool mute) {
    _bindings.muteLocalAudio(_handle, mute);
  }

  void muteRemoteAudio(String userId, bool mute) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.muteRemoteAudio(_handle, userIdPtr, mute);
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void muteAllRemoteAudio(bool mute) {
    _bindings.muteAllRemoteAudio(_handle, mute);
  }

  void setRemoteAudioVolume(String userId, int volume) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.setRemoteAudioVolume(_handle, userIdPtr, volume);
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void setAudioCaptureVolume(int volume) {
    _bindings.setAudioCaptureVolume(_handle, volume);
  }

  int getAudioCaptureVolume() {
    return _bindings.getAudioCaptureVolume(_handle);
  }

  void setAudioPlayoutVolume(int volume) {
    _bindings.setAudioPlayoutVolume(_handle, volume);
  }

  int getAudioPlayoutVolume() {
    return _bindings.getAudioPlayoutVolume(_handle);
  }

  int startLocalRecording(TRTCLocalRecordingParams params) {
    final p = calloc<trtc_local_recording_params_t>();
    p.ref.file_path = _toChar(params.filePath);
    p.ref.record_type = params.recordType.value();
    p.ref.interval = params.interval;
    p.ref.max_duration_per_file = params.maxDurationPerFile;
    try {
      return _bindings.startLocalRecording(_handle, p.ref);
    } finally {
      _freeChar(p.ref.file_path);
      calloc.free(p);
    }
  }

  void stopLocalRecording() {
    _bindings.stopLocalRecording(_handle);
  }

  static ffi.Pointer<ffi.Void> _viewPointer(int viewId) {
    if (viewId == 0) {
      return ffi.nullptr;
    }
    if (TRTCPlatform.isOhos) {
      return 'liteav_surface_$viewId'.toNativeUtf8().cast<ffi.Void>();
    }
    return ffi.Pointer<ffi.Void>.fromAddress(viewId);
  }

  static void _freeViewPointer(ffi.Pointer<ffi.Void> view) {
    if (TRTCPlatform.isOhos && view != ffi.nullptr) {
      calloc.free(view);
    }
  }

  void startLocalPreview(bool frontCamera, [int viewId = 0]) {
    final view = _viewPointer(viewId);
    try {
      _bindings.startLocalPreview(_handle, frontCamera, view);
    } finally {
      _freeViewPointer(view);
    }
  }

  void stopLocalPreview() {
    _bindings.stopLocalPreview(_handle);
  }

  void updateLocalView([int viewId = 0]) {
    final view = _viewPointer(viewId);
    try {
      _bindings.updateLocalView(_handle, view);
    } finally {
      _freeViewPointer(view);
    }
  }

  void startRemoteView(String userId, int streamType, [int viewId = 0]) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    final view = _viewPointer(viewId);
    try {
      _bindings.startRemoteView(_handle, userIdPtr, streamType, view);
    } finally {
      calloc.free(userIdPtr);
      _freeViewPointer(view);
    }
  }

  void updateRemoteView(String userId, int streamType, [int viewId = 0]) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    final view = _viewPointer(viewId);
    try {
      _bindings.updateRemoteView(_handle, userIdPtr, streamType, view);
    } finally {
      calloc.free(userIdPtr);
      _freeViewPointer(view);
    }
  }

  void stopRemoteView(String userId, int streamType) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.stopRemoteView(_handle, userIdPtr, streamType);
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void muteRemoteVideoStream(String userId, int streamType, bool mute) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.muteRemoteVideoStream(_handle, userIdPtr, streamType, mute);
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void setLocalRenderParams(
      {int rotation = 0, int fillMode = 0, int mirrorType = 0}) {
    _bindings.setLocalRenderParams(_handle, rotation, fillMode, mirrorType);
  }

  void setRemoteRenderParams(String userId, int streamType,
      {int rotation = 0, int fillMode = 0, int mirrorType = 0}) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    final params = calloc<trtc_render_params_t>();
    try {
      params.ref.rotation = rotation;
      params.ref.fill_mode = fillMode;
      params.ref.mirror_type = mirrorType;
      _bindings.setRemoteRenderParams(_handle, userIdPtr, streamType, params.ref);
    } finally {
      calloc.free(params);
      calloc.free(userIdPtr);
    }
  }

  void setVideoMuteImage(Uint8List? bgra, int width, int height, int fps) {
    if (bgra == null) {
      _bindings.setVideoMuteImage(_handle, ffi.nullptr, fps);
      return;
    }
    final buffer = calloc<ffi.Uint8>(bgra.length);
    final image = calloc<trtc_image_buffer_t>();
    try {
      final dst = buffer.cast<ffi.Uint8>();
      for (var i = 0; i < bgra.length; i++) {
        dst[i] = bgra[i];
      }
      image.ref.buffer = buffer.cast<ffi.Char>();
      image.ref.length = bgra.length;
      image.ref.width = width;
      image.ref.height = height;
      _bindings.setVideoMuteImage(_handle, image, fps);
    } finally {
      calloc.free(buffer);
      calloc.free(image);
    }
  }

  int snapshotVideo(String userId, TRTCVideoStreamType streamType,
      TRTCSnapshotSourceType sourceType) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      return _bindings.snapshotVideo(
          _handle, userIdPtr, streamType.value(), sourceType.value());
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void setWatermark(String imagePath, TRTCVideoStreamType streamType,
      double x, double y, double width) {
    final srcPtr = imagePath.isEmpty
        ? ffi.nullptr
        : imagePath.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.setWaterMark(
        _handle,
        streamType.value(),
        srcPtr,
        0,
        0,
        0,
        x,
        y,
        width,
        true,
      );
    } finally {
      if (srcPtr != ffi.nullptr) {
        calloc.free(srcPtr);
      }
    }
  }

  void startScreenCapture(
      int viewId, int streamType, TRTCVideoEncParam? encParam) {
    final view = _viewPointer(viewId);
    final param =
        encParam == null ? ffi.nullptr : _buildVideoEncParam(encParam);
    try {
      _bindings.startScreenCapture(_handle, view, streamType, param);
    } finally {
      _freeViewPointer(view);
      if (param != ffi.nullptr) calloc.free(param);
    }
  }

  void stopScreenCapture() {
    _bindings.stopScreenCapture(_handle);
  }

  void pauseScreenCapture() {
    _bindings.pauseScreenCapture(_handle);
  }

  void resumeScreenCapture() {
    _bindings.resumeScreenCapture(_handle);
  }

  void setGravitySensorAdaptiveMode(TRTCGSensorMode mode) {
    _bindings.setGravitySensorAdaptiveMode(_handle, mode.value());
  }

  TRTCScreenCaptureSourceList? getScreenCaptureSources(
      TRTCSize thumbnail, TRTCSize icon) {
    final thumb = calloc<trtc_size_t>();
    final iconS = calloc<trtc_size_t>();
    final listPtr = calloc<trtc_screen_capture_source_list>();
    final countPtr = calloc<ffi.Int32>();
    thumb.ref.width = thumbnail.width;
    thumb.ref.height = thumbnail.height;
    iconS.ref.width = icon.width;
    iconS.ref.height = icon.height;
    try {
      final ret = _bindings.getScreenCaptureSourceList(
          _handle, thumb.ref, iconS.ref, listPtr, countPtr);
      if (ret != 0 || listPtr.value == ffi.nullptr) return null;
      final count = countPtr.value;
      final infos = <TRTCScreenCaptureSourceInfo>[];
      final thumbLength = thumbnail.width * thumbnail.height * 4;
      final iconLength = icon.width * icon.height * 4;
      for (var i = 0; i < count; i++) {
        final info = calloc<trtc_screen_capture_source_info_t>();
        info.ref.source_name = calloc<ffi.Char>(512);
        info.ref.thumb_bgra.buffer = calloc<ffi.Char>(thumbLength);
        info.ref.icon_bgra.buffer = calloc<ffi.Char>(iconLength);
        try {
          final r =
              _bindings.getScreenCaptureSourcesInfo(listPtr.value, i, info);
          if (r == 0) infos.add(_sourceInfoFrom(info.ref));
        } finally {
          calloc.free(info.ref.source_name);
          calloc.free(info.ref.thumb_bgra.buffer);
          calloc.free(info.ref.icon_bgra.buffer);
          calloc.free(info);
        }
      }
      return TRTCScreenCaptureSourceList(count: infos.length, sourceList: infos);
    } finally {
      if (listPtr.value != ffi.nullptr) {
        _bindings.releaseScreenCaptureSourcesList(listPtr.value);
      }
      calloc.free(thumb);
      calloc.free(iconS);
      calloc.free(listPtr);
      calloc.free(countPtr);
    }
  }

  void selectScreenCaptureTarget(
    TRTCScreenCaptureSourceInfo source,
    TRTCRect rect,
    TRTCScreenCaptureProperty property,
  ) {
    final src = calloc<trtc_screen_capture_source_info_t>();
    final r = calloc<trtc_rect_t>();
    final prop = calloc<trtc_screen_capture_property_t>();
    try {
      src.ref.type = source.type.value();
      src.ref.source_id = source.viewId == 0
          ? ffi.nullptr
          : ffi.Pointer<ffi.Void>.fromAddress(source.viewId);
      src.ref.source_name = _toChar(source.sourceName);
      src.ref.is_minimize_window = source.isMinimizeWindow ? 1 : 0;
      src.ref.is_main_screen = source.isMainScreen ? 1 : 0;
      r.ref.left = rect.left;
      r.ref.top = rect.top;
      r.ref.right = rect.right;
      r.ref.bottom = rect.bottom;
      prop.ref.enable_capture_mouse = property.enableCaptureMouse ? 1 : 0;
      prop.ref.enable_high_light = property.enableHighLight ? 1 : 0;
      prop.ref.enable_high_performance = property.enableHighPerformance ? 1 : 0;
      prop.ref.high_light_color = property.highLightColor;
      prop.ref.high_light_width = property.highLightWidth;
      prop.ref.enable_capture_child_window =
          property.enableCaptureChildWindow ? 1 : 0;
      _bindings.selectScreenCaptureTarget(_handle, src.ref, r.ref, prop.ref);
    } finally {
      _freeChar(src.ref.source_name);
      calloc.free(src);
      calloc.free(r);
      calloc.free(prop);
    }
  }

  void addExcludedShareWindow(int windowId) {
    _bindings.addExcludedShareWindow(_handle, windowId);
  }

  void removeExcludedShareWindow(int windowId) {
    _bindings.removeExcludedShareWindow(_handle, windowId);
  }

  void removeAllExcludedShareWindow() {
    _bindings.removeAllExcludedShareWindows(_handle);
  }

  void addIncludedShareWindow(int windowId) {
    _bindings.addIncludedShareWindow(_handle, windowId);
  }

  void removeIncludedShareWindow(int windowId) {
    _bindings.removeIncludedShareWindow(_handle, windowId);
  }

  void removeAllIncludedShareWindow() {
    _bindings.removeAllIncludedShareWindows(_handle);
  }

  void muteLocalVideo(TRTCVideoStreamType streamType, bool mute) {
    _bindings.muteLocalVideo(_handle, streamType.value(), mute);
  }

  void muteAllRemoteVideoStreams(bool mute) {
    _bindings.muteAllRemoteVideoStreams(_handle, mute);
  }

  void stopAllRemoteView() {
    _bindings.stopAllRemoteView(_handle);
  }

  void setVideoEncoderParam(TRTCVideoEncParam param) {
    final p = _buildVideoEncParam(param);
    try {
      _bindings.setVideoEncoderParam(_handle, p.ref);
    } finally {
      calloc.free(p);
    }
  }

  void setVideoEncoderMirror(bool mirror) {
    _bindings.setVideoEncoderMirror(_handle, mirror);
  }

  void setNetworkQosParam(TRTCNetworkQosParam param) {
    final p = calloc<trtc_network_qos_param_t>();
    p.ref.preference = param.preference.value();
    p.ref.control_mode = 1;
    try {
      _bindings.setNetworkQosParam(_handle, p.ref);
    } finally {
      calloc.free(p);
    }
  }

  int enableSmallVideoStream(bool enable, TRTCVideoEncParam param) {
    final p = _buildVideoEncParam(param);
    try {
      return _bindings.enableSmallVideoStream(_handle, enable, p.ref);
    } finally {
      calloc.free(p);
    }
  }

  void setRemoteVideoStreamType(
      String userId, TRTCVideoStreamType streamType) {
    final userIdPtr = userId.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.setRemoteVideoStreamType(_handle, userIdPtr, streamType.value());
    } finally {
      calloc.free(userIdPtr);
    }
  }

  void setSubStreamEncoderParam(TRTCVideoEncParam param) {
    _bindings.setSubStreamEncoderParam(
      _handle,
      param.videoResolution.value(),
      param.videoResolutionMode.value(),
      param.videoFps,
      param.videoBitrate,
      param.minVideoBitrate,
      param.enableAdjustRes,
    );
  }

  void enableAudioVolumeEvaluation(
      bool enable, TRTCAudioVolumeEvaluateParams params) {
    final p = calloc<trtc_audio_volume_evaluate_params_t>();
    p.ref.interval = params.interval;
    p.ref.enable_vad_detection = params.enableVadDetection ? 1 : 0;
    p.ref.enable_pitch_calculation = params.enablePitchCalculation ? 1 : 0;
    p.ref.enable_spectrum_calculation = params.enableSpectrumCalculation ? 1 : 0;
    try {
      _bindings.enableAudioVolumeEvaluation(_handle, enable, p.ref);
    } finally {
      calloc.free(p);
    }
  }

  void setBeautyStyle(
      TRTCBeautyStyle style, int beauty, int white, int ruddiness) {
    _bindings.setBeautyStyle(_handle, style.value(), beauty, white, ruddiness);
  }

  void startSystemAudioLoopback({String? deviceName}) {
    final namePtr = _toChar(deviceName);
    try {
      _bindings.startSystemAudioLoopback(_handle, namePtr);
    } finally {
      _freeChar(namePtr);
    }
  }

  void stopSystemAudioLoopback() {
    _bindings.stopSystemAudioLoopback(_handle);
  }

  void setSystemAudioLoopbackVolume(int volume) {
    _bindings.setSystemAudioLoopbackVolume(_handle, volume);
  }

  void enableCustomAudioCapture(bool enable) {
    _bindings.enableCustomAudioCapture(_handle, enable);
  }

  void sendCustomAudioData(TRTCAudioFrame frame) {
    final f = calloc<trtc_audio_frame_t>();
    final dataPtr = _bytesToNative(frame.data);
    final extraPtr = _bytesToNative(frame.extraData);
    f.ref.audio_format = frame.audioFormat.value();
    f.ref.data = dataPtr.cast<ffi.Char>();
    f.ref.length = frame.length;
    f.ref.sample_rate = frame.sampleRate;
    f.ref.channel = frame.channel;
    f.ref.timestamp = frame.timestamp;
    f.ref.extra_data = extraPtr.cast<ffi.Char>();
    f.ref.extra_data_length = frame.extraDataLength;
    try {
      _bindings.sendCustomAudioData(_handle, f.ref);
    } finally {
      if (dataPtr != ffi.nullptr) calloc.free(dataPtr);
      if (extraPtr != ffi.nullptr) calloc.free(extraPtr);
      calloc.free(f);
    }
  }

  int setAudioFrameCallback(TRTCAudioFrameCallback? callback) {
    _disposeAudioFrameCallback();
    if (callback == null) {
      return _bindings.setAudioFrameCallback(_handle, ffi.nullptr);
    }

    _audioFramePort = NativeEventPort(
        NativeEventKind.audioFrame, _handle, (message) {
      final frame = _audioFrameFromMessage(message);
      switch (message[0]) {
        case 1:
          callback.onCapturedAudioFrame(frame);
          break;
        case 2:
          callback.onLocalProcessedAudioFrame(frame);
          break;
        case 3:
          callback.onPlayAudioFrame(frame, NativeEventPort.string(message[9]));
          break;
        case 4:
          callback.onMixedPlayAudioFrame(frame);
          break;
        case 5:
          callback.onMixedAllAudioFrame(frame);
          break;
      }
    });

    _audioFrameCallback = _bindings.createAudioFrameCallback(
      _handle,
      _onCapturedHandler,
      _onLocalProcessedHandler,
      _onPlayHandler,
      _onMixedPlayHandler,
      _onMixedAllHandler,
    );
    return _bindings.setAudioFrameCallback(_handle, _audioFrameCallback!);
  }

  bool sendCustomCmdMsg(int cmdId, String data, bool reliable, bool ordered) {
    final bytes = Uint8List.fromList(utf8.encode(data));
    final dataPtr = _bytesToNative(bytes);
    try {
      final ret = _bindings.sendCustomCmdMsg(
          _handle, cmdId, dataPtr, bytes.length, reliable, ordered);
      return ret != 0;
    } finally {
      if (dataPtr != ffi.nullptr) calloc.free(dataPtr);
    }
  }

  bool sendSEIMsg(String data, int repeatCount) {
    final bytes = Uint8List.fromList(utf8.encode(data));
    final dataPtr = _bytesToNative(bytes);
    try {
      final ret =
          _bindings.sendSEIMsg(_handle, dataPtr, bytes.length, repeatCount);
      return ret != 0;
    } finally {
      if (dataPtr != ffi.nullptr) calloc.free(dataPtr);
    }
  }

  int startSpeedTest(TRTCSpeedTestParams params) {
    final p = calloc<trtc_speed_test_params_t>();
    p.ref.sdk_app_id = params.sdkAppId;
    p.ref.user_id = _toChar(params.userId);
    p.ref.user_sig = _toChar(params.userSig);
    p.ref.expected_up_bandwidth = params.expectedUpBandwidth;
    p.ref.expected_down_bandwidth = params.expectedDownBandwidth;
    p.ref.scene = params.scene.value();
    try {
      return _bindings.startSpeedTest(_handle, p.ref);
    } finally {
      _freeChar(p.ref.user_id);
      _freeChar(p.ref.user_sig);
      calloc.free(p);
    }
  }

  void stopSpeedTest() {
    _bindings.stopSpeedTest(_handle);
  }

  ffi.Pointer<ffi.Uint8> _bytesToNative(Uint8List bytes) {
    if (bytes.isEmpty) return ffi.nullptr;
    final ptr = calloc<ffi.Uint8>(bytes.length);
    for (var i = 0; i < bytes.length; i++) {
      ptr[i] = bytes[i];
    }
    return ptr;
  }

  ffi.Pointer<trtc_video_enc_param_t> _buildVideoEncParam(TRTCVideoEncParam e) {
    final p = calloc<trtc_video_enc_param_t>();
    p.ref.video_resolution = e.videoResolution.value();
    p.ref.res_mode = e.videoResolutionMode.value();
    p.ref.video_fps = e.videoFps;
    p.ref.video_bitrate = e.videoBitrate;
    p.ref.min_video_bitrate = e.minVideoBitrate;
    p.ref.enable_adjust_res = e.enableAdjustRes ? 1 : 0;
    return p;
  }

  ffi.Pointer<ffi.Void> getDeviceManagerHandle() =>
      _bindings.getDeviceManager(_handle);

  ffi.Pointer<ffi.Void> getAudioEffectManagerHandle() =>
      _bindings.getAudioEffectManager(_handle);

  ffi.Pointer<ffi.Void> getAITranscriberManagerHandle() =>
      _bindings.getAITranscriberManager(_handle);

  String getSDKVersion() {
    final ptr = _bindings.getSDKVersion(_handle);
    if (ptr == ffi.nullptr) return '';
    return ptr.cast<Utf8>().toDartString();
  }

  void setLogParams({
    TRTCLogLevel level = TRTCLogLevel.none,
    bool consoleEnabled = false,
    bool compressEnabled = true,
    String? path,
  }) {
    final p = calloc<trtc_log_param_t>();
    p.ref.level = level.value();
    p.ref.console_enabled = consoleEnabled ? 1 : 0;
    p.ref.compress_enabled = compressEnabled ? 1 : 0;
    p.ref.path = _toChar(path);
    try {
      _bindings.setLogParams(_handle, p.ref);
    } finally {
      _freeChar(p.ref.path);
      calloc.free(p);
    }
  }

  void setLogCallback(TRTCLogCallback? callback) {
    _disposeLogCallback();
    if (callback == null) {
      _bindings.setLogCallback(_handle, ffi.nullptr);
      return;
    }
    final onLog = callback.onLog;
    _logPort = NativeEventPort(NativeEventKind.log, _handle, (message) {
      onLog(
        NativeEventPort.string(message[1]),
        _logLevelFrom(NativeEventPort.integer(message[2])),
        NativeEventPort.string(message[3]),
      );
    });

    _logCallback = _bindings.createLogCallback(_handle, _onLogHandler);
    _bindings.setLogCallback(_handle, _logCallback!);
  }

  void showDebugView(int showType) {
    _bindings.showDebugView(_handle, showType);
  }

  String callExperimentalApi(String jsonStr) {
    final jsonPtr = jsonStr.toNativeUtf8().cast<ffi.Char>();
    try {
      final resultPtr = _bindings.callExperimentalApi(_handle, jsonPtr);
      if (resultPtr == ffi.nullptr) return '';
      return resultPtr.cast<Utf8>().toDartString();
    } finally {
      calloc.free(jsonPtr);
    }
  }

  static void writeLog(int level, String location, String tag, String message) {
    final locationPtr = location.toNativeUtf8().cast<ffi.Char>();
    final tagPtr = tag.toNativeUtf8().cast<ffi.Char>();
    final messagePtr = message.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.writeLog(level, locationPtr, tagPtr, messagePtr);
    } finally {
      calloc.free(locationPtr);
      calloc.free(tagPtr);
      calloc.free(messagePtr);
    }
  }

  void _disposeLogCallback() {
    if (_logCallback != null) {
      _bindings.setLogCallback(_handle, ffi.nullptr);
      _bindings.destroyLogCallback(_logCallback!);
      _logCallback = null;
    }
    _logPort?.close();
    _logPort = null;
  }

  void _disposeAudioFrameCallback() {
    if (_audioFrameCallback != null) {
      _bindings.setAudioFrameCallback(_handle, ffi.nullptr);
      _bindings.destroyAudioFrameCallback(_audioFrameCallback!);
      _audioFrameCallback = null;
    }
    _audioFramePort?.close();
    _audioFramePort = null;
  }

  TRTCAudioFrame _audioFrameFromMessage(List<Object?> m) {
    return TRTCAudioFrame(
      audioFormat: _audioFormatFrom(NativeEventPort.integer(m[1])),
      data: NativeEventPort.bytes(m[2]),
      length: NativeEventPort.integer(m[3]),
      sampleRate: NativeEventPort.integer(m[4]),
      channel: NativeEventPort.integer(m[5]),
      timestamp: NativeEventPort.integer(m[6]),
      extraData: NativeEventPort.bytes(m[7]),
      extraDataLength: NativeEventPort.integer(m[8]),
    );
  }

  Uint8List _copyBytes(ffi.Pointer<ffi.Uint8> ptr, int length) {
    if (ptr == ffi.nullptr || length <= 0) return Uint8List(0);
    return Uint8List.fromList(ptr.asTypedList(length));
  }

  TRTCScreenCaptureSourceInfo _sourceInfoFrom(
      trtc_screen_capture_source_info_t s) {
    return TRTCScreenCaptureSourceInfo(
      type: _sourceTypeFrom(s.type),
      viewId: s.source_id == ffi.nullptr ? 0 : s.source_id.address,
      sourceName: s.source_name == ffi.nullptr
          ? ''
          : s.source_name.cast<Utf8>().toDartString(),
      thumbBGRA: _imageBufferFrom(s.thumb_bgra),
      iconBGRA: _imageBufferFrom(s.icon_bgra),
      isMinimizeWindow: s.is_minimize_window != 0,
      isMainScreen: s.is_main_screen != 0,
      x: s.x,
      y: s.y,
      width: s.width,
      height: s.height,
    );
  }

  TRTCImageBuffer _imageBufferFrom(trtc_image_buffer_t b) {
    return TRTCImageBuffer(
      buffer: _copyBytes(b.buffer.cast<ffi.Uint8>(), b.length),
      length: b.length,
      width: b.width,
      height: b.height,
    );
  }

  TRTCScreenCaptureSourceType _sourceTypeFrom(int v) {
    for (final e in TRTCScreenCaptureSourceType.values) {
      if (e.value() == v) return e;
    }
    return TRTCScreenCaptureSourceType.unknown;
  }

  TRTCAudioFrameFormat _audioFormatFrom(int v) {
    for (final e in TRTCAudioFrameFormat.values) {
      if (e.value() == v) return e;
    }
    return TRTCAudioFrameFormat.none;
  }

  TRTCLogLevel _logLevelFrom(int v) {
    for (final e in TRTCLogLevel.values) {
      if (e.value() == v) return e;
    }
    return TRTCLogLevel.info;
  }

  ffi.Pointer<ffi.Char> _toChar(String? s) {
    if (s == null) return ffi.nullptr;
    return s.toNativeUtf8().cast<ffi.Char>();
  }

  ffi.Pointer<ffi.Char> _urlBytesToChar(Uint8List bytes) =>
      _toChar(utf8.decode(bytes, allowMalformed: true));

  void _freeChar(ffi.Pointer<ffi.Char> ptr) {
    if (ptr != ffi.nullptr) calloc.free(ptr);
  }

  ffi.Pointer<trtc_params_t> _buildParams(TRTCParams params) {
    final p = calloc<trtc_params_t>();
    p.ref.sdk_app_id = params.sdkAppId;
    p.ref.user_id = _toChar(params.userId);
    p.ref.user_sig = _toChar(params.userSig);
    p.ref.room_id = params.roomId;
    p.ref.str_room_id = _toChar(params.strRoomId);
    p.ref.role = params.role.value();
    p.ref.stream_id = _toChar(params.streamId);
    p.ref.user_define_record_id = _toChar(params.userDefineRecordId);
    p.ref.private_map_key = _toChar(params.privateMapKey);
    p.ref.business_info = _toChar(params.businessInfo);
    return p;
  }

  void _freeParams(ffi.Pointer<trtc_params_t> p) {
    _freeChar(p.ref.user_id);
    _freeChar(p.ref.user_sig);
    _freeChar(p.ref.str_room_id);
    _freeChar(p.ref.stream_id);
    _freeChar(p.ref.user_define_record_id);
    _freeChar(p.ref.private_map_key);
    _freeChar(p.ref.business_info);
    calloc.free(p);
  }

  ffi.Pointer<trtc_publish_target_t> _buildPublishTarget(TRTCPublishTarget t) {
    final p = calloc<trtc_publish_target_t>();
    p.ref.mode = t.mode.value();

    final urls = t.cdnUrlList;
    if (urls.isNotEmpty) {
      final arr = calloc<trtc_publish_cdn_url_t>(urls.length);
      for (var i = 0; i < urls.length; i++) {
        arr[i].rtmp_url = _toChar(urls[i].rtmpUrl);
        arr[i].is_internal_line = urls[i].isInternalLine ? 1 : 0;
      }
      p.ref.cdn_url_list = arr;
      p.ref.cdn_url_list_size = urls.length;
    } else {
      p.ref.cdn_url_list = ffi.nullptr;
      p.ref.cdn_url_list_size = 0;
    }

    final identity = t.mixStreamIdentity;
    if (identity.userId.isNotEmpty ||
        identity.strRoomId.isNotEmpty ||
        identity.intRoomId != 0) {
      final user = calloc<trtc_user_t>();
      user.ref.user_id = _toChar(identity.userId);
      user.ref.int_room_id = identity.intRoomId;
      user.ref.str_room_id = _toChar(identity.strRoomId);
      p.ref.mix_stream_identity = user;
    } else {
      p.ref.mix_stream_identity = ffi.nullptr;
    }
    return p;
  }

  void _freePublishTarget(ffi.Pointer<trtc_publish_target_t> p) {
    if (p.ref.cdn_url_list != ffi.nullptr) {
      for (var i = 0; i < p.ref.cdn_url_list_size; i++) {
        _freeChar(p.ref.cdn_url_list[i].rtmp_url);
      }
      calloc.free(p.ref.cdn_url_list);
    }
    if (p.ref.mix_stream_identity != ffi.nullptr) {
      _freeChar(p.ref.mix_stream_identity.ref.user_id);
      _freeChar(p.ref.mix_stream_identity.ref.str_room_id);
      calloc.free(p.ref.mix_stream_identity);
    }
    calloc.free(p);
  }

  ffi.Pointer<trtc_stream_encoder_param_t> _buildStreamEncoderParam(
      TRTCStreamEncoderParam e) {
    final p = calloc<trtc_stream_encoder_param_t>();
    p.ref.video_encoded_width = e.videoEncodedWidth;
    p.ref.video_encoded_height = e.videoEncodedHeight;
    p.ref.video_encoded_fps = e.videoEncodedFPS;
    p.ref.video_encoded_gop = e.videoEncodedGOP;
    p.ref.video_encoded_kbps = e.videoEncodedKbps;
    p.ref.audio_encoded_sample_rate = e.audioEncodedSampleRate;
    p.ref.audio_encoded_channel_num = e.audioEncodedChannelNum;
    p.ref.audio_encoded_kbps = e.audioEncodedKbps;
    p.ref.audio_encoded_codec_type = e.audioEncodedCodecType;
    p.ref.video_encoded_codec_type = e.videoEncodedCodecType;
    p.ref.video_sei_params = _toChar(e.videoSeiParams);
    return p;
  }

  void _freeStreamEncoderParam(ffi.Pointer<trtc_stream_encoder_param_t> p) {
    _freeChar(p.ref.video_sei_params);
    calloc.free(p);
  }

  ffi.Pointer<trtc_stream_mixing_config_t> _buildStreamMixingConfig(
      TRTCStreamMixingConfig c) {
    final p = calloc<trtc_stream_mixing_config_t>();
    p.ref.background_color = c.backgroundColor;
    p.ref.background_image = _urlBytesToChar(c.backgroundImage);

    final layouts = c.videoLayoutList;
    if (layouts.isNotEmpty) {
      final arr = calloc<trtc_video_layout_t>(layouts.length);
      for (var i = 0; i < layouts.length; i++) {
        _fillVideoLayout(arr[i], layouts[i]);
      }
      p.ref.video_layout_list = arr;
      p.ref.video_layout_list_size = layouts.length;
    } else {
      p.ref.video_layout_list = ffi.nullptr;
      p.ref.video_layout_list_size = 0;
    }

    final audioUsers = c.audioMixUserList;
    if (audioUsers.isNotEmpty) {
      final arr = calloc<trtc_user_t>(audioUsers.length);
      for (var i = 0; i < audioUsers.length; i++) {
        _fillUser(arr[i], audioUsers[i]);
      }
      p.ref.audio_mix_user_list = arr;
      p.ref.audio_mix_user_list_size = audioUsers.length;
    } else {
      p.ref.audio_mix_user_list = ffi.nullptr;
      p.ref.audio_mix_user_list_size = 0;
    }

    final watermarks = c.watermarkList;
    if (watermarks.isNotEmpty) {
      final arr = calloc<trtc_watermark_t>(watermarks.length);
      for (var i = 0; i < watermarks.length; i++) {
        _fillWatermark(arr[i], watermarks[i]);
      }
      p.ref.watermark_list = arr;
      p.ref.watermark_list_size = watermarks.length;
    } else {
      p.ref.watermark_list = ffi.nullptr;
      p.ref.watermark_list_size = 0;
    }
    return p;
  }

  void _fillUser(trtc_user_t slot, TRTCUser u) {
    slot.user_id = _toChar(u.userId);
    slot.int_room_id = u.intRoomId;
    slot.str_room_id = _toChar(u.strRoomId);
  }

  void _fillVideoLayout(trtc_video_layout_t slot, TRTCVideoLayout l) {
    slot.rect.left = l.rect.left;
    slot.rect.top = l.rect.top;
    slot.rect.right = l.rect.right;
    slot.rect.bottom = l.rect.bottom;
    slot.z_order = l.zOrder;
    slot.fill_mode = l.fillMode.value();
    slot.background_color = l.backgroundColor;
    slot.place_holder_image = _urlBytesToChar(l.placeHolderImage);
    slot.fixed_video_stream_type = l.fixedVideoStreamType.value();
    final f = l.fixedVideoUser;
    if (f.userId.isNotEmpty || f.strRoomId.isNotEmpty || f.intRoomId != 0) {
      final user = calloc<trtc_user_t>();
      user.ref.user_id = _toChar(f.userId);
      user.ref.int_room_id = f.intRoomId;
      user.ref.str_room_id = _toChar(f.strRoomId);
      slot.fixed_video_user = user;
    } else {
      slot.fixed_video_user = ffi.nullptr;
    }
  }

  void _fillWatermark(trtc_watermark_t slot, TRTCWatermark w) {
    slot.watermark_url = _toChar(w.watermarkUrl);
    slot.rect.left = w.rect.left;
    slot.rect.top = w.rect.top;
    slot.rect.right = w.rect.right;
    slot.rect.bottom = w.rect.bottom;
    slot.z_order = w.zOrder;
  }

  void _freeStreamMixingConfig(ffi.Pointer<trtc_stream_mixing_config_t> p) {
    _freeChar(p.ref.background_image);
    if (p.ref.video_layout_list != ffi.nullptr) {
      for (var i = 0; i < p.ref.video_layout_list_size; i++) {
        final slot = p.ref.video_layout_list[i];
        _freeChar(slot.place_holder_image);
        if (slot.fixed_video_user != ffi.nullptr) {
          _freeChar(slot.fixed_video_user.ref.user_id);
          _freeChar(slot.fixed_video_user.ref.str_room_id);
          calloc.free(slot.fixed_video_user);
        }
      }
      calloc.free(p.ref.video_layout_list);
    }
    if (p.ref.audio_mix_user_list != ffi.nullptr) {
      for (var i = 0; i < p.ref.audio_mix_user_list_size; i++) {
        final slot = p.ref.audio_mix_user_list[i];
        _freeChar(slot.user_id);
        _freeChar(slot.str_room_id);
      }
      calloc.free(p.ref.audio_mix_user_list);
    }
    if (p.ref.watermark_list != ffi.nullptr) {
      for (var i = 0; i < p.ref.watermark_list_size; i++) {
        _freeChar(p.ref.watermark_list[i].watermark_url);
      }
      calloc.free(p.ref.watermark_list);
    }
    calloc.free(p);
  }
}
