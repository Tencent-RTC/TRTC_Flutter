import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_cloud_native.dart';
import 'package:tencent_rtc_sdk/src/api/ai_transcriber_manager.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_listener.dart';
import 'package:tencent_rtc_sdk/src/api/tx_audio_effect_manager.dart';
import 'package:tencent_rtc_sdk/src/api/tx_device_manager.dart';
import 'package:tencent_rtc_sdk/src/impl/trtc/trtc_cloud_video_view_impl.dart';
import 'package:tencent_rtc_sdk/src/impl/trtc/trtc_image_encoder.dart';
import 'trtc_cloud_listener_parse.dart';
import 'package:tencent_rtc_sdk/src/impl/manager/tx_ai_transcriber_manager_impl.dart';
import 'package:tencent_rtc_sdk/src/impl/manager/tx_audio_effect_manager_impl.dart';
import 'package:tencent_rtc_sdk/src/impl/manager/tx_device_manager_impl.dart';

const int _nativeErrInvalidParameter = -2;

class TRTCCloudImpl implements TRTCCloud {
  TRTCCloudImpl._(this._native, {bool isSubCloud = false})
      : _isSubCloud = isSubCloud;

  final _tag = 'TRTCCloudImpl';

  final TRTCCloudNative _native;
  final bool _isSubCloud;

  final Set<TRTCCloudImpl> _subClouds = <TRTCCloudImpl>{};
  bool _disposed = false;

  int get nativeTrtcCloud => _native.handleAddress;

  static TRTCCloudImpl? _trtcCloud;

  static void TRTCLog(String tag, String body,
      {int level = TRTCCloudNative.logLevelInfo}) {
    TRTCCloudNative.writeLog(level, "tencent_rtc_sdk", tag, body);
  }

  final Set<TRTCCloudListener> _listeners = LinkedHashSet<TRTCCloudListener>();

  static const MethodChannel _mainMethodChannel =
      MethodChannel('trtc_flutter_sdk/main_method_channel');

  static bool get _isOhos => Platform.operatingSystem == 'ohos';

  static bool? _useTextureRender;

  static final TRTCLogParams _logParams = TRTCLogParams();

  static bool get useTextureRender => _useTextureRender ?? true;

  static bool _isMethodChannelHandlerRegistered = false;
  
  void _ensureTextureRenderQueried() {
    if (_useTextureRender != null) return;
    if (Platform.isWindows || Platform.isMacOS) {
      _useTextureRender = true;
      return;
    }
    if (_isOhos) {
      _useTextureRender = false;
      return;
    }
    final String result =
        _native.callExperimentalApi('{"api": "getFlutterVideoRenderType"}');
    _useTextureRender = result.trim() == '1';
  }

  late final TRTCCloudListenerParse _listenerParse =
      TRTCCloudListenerParse(nativeTrtcCloud, _listeners);

  bool _callbacksRegistered = false;
  TXDeviceManagerImpl? _deviceManager;
  TXAudioEffectManagerImpl? _audioEffectManager;
  TXAITranscriberManagerImpl? _aiTranscriberManager;
  TRTCVideoStreamType? _screenCaptureStreamType;

  static void _registerMethodChannelHandler() {
    if (_isMethodChannelHandlerRegistered) return;
    _isMethodChannelHandlerRegistered = true;
    try {
      _mainMethodChannel.setMethodCallHandler((MethodCall call) async {
        if (call.method == 'onDetachedFromEngine') {
          destroySharedInstance();
          return true;
        }
        return null;
      });
    } catch (error) {
      TRTCLog(
        'TRTCCloudImpl',
        'register method channel handler fail: $error',
        level: TRTCCloudNative.logLevelWarning,
      );
    }
  }

  static Future<TRTCCloudImpl> sharedInstance() async {
    _registerMethodChannelHandler();
    if (_trtcCloud == null) {
      _trtcCloud = TRTCCloudImpl._(TRTCCloudNative.createMainInstance());
      // One-shot diagnostic: warn if the loaded native library is missing
      // any bound symbol (binary/SDK version mismatch).
      TRTCCloudNative.logMissingNativeSymbols();
    }
    _trtcCloud!._ensureTextureRenderQueried();
    return _trtcCloud!;
  }

