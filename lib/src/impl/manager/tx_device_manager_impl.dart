import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/manager/tx_device_manager_native.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer_ffi.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_cloud_native.dart';
import 'package:tencent_rtc_sdk/src/api/tx_device_manager.dart';

class TXDeviceManagerImpl implements TXDeviceManager {
  TXDeviceManagerImpl(
      this._trtcCloudHandle, ffi.Pointer<ffi.Void> deviceManagerHandle)
      : _native = TXDeviceManagerNative.create(deviceManagerHandle);

  final TXDeviceManagerNative _native;
  
  final int _trtcCloudHandle;

  static const String _logTag = 'TXDeviceManagerImpl';

  static const String _defaultCameraTestUserId = 'trtcDeviceCameraTest';

  void dispose() => _native.dispose();

  @override
  bool isFrontCamera() => _native.isFrontCamera();

  @override
  int switchCamera(bool frontCamera) => _native.switchCamera(frontCamera);

  @override
  double getCameraZoomMaxRatio() => _native.getCameraZoomMaxRatio();

  @override
  int setCameraZoomRatio(double ratio) => _native.setCameraZoomRatio(ratio);

  @override
  bool isAutoFocusEnabled() => _native.isAutoFocusEnabled();

  @override
  int enableCameraAutoFocus(bool enabled) =>
      _native.enableCameraAutoFocus(enabled);

  @override
  int setCameraFocusPosition(double x, double y) =>
      _native.setCameraFocusPosition(x, y);

  @override
  int enableCameraTorch(bool enabled) => _native.enableCameraTorch(enabled);

  @override
  int setAudioRoute(TXAudioRoute route) => _native.setAudioRoute(route);

  @override
  List<TXDeviceInfo> getDevicesList(TXMediaDeviceType type) =>
      _native.getDevicesList(type);

  @override
  int setCurrentDevice(TXMediaDeviceType type, String deviceId) =>
      _native.setCurrentDevice(type, deviceId);

  @override
  TXDeviceInfo getCurrentDevice(TXMediaDeviceType type) =>
      _native.getCurrentDevice(type);

  @override
  int setCurrentDeviceVolume(TXMediaDeviceType type, int volume) =>
      _native.setCurrentDeviceVolume(type, volume);

  @override
  int getCurrentDeviceVolume(TXMediaDeviceType type) =>
      _native.getCurrentDeviceVolume(type);

  @override
  int setCurrentDeviceMute(TXMediaDeviceType type, bool mute) =>
      _native.setCurrentDeviceMute(type, mute);

  @override
  bool getCurrentDeviceMute(TXMediaDeviceType type) =>
      _native.getCurrentDeviceMute(type);

  @override
  int enableFollowingDefaultAudioDevice(TXMediaDeviceType type, bool enable) =>
      _native.enableFollowingDefaultAudioDevice(type, enable);

  @override
  int startCameraDeviceTest(int viewId) {
    final userId = _defaultCameraTestUserId.toNativeUtf8().cast<ffi.Char>();
    try {
      final result = TRTCObserverFFIBindings.instance.bindVideoStream(
          ffi.Pointer<ffi.Void>.fromAddress(_trtcCloudHandle), userId, 0, viewId);
      if (result == 0) {
        TRTCCloudNative.writeLog(TRTCCloudNative.logLevelError, 'tencent_rtc_sdk', _logTag,
            'startCameraDeviceTest fail, viewId: $viewId');
        return -1;
      }
      return 0;
    } finally {
      calloc.free(userId);
    }
  }

  @override
  void stopCameraDeviceTest() {
    final userId = _defaultCameraTestUserId.toNativeUtf8().cast<ffi.Char>();
    try {
      TRTCObserverFFIBindings.instance.unbindVideoStream(
          ffi.Pointer<ffi.Void>.fromAddress(_trtcCloudHandle), userId, 0);
    } finally {
      calloc.free(userId);
    }
  }

  @override
  int startMicDeviceTest(int interval) => _native.startMicDeviceTest(interval);

  @override
  int startMicDeviceTestAndPlayback(int interval, bool playback) =>
      _native.startMicDeviceTestAndPlayback(interval, playback);

  @override
  void stopMicDeviceTest() => _native.stopMicDeviceTest();

  @override
  int startSpeakerDeviceTest(String filePath) =>
      _native.startSpeakerDeviceTest(filePath);

  @override
  void stopSpeakerDeviceTest() => _native.stopSpeakerDeviceTest();

  @override
  int setApplicationPlayVolume(int volume) =>
      _native.setApplicationPlayVolume(volume);

  @override
  int getApplicationPlayVolume() => _native.getApplicationPlayVolume();

  @override
  int setApplicationMuteState(bool mute) => _native.setApplicationMuteState(mute);

  @override
  int getApplicationMuteState() => _native.getApplicationMuteState();

  @override
  void setCameraCaptureParam(TXCameraCaptureParam params) =>
      _native.setCameraCaptureParam(params);

  @override
  int setDeviceObserver(TXDeviceObserver? observer) =>
      _native.setDeviceObserver(observer);
}
