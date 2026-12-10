import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:tencent_rtc_sdk/src/api/tx_device_manager.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer.dart';
import 'tx_device_manager_ffi.dart';

class TXDeviceManagerNative {
  TXDeviceManagerNative._(this._handle);

  static final TxDeviceManagerFFIBindings _bindings =
      TxDeviceManagerFFIBindings.load();

  static final _onDeviceChangedHandler = NativeEventPort
      .handler<TxDeviceObserverOnDeviceChanged>('TRTCEventOnDeviceChanged');

  ffi.Pointer<ffi.Void> _handle;

  NativeEventPort? _observerPort;

  tx_device_observer? _observer;

  static TXDeviceManagerNative create(ffi.Pointer<ffi.Void> handle) =>
      TXDeviceManagerNative._(handle);

  bool isFrontCamera() => _bindings.isFrontCamera(_handle) != 0;

  int switchCamera(bool frontCamera) =>
      _bindings.switchCamera(_handle, frontCamera);

  double getCameraZoomMaxRatio() => _bindings.getCameraZoomMaxRatio(_handle);

  int setCameraZoomRatio(double ratio) =>
      _bindings.setCameraZoomRatio(_handle, ratio);

  // The bound C symbol `tx_device_manager_is_audio_focus_enabled` is mislabeled
  // in the native C wrapper: it actually queries camera auto-focus
  // (`ITXDeviceManager::isAutoFocusEnabled()`, mobile only), which matches this
  // method's semantics. The symbol name is kept for ABI compatibility.
  bool isAutoFocusEnabled() => _bindings.isAudioFocusEnabled(_handle) != 0;

  int enableCameraAutoFocus(bool enabled) =>
      _bindings.enableCameraAutoFocus(_handle, enabled);

  int setCameraFocusPosition(double x, double y) =>
      _bindings.setCameraFocusPosition(_handle, x, y);

  int enableCameraTorch(bool enabled) =>
      _bindings.enableCameraTorch(_handle, enabled);

  int setAudioRoute(TXAudioRoute route) =>
      _bindings.setAudioRoute(_handle, route.value());

  List<TXDeviceInfo> getDevicesList(TXMediaDeviceType type) {
    final count = _bindings.getDeviceCount(_handle, type.value());
    if (count <= 0) return const <TXDeviceInfo>[];
    final list = <TXDeviceInfo>[];
    for (var i = 0; i < count; i++) {
      final info = _allocDeviceInfo();
      try {
        final ret = _bindings.getDeviceInfo(_handle, type.value(), i, info);
        if (ret == 0) {
          list.add(_readDeviceInfo(info));
        }
      } finally {
        _freeDeviceInfo(info);
      }
    }
    return list;
  }

  int setCurrentDevice(TXMediaDeviceType type, String deviceId) {
    final deviceIdPtr = deviceId.toNativeUtf8().cast<ffi.Char>();
    try {
      return _bindings.setCurrentDevice(_handle, type.value(), deviceIdPtr);
    } finally {
      calloc.free(deviceIdPtr);
    }
  }

  TXDeviceInfo getCurrentDevice(TXMediaDeviceType type) {
    final info = _allocDeviceInfo();
    try {
      final ret = _bindings.getCurrentDevice(_handle, type.value(), info);
      if (ret != 0) return TXDeviceInfo();
      return _readDeviceInfo(info);
    } finally {
      _freeDeviceInfo(info);
    }
  }

  int setCurrentDeviceVolume(TXMediaDeviceType type, int volume) =>
      _bindings.setCurrentDeviceVolume(_handle, type.value(), volume);

  int getCurrentDeviceVolume(TXMediaDeviceType type) =>
      _bindings.getCurrentDeviceVolume(_handle, type.value());

  int setCurrentDeviceMute(TXMediaDeviceType type, bool mute) =>
      _bindings.setCurrentDeviceMute(_handle, type.value(), mute);

  bool getCurrentDeviceMute(TXMediaDeviceType type) =>
      _bindings.getCurrentDeviceMute(_handle, type.value()) != 0;

  int enableFollowingDefaultAudioDevice(TXMediaDeviceType type, bool enable) =>
      _bindings.enableFollowingDefaultAudioDevice(_handle, type.value(), enable);

  int startMicDeviceTest(int interval) =>
      _bindings.startMicDeviceTest(_handle, interval);