  static void destroySharedInstance() {
    final instance = _trtcCloud;
    if (instance == null || instance._disposed) return;
    if (Platform.isAndroid || Platform.isIOS) {
      _mainMethodChannel.invokeMethod<int>(
        'trtcPlugin.enableVideoProcessByNative',
        {'enable': false},
      ).catchError((Object error) {
        TRTCLog('TRTCCloudImpl', 'disable custom beauty failed: $error');
        return null;
      });
    }
    instance._disposed = true;
    try {
      instance._destroyAllSubClouds();
      instance._disposeResources();
      instance._native.exitRoom();
      instance._native.destroyInstance();
    } catch (error) {
      TRTCLog(
        'TRTCCloudImpl',
        'destroySharedInstance fail: $error',
        level: TRTCCloudNative.logLevelError,
      );
    } finally {
      _trtcCloud = null;
      _useTextureRender = null;
    }
  }

  @override
  TRTCCloud? createSubCloud() {
    if (_disposed) {
      TRTCLog(_tag, 'createSubCloud fail: instance is disposed', level: TRTCCloudNative.logLevelWarning);
      return null;
    }
    if (_isSubCloud) {
      TRTCLog(_tag, 'createSubCloud fail: sub cloud cannot create sub cloud',
          level: TRTCCloudNative.logLevelWarning);
      return null;
    }
    final nativeSubCloud = _native.createSubCloud();
    if (nativeSubCloud == null) {
      TRTCLog(_tag, 'createSubCloud fail: native creation failed', level: TRTCCloudNative.logLevelWarning);
      return null;
    }
    final subCloud = TRTCCloudImpl._(nativeSubCloud, isSubCloud: true);
    _subClouds.add(subCloud);
    return subCloud;
  }

  @override
  void destroySubCloud(TRTCCloud subCloud) {
    if (_disposed || subCloud is! TRTCCloudImpl) return;
    _destroySubCloud(subCloud);
  }

  void _destroySubCloud(TRTCCloudImpl subCloud) {
    if (!_subClouds.contains(subCloud) || subCloud._disposed) return;
    try {
      subCloud._disposed = true;
      subCloud._disposeResources();
      subCloud._native.exitRoom();
      _native.destroySubCloud(subCloud._native);
    } catch (error) {
      TRTCLog(
        _tag,
        'destroySubCloud fail: $error',
        level: TRTCCloudNative.logLevelError,
      );
    } finally {
      _subClouds.remove(subCloud);
    }
  }

  void _destroyAllSubClouds() {
    final subClouds = List<TRTCCloudImpl>.of(_subClouds);
    for (final subCloud in subClouds) {
      _destroySubCloud(subCloud);
    }
  }

  void _disposeResources() {
    try {
      _disposeCallbacks();
      _deviceManager?.dispose();
      _deviceManager = null;
      _audioEffectManager?.dispose();
      _audioEffectManager = null;
      _aiTranscriberManager?.dispose();
      _aiTranscriberManager = null;
    } catch (error) {
      TRTCLog(
        _tag,
        'disposeResources fail: $error',
        level: TRTCCloudNative.logLevelError,
      );
    }
  }

  @override
  Future<void> enterRoom(TRTCParams param, TRTCAppScene scene) async {
    _native.callExperimentalApi(
        '{"api": "setFramework", "params": {"framework": 7, "language": 9}}');
    _native.enterRoom(param, scene);
  }

  @override
  void exitRoom() {
    _native.exitRoom();
  }

  @override
  void switchRole(TRTCRoleType role) {
    _native.switchRole(role);
  }

  @override
  void switchRoom(TRTCSwitchRoomConfig config) {
    _native.switchRoom(config);
  }

  @override
  void connectOtherRoom(String jsonParams) {
    _native.connectOtherRoom(jsonParams);
  }

  @override
  void disconnectOtherRoom() {
    _native.disconnectOtherRoom();
  }

  @override
  void setDefaultStreamRecvMode(bool autoRecvAudio, bool autoRecvVideo) {
    _native.setDefaultStreamRecvMode(autoRecvAudio, autoRecvVideo);
  }

  @override
  void startPublishMediaStream(TRTCPublishTarget target,
      TRTCStreamEncoderParam params, TRTCStreamMixingConfig config) {
    _native.startPublishMediaStream(target, params, config);
  }

  @override
  void updatePublishMediaStream(String taskId, TRTCPublishTarget target,
      TRTCStreamEncoderParam params, TRTCStreamMixingConfig config) {
    _native.updatePublishMediaStream(taskId, target, params, config);
  }

  @override
  void stopPublishMediaStream(String taskId) {
    _native.stopPublishMediaStream(taskId);
  }

  @override
  void startLocalAudio(TRTCAudioQuality quality) {
    _native.startLocalAudio(quality);
  }

  @override
  void stopLocalAudio() {
    _native.stopLocalAudio();
  }

  @override
  void muteLocalAudio(bool mute) {
    _native.muteLocalAudio(mute);
  }

  @override
  void muteRemoteAudio(String userId, bool mute) {
    _native.muteRemoteAudio(userId, mute);
  }

  @override
  void muteAllRemoteAudio(bool mute) {
    _native.muteAllRemoteAudio(mute);
  }

  @override
  void setRemoteAudioVolume(String userId, int volume) {
    _native.setRemoteAudioVolume(userId, volume);
  }

  @override
  void setAudioCaptureVolume(int volume) {
    _native.setAudioCaptureVolume(volume);
  }

  @override
  int getAudioCaptureVolume() {
    return _native.getAudioCaptureVolume();
  }

  @override
  void setAudioPlayoutVolume(int volume) {
    _native.setAudioPlayoutVolume(volume);
  }

  @override
  int getAudioPlayoutVolume() {
    return _native.getAudioPlayoutVolume();
  }

  @override
  int startLocalRecording(TRTCLocalRecordingParams params) {
    return _native.startLocalRecording(params);
  }

  @override
  void stopLocalRecording() {
    _native.stopLocalRecording();
  }

  @override
  void startLocalPreview(bool frontCamera, int? viewId) {
    TRTCLog(
        _tag, "startLocalPreview frontCamera: $frontCamera viewId: $viewId");
    if (viewId != null && !TRTCCloudVideoViewState.containsViewId(viewId)) {
      TRTCLog(_tag, "startLocalPreview fail, viewId does not exist");
      return;
    }
    if (!useTextureRender) {
      _native.startLocalPreview(frontCamera, viewId ?? 0);
      return;
    }
    _native.startLocalPreview(frontCamera, 0);
    bindVideoStream(viewId ?? -1);
  }

  @override
  void updateLocalView(int? viewId) {
    TRTCLog(_tag, "updateLocalView: $viewId");
    if (viewId != null && !TRTCCloudVideoViewState.containsViewId(viewId)) {
      TRTCLog(_tag, "updateLocalView fail, viewId does not exist");
      return;
    }
    if (!useTextureRender) {
      _native.updateLocalView(viewId ?? 0);
      return;
    }
    if (viewId != null && TRTCCloudVideoViewState.containsViewId(viewId)) {
      bindVideoStream(viewId);
    } else {
      unbindVideoStream();
    }
  }

  @override
  void stopLocalPreview() {
    if (useTextureRender) unbindVideoStream();
    _native.stopLocalPreview();
  }

  @override
  void startRemoteView(
      String userId, TRTCVideoStreamType streamType, int? viewId) {
    TRTCLog(_tag,
        "startRemoteView userId: $userId streamType: $streamType viewId: $viewId");
    if (viewId != null && !TRTCCloudVideoViewState.containsViewId(viewId)) {
      TRTCLog(_tag, "startRemoteView fail, viewId does not exist");
      return;
    }
    if (!useTextureRender) {
      _native.startRemoteView(userId, streamType.value(), viewId ?? 0);
      return;
    }
    _native.startRemoteView(userId, streamType.value(), 0);
    bindVideoStream(viewId ?? -1, userId: userId, streamType: streamType);
  }