  int startMicDeviceTestAndPlayback(int interval, bool playback) =>
      _bindings.startMicDeviceTestAndPlayback(_handle, interval, playback);

  void stopMicDeviceTest() => _bindings.stopMicDeviceTest(_handle);

  int startSpeakerDeviceTest(String filePath) {
    final filePathPtr = filePath.toNativeUtf8().cast<ffi.Char>();
    try {
      return _bindings.startSpeakerDeviceTest(_handle, filePathPtr);
    } finally {
      calloc.free(filePathPtr);
    }
  }

  void stopSpeakerDeviceTest() => _bindings.stopSpeakerDeviceTest(_handle);

  int setApplicationPlayVolume(int volume) =>
      _bindings.setApplicationPlayVolume(_handle, volume);

  int getApplicationPlayVolume() => _bindings.getApplicationPlayVolume(_handle);

  int setApplicationMuteState(bool mute) =>
      _bindings.setApplicationMuteState(_handle, mute);

  int getApplicationMuteState() => _bindings.getApplicationMuteState(_handle);

  void setCameraCaptureParam(TXCameraCaptureParam params) {
    final p = calloc<tx_camera_capture_param_t>();
    p.ref.mode = params.mode.value();
    p.ref.width = params.width;
    p.ref.height = params.height;
    try {
      _bindings.setCameraCaptureParam(_handle, p.ref);
    } finally {
      calloc.free(p);
    }
  }

  int setDeviceObserver(TXDeviceObserver? observer) {
    _disposeObserver();
    if (observer == null) {
      return _bindings.setDeviceObserver(_handle, ffi.nullptr);
    }
    _observerPort =
        NativeEventPort(NativeEventKind.device, _handle, (message) {
      observer.onDeviceChanged(
        NativeEventPort.string(message[1]),
        _deviceTypeFrom(NativeEventPort.integer(message[2])),
        _deviceStateFrom(NativeEventPort.integer(message[3])),
      );
    });
    _observer = _bindings.createDeviceObserver(_handle, _onDeviceChangedHandler);
    return _bindings.setDeviceObserver(_handle, _observer!);
  }

  void dispose() {
    try {
      _disposeObserver();
    } finally {
      _handle = ffi.nullptr;
    }
  }

  void _disposeObserver() {
    if (_observer != null) {
      _bindings.setDeviceObserver(_handle, ffi.nullptr);
      _bindings.destroyDeviceObserver(_observer!);
      _observer = null;
    }
    _observerPort?.close();
    _observerPort = null;
  }

  ffi.Pointer<tx_device_info_t> _allocDeviceInfo() {
    final info = calloc<tx_device_info_t>();
    info.ref.device_pid = calloc<ffi.Char>(1024);
    info.ref.device_name = calloc<ffi.Char>(1024);
    info.ref.device_properties = calloc<ffi.Char>(1024);
    info.ref.device_pid_len = 1024;
    info.ref.device_name_len = 1024;
    info.ref.device_properties_len = 1024;
    return info;
  }

  void _freeDeviceInfo(ffi.Pointer<tx_device_info_t> info) {
    calloc.free(info.ref.device_pid);
    calloc.free(info.ref.device_name);
    calloc.free(info.ref.device_properties);
    calloc.free(info);
  }

  TXDeviceInfo _readDeviceInfo(ffi.Pointer<tx_device_info_t> info) {
    final pid = info.ref.device_pid == ffi.nullptr
        ? ''
        : info.ref.device_pid.cast<Utf8>().toDartString();
    final name = info.ref.device_name == ffi.nullptr
        ? ''
        : info.ref.device_name.cast<Utf8>().toDartString();
    final props = info.ref.device_properties == ffi.nullptr
        ? ''
        : info.ref.device_properties.cast<Utf8>().toDartString();
    return TXDeviceInfo(devicePid: pid, deviceName: name, deviceProperties: props);
  }

  static TXMediaDeviceType _deviceTypeFrom(int v) {
    for (final e in TXMediaDeviceType.values) {
      if (e.value() == v) return e;
    }
    return TXMediaDeviceType.unknown;
  }

  static TXMediaDeviceState _deviceStateFrom(int v) {
    for (final e in TXMediaDeviceState.values) {
      if (e.value() == v) return e;
    }
    return TXMediaDeviceState.add;
  }
}