  @override
  void updateRemoteView(
      String userId, TRTCVideoStreamType streamType, int? viewId) {
    TRTCLog(_tag, "updateRemoteView: $userId $streamType $viewId");
    if (viewId != null && !TRTCCloudVideoViewState.containsViewId(viewId)) {
      TRTCLog(_tag, "updateRemoteView fail, viewId does not exist");
      return;
    }
    if (!useTextureRender) {
      _native.updateRemoteView(userId, streamType.value(), viewId ?? 0);
      return;
    }
    if (viewId != null && TRTCCloudVideoViewState.containsViewId(viewId)) {
      bindVideoStream(viewId, userId: userId, streamType: streamType);
    } else {
      unbindVideoStream(userId: userId, streamType: streamType);
    }
  }

  @override
  void stopRemoteView(String userId, TRTCVideoStreamType streamType) {
    if (useTextureRender) {
      unbindVideoStream(userId: userId, streamType: streamType);
    }
    _native.stopRemoteView(userId, streamType.value());
  }

  @override
  void muteRemoteVideoStream(
      String userId, TRTCVideoStreamType streamType, bool mute) {
    _native.muteRemoteVideoStream(userId, streamType.value(), mute);
  }

  @override
  void setLocalRenderParams(TRTCRenderParams params) {
    _setRenderFillMode(params.fillMode);
    _native.setLocalRenderParams(
        rotation: params.rotation.value(),
        fillMode: params.fillMode.value(),
        mirrorType: params.mirrorType.value());
  }

  @override
  void setRemoteRenderParams(
      String userId, TRTCVideoStreamType streamType, TRTCRenderParams params) {
    _setRenderFillMode(params.fillMode, userId: userId, streamType: streamType);
    _native.setRemoteRenderParams(userId, streamType.value(),
        rotation: params.rotation.value(),
        fillMode: params.fillMode.value(),
        mirrorType: params.mirrorType.value());
  }

  @override
  void setVideoMuteImage(String imagePath, int fps) {
    final file = File(imagePath);
    if (!file.existsSync()) {
      _notifyError(_nativeErrInvalidParameter,
          'setVideoMuteImage: image file not found: $imagePath');
      return;
    }
    final decoded = img.decodeImage(file.readAsBytesSync());
    if (decoded == null) {
      _notifyError(_nativeErrInvalidParameter,
          'setVideoMuteImage: failed to decode image: $imagePath');
      return;
    }
    final bgra = decoded.getBytes(order: img.ChannelOrder.bgra);
    _native.setVideoMuteImage(bgra, decoded.width, decoded.height, fps);
  }

  @override
  void snapshotVideo(String userId, TRTCVideoStreamType streamType,
      TRTCSnapshotSourceType sourceType,
      {String? path}) {
    if (useTextureRender && sourceType == TRTCSnapshotSourceType.view) {
      () async {
        final result = await TRTCImageEncoder.instance.snapshotTextureView(
          trtcCloud: nativeTrtcCloud,
          userId: userId,
          streamType: streamType,
          path: path,
        );
        if (result.errCode != TRTCSnapshotErrorCode.success) {
          TRTCLog(_tag,
              'snapshotVideo fail, userId: $userId error: ${result.errMsg}');
        }
        _listenerParse.emitSnapshotComplete(
            userId, result.path, result.errCode, result.errMsg);
      }();
      return;
    }
    final ret = _native.snapshotVideo(userId, streamType, sourceType);
    if (ret != 0) {
      TRTCLog(_tag,
          'snapshotVideo fail, userId: $userId streamType: $streamType ret: $ret');
      Future.microtask(() => _listenerParse.emitSnapshotComplete(
            userId,
            '',
            TRTCSnapshotErrorCode.invalidParameter,
            'snapshotVideo failed with native code $ret',
          ));
      return;
    }
    TRTCImageEncoder.instance.addSnapshotRequest(
      nativeTrtcCloud,
      userId: userId,
      streamType: streamType,
      path: path,
    );
  }

  @override
  void setWatermark(String imagePath, TRTCVideoStreamType streamType,
      double x,
      double y, double width) {
    _native.setWatermark(imagePath, streamType, x, y, width);
  }

  @override
  void startScreenCapture(int? viewId, TRTCVideoStreamType streamType,
      TRTCVideoEncParam encParam) {
    TRTCLog(_tag,
        "startScreenCapture: viewId:$viewId, streamType:$streamType, encParam:$encParam");
    int? effectiveViewId = viewId;
    if (effectiveViewId != null &&
        effectiveViewId != 0 &&
        !TRTCCloudVideoViewState.containsViewId(effectiveViewId)) {
      TRTCLog(_tag,
          "startScreenCapture WARNING: viewId=$effectiveViewId is invalid, fallback to no local preview",
          level: TRTCCloudNative.logLevelWarning);
      effectiveViewId = null;
    }
    if (!useTextureRender) {
      _native.startScreenCapture(
          effectiveViewId ?? 0, streamType.value(), encParam);
      return;
    }
    _screenCaptureStreamType = streamType;
    _native.startScreenCapture(0, streamType.value(), encParam);
    bindVideoStream(effectiveViewId ?? -1, streamType: streamType);
  }

  @override
  void startScreenCaptureByReplaykit(TRTCVideoStreamType streamType,
      TRTCVideoEncParam encParam, String? appGroup) {
    if (!Platform.isIOS) {
      TRTCLog(_tag,
          "startScreenCaptureByReplaykit is not currently supported on this platform");
      return;
    }
    _mainMethodChannel.invokeMethod('trtc.startScreenCaptureByReplaykit', {
      'streamType': streamType.value(),
      'encParam': {
        'videoResolution': encParam.videoResolution.value(),
        'videoResolutionMode': encParam.videoResolutionMode.value(),
        'videoFps': encParam.videoFps,
        'videoBitrate': encParam.videoBitrate,
        'minVideoBitrate': encParam.minVideoBitrate,
        'enableAdjustRes': encParam.enableAdjustRes,
      },
      'appGroup': appGroup ?? "",
    }).catchError((Object e) {
      TRTCLog(_tag, "startScreenCaptureByReplaykit fail, error: $e");
    });
  }

  @override
  void stopScreenCapture() {
    _native.stopScreenCapture();
    if (useTextureRender && _screenCaptureStreamType != null) {
      final streamType = _screenCaptureStreamType!;
      _screenCaptureStreamType = null;
      unbindVideoStream(streamType: streamType);
    }
  }

  @override
  void pauseScreenCapture() {
    _native.pauseScreenCapture();
  }

  @override
  void resumeScreenCapture() {
    _native.resumeScreenCapture();
  }

  @override
  void setGravitySensorAdaptiveMode(TRTCGSensorMode mode) {
    _native.setGravitySensorAdaptiveMode(mode);
  }

  @override
  TRTCScreenCaptureSourceList? getScreenCaptureSources(
      TRTCSize thumbnail, TRTCSize icon) {
    return _native.getScreenCaptureSources(thumbnail, icon);
  }

  @override
  void selectScreenCaptureTarget(TRTCScreenCaptureSourceInfo source,
      TRTCRect rect, TRTCScreenCaptureProperty property) {
    _native.selectScreenCaptureTarget(source, rect, property);
  }

  @override
  void addExcludedShareWindow(int windowID) {
    _native.addExcludedShareWindow(windowID);
  }

  @override
  void removeExcludedShareWindow(int windowID) {
    _native.removeExcludedShareWindow(windowID);
  }

  @override
  void removeAllExcludedShareWindow() {
    _native.removeAllExcludedShareWindow();
  }

  @override
  void addIncludedShareWindow(int windowID) {
    _native.addIncludedShareWindow(windowID);
  }

  @override
  void removeIncludedShareWindow(int windowID) {
    _native.removeIncludedShareWindow(windowID);
  }

  @override
  void removeAllIncludedShareWindow() {
    _native.removeAllIncludedShareWindow();
  }

  @override
  int setAudioFrameCallback(TRTCAudioFrameCallback? callback) {
    return _native.setAudioFrameCallback(callback);
  }

  @override
  void muteLocalVideo(TRTCVideoStreamType streamType, bool mute) {
    _native.muteLocalVideo(streamType, mute);
  }

  @override
  void muteAllRemoteVideoStreams(bool mute) {
    _native.muteAllRemoteVideoStreams(mute);
  }

  @override
  void stopAllRemoteView() {
    _native.stopAllRemoteView();
  }

  @override
  void setVideoEncoderParam(TRTCVideoEncParam param) {
    _native.setVideoEncoderParam(param);
  }

  @override
  void setVideoEncoderMirror(bool enable) {
    _native.setVideoEncoderMirror(enable);
  }

  @override
  void setNetworkQosParam(TRTCNetworkQosParam param) {
    _native.setNetworkQosParam(param);
  }

  @override
  int enableSmallVideoStream(bool enable, TRTCVideoEncParam param) {
    return _native.enableSmallVideoStream(enable, param);
  }

  @override
  void setRemoteVideoStreamType(
      String userId, TRTCVideoStreamType streamType) {
    _native.setRemoteVideoStreamType(userId, streamType);
  }

  @override
  void setSubStreamEncoderParam(TRTCVideoEncParam param) {
    _native.setSubStreamEncoderParam(param);
  }

  @override
  void enableAudioVolumeEvaluation(
      bool enable, TRTCAudioVolumeEvaluateParams params) {
    _native.enableAudioVolumeEvaluation(enable, params);
  }

  @override
  void setBeautyStyle(TRTCBeautyStyle style, int beautyLevel,
          int whitenessLevel, int ruddinessLevel) =>
      _native.setBeautyStyle(style, beautyLevel, whitenessLevel, ruddinessLevel);

  @override
  void startSystemAudioLoopback({String? deviceName}) {
    _native.startSystemAudioLoopback(deviceName: deviceName);
  }

  @override
  void stopSystemAudioLoopback() {
    _native.stopSystemAudioLoopback();
  }

  @override
  void setSystemAudioLoopbackVolume(int volume) {
    _native.setSystemAudioLoopbackVolume(volume);
  }

  @override
  void enableCustomAudioCapture(bool enable) {
    _native.enableCustomAudioCapture(enable);
  }

  @override
  void sendCustomAudioData(TRTCAudioFrame frame) =>
      _native.sendCustomAudioData(frame);

  @override
  bool sendCustomCmdMsg(int cmdId, String data, bool reliable, bool ordered) =>
      _native.sendCustomCmdMsg(cmdId, data, reliable, ordered);

  @override
  bool sendSEIMsg(String data, int repeatCount) =>
      _native.sendSEIMsg(data, repeatCount);

  @override
  int startSpeedTest(TRTCSpeedTestParams params) {
    return _native.startSpeedTest(params);
  }

  @override
  void stopSpeedTest() {
    _native.stopSpeedTest();
  }

  void bindVideoStream(int viewId,
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    if (!useTextureRender || !TRTCCloudVideoViewState.containsViewId(viewId)) return;
    final cloudHandle = nativeTrtcCloud;
    _mainMethodChannel.invokeMethod<bool>('trtcPlugin.bindVideoStream', {
      'trtcCloud': cloudHandle,
      'userId': userId,
      'streamType': streamType.value(),
      'textureId': viewId,
    }).then((result) {
      if (result == true) {
        TRTCImageEncoder.instance.bindView(cloudHandle, viewId,
            userId: userId, streamType: streamType);
        return;
      }
      TRTCImageEncoder.instance.removeView(cloudHandle, viewId,
          userId: userId, streamType: streamType);
      TRTCLog(
        _tag,
        'bindVideoStream fail, viewId: $viewId',
        level: TRTCCloudNative.logLevelError,
      );
    }).catchError((Object e) {
      TRTCImageEncoder.instance.removeView(cloudHandle, viewId,
          userId: userId, streamType: streamType);
      TRTCLog(_tag, "bindVideoStream fail, viewId: $viewId error: $e");
    });
  }

  void unbindVideoStream(
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    if (!useTextureRender) return;
    TRTCImageEncoder.instance
        .unbindView(nativeTrtcCloud,
        userId: userId, streamType: streamType);
    _mainMethodChannel.invokeMethod('trtcPlugin.unbindVideoStream', {
      'trtcCloud': nativeTrtcCloud,
      'userId': userId,
      'streamType': streamType.value(),
    }).catchError((Object e) {
      TRTCLog(_tag, "unbindVideoStream fail, userId: $userId error: $e");
    });
  }

  void _setRenderFillMode(TRTCVideoFillMode fillMode,
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    if (!useTextureRender) return;
    _mainMethodChannel.invokeMethod('trtcPlugin.setFillMode', {
      'trtcCloud': nativeTrtcCloud,
      'userId': userId,
      'streamType': streamType.value(),
      'fillMode': fillMode.value(),
    }).catchError((Object _) => null);
  }

  @override
  TXDeviceManager getDeviceManager() {
    _deviceManager ??= TXDeviceManagerImpl(
        nativeTrtcCloud, _native.getDeviceManagerHandle());
    return _deviceManager!;
  }

  @override
  TXAudioEffectManager getAudioEffectManager() {
    _audioEffectManager ??=
        TXAudioEffectManagerImpl.create(_native.getAudioEffectManagerHandle());
    return _audioEffectManager!;
  }

  @override
  AITranscriberManager getAITranscriberManager() {
    _aiTranscriberManager ??= TXAITranscriberManagerImpl.create(
        _native.getAITranscriberManagerHandle());
    return _aiTranscriberManager!;
  }

  @override
  String getSDKVersion() {
    return _native.getSDKVersion();
  }

  void _applyLogParams() {
    _native.setLogParams(
      level: _logParams.level,
      consoleEnabled: _logParams.consoleEnabled,
      compressEnabled: _logParams.compressEnabled,
      path: _logParams.filePath,
    );
  }

  @override
  void setConsoleEnabled(bool enabled) {
    _logParams.consoleEnabled = enabled;
    _applyLogParams();
  }

  @override
  void setLogCompressEnabled(bool enabled) {
    _logParams.compressEnabled = enabled;
    _applyLogParams();
  }

  @override
  void setLogDirPath(String path) {
    _logParams.filePath = path;
    _applyLogParams();
  }

  @override
  void setLogLevel(TRTCLogLevel level) {
    _logParams.level = level;
    _applyLogParams();
  }

  @override
  void setLogCallback(TRTCLogCallback? callback) {
    _native.setLogCallback(callback);
  }

  @override
  void showDebugView(int showType) {
    _native.showDebugView(showType);
  }

  @override
  String callExperimentalAPI(String jsonStr) {
    dynamic request;
    try {
      request = jsonDecode(jsonStr);
    } on FormatException {
      return _native.callExperimentalApi(jsonStr);
    }
    if (request is! Map<String, dynamic> ||
        request['api'] != 'enableVideoProcessByNative') {
      return _native.callExperimentalApi(jsonStr);
    }
    if (!Platform.isAndroid && !Platform.isIOS) {
      return _native.callExperimentalApi(jsonStr);
    }
    final params = request['params'];
    if (params is! Map<String, dynamic> || params['enable'] is! bool) {
      return jsonEncode({'code': -2, 'message': 'params.enable must be a bool'});
    }
    _mainMethodChannel.invokeMethod<int>(
      'trtcPlugin.enableVideoProcessByNative',
      {'enable': params['enable'] as bool},
    ).catchError((Object error) {
      TRTCLog(_tag, 'enableVideoProcessByNative failed: $error');
      return null;
    });
    return 'success';
  }

  @override
  void registerListener(TRTCCloudListener listener) {
    // Set.add 幂等：同一实例重复注册不会累计（与 Android/iOS 行为一致）
    _listeners.add(listener);
    _ensureCallbacksRegistered();
  }

  @override
  void unRegisterListener(TRTCCloudListener listener) =>
      _listeners.remove(listener);

  void _notifyError(int errCode, String errMsg) {
    // 快照迭代：允许回调中反注册自身
    for (final l in Set<TRTCCloudListener>.from(_listeners)) {
      l.onError?.call(errCode, errMsg);
    }
  }

  void _disposeCallbacks() {
    if (_callbacksRegistered) {
      _native.unRegisterObserver();
      _callbacksRegistered = false;
    }
    _listeners.clear();
    TRTCImageEncoder.instance.clearInstance(nativeTrtcCloud);
  }

  void _ensureCallbacksRegistered() {
    if (_callbacksRegistered) return;
    _callbacksRegistered = true;
    _native.registerObserver(_listenerParse.handleEvent);
  }
}
