import 'dart:ffi' as ffi;
import 'package:tencent_rtc_sdk/src/bindings/trtc/load_dynamic_lib.dart';

typedef tx_device_observer = ffi.Pointer<ffi.Void>;

typedef tx_video_render_callback = ffi.Pointer<ffi.Void>;

typedef TxDeviceObserverOnDeviceChanged = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> device_id,
    ffi.Int32 type,
    ffi.Int32 state);

final class tx_device_info_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> device_pid;

  external ffi.Pointer<ffi.Char> device_name;

  external ffi.Pointer<ffi.Char> device_properties;

  @ffi.Uint32()
  external int device_pid_len;

  @ffi.Uint32()
  external int device_name_len;

  @ffi.Uint32()
  external int device_properties_len;
}

final class tx_camera_capture_param_t extends ffi.Struct {
  @ffi.Int32()
  external int mode;

  @ffi.Int32()
  external int width;

  @ffi.Int32()
  external int height;
}

class TxDeviceManagerFFIBindings {
  TxDeviceManagerFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'tx_device_manager_create_device_observer',
    'tx_device_manager_destroy_device_observer',
    'tx_device_manager_is_front_camera',
    'tx_device_manager_switch_camera',
    'tx_device_manager_get_camera_zoom_max_ratio',
    'tx_device_manager_set_camera_zoom_ratio',
    'tx_device_manager_is_audio_focus_enabled',
    'tx_device_manager_enable_camera_auto_focus',
    'tx_device_manager_set_camera_focus_position',
    'tx_device_manager_enable_camera_torch',
    'tx_device_manager_set_audio_route',
    'tx_device_manager_get_device_count',
    'tx_device_manager_get_device_info',
    'tx_device_manager_set_current_device',
    'tx_device_manager_get_current_device',
    'tx_device_manager_set_current_device_volume',
    'tx_device_manager_get_current_device_volume',
    'tx_device_manager_set_current_device_mute',
    'tx_device_manager_get_current_device_mute',
    'tx_device_manager_enable_following_default_audio_device',
    'tx_device_manager_start_mic_device_test',
    'tx_device_manager_start_mic_device_test_and_playback',
    'tx_device_manager_stop_mic_device_test',
    'tx_device_manager_start_speaker_device_test',
    'tx_device_manager_stop_speaker_device_test',
    'tx_device_manager_start_camera_device_test',
    'tx_device_manager_stop_camera_device_test',
    'tx_device_manager_start_camera_device_test_and_callback',
    'tx_device_manager_set_system_volume_type',
    'tx_device_manager_set_application_play_volume',
    'tx_device_manager_get_application_play_volume',
    'tx_device_manager_set_application_mute_state',
    'tx_device_manager_get_application_mute_state',
    'tx_device_manager_set_camera_capture_param',
    'tx_device_manager_set_device_observer',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  final ffi.DynamicLibrary _lib;

  late final tx_device_observer Function(ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxDeviceObserverOnDeviceChanged>>)
      _createDeviceObserver = _lib.lookupFunction<
        tx_device_observer Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxDeviceObserverOnDeviceChanged>>),
        tx_device_observer Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxDeviceObserverOnDeviceChanged>>)>('tx_device_manager_create_device_observer');
  late final void Function(tx_device_observer) _destroyDeviceObserver = _lib.lookupFunction<
        ffi.Void Function(tx_device_observer),
        void Function(
            tx_device_observer)>('tx_device_manager_destroy_device_observer');

  late final int Function(ffi.Pointer<ffi.Void>) _isFrontCamera = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_device_manager_is_front_camera');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _switchCamera = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('tx_device_manager_switch_camera');
  late final double Function(ffi.Pointer<ffi.Void>) _getCameraZoomMaxRatio = _lib.lookupFunction<
        ffi.Float Function(ffi.Pointer<ffi.Void>),
        double Function(ffi.Pointer<ffi.Void>)>('tx_device_manager_get_camera_zoom_max_ratio');
  late final int Function(ffi.Pointer<ffi.Void>, double) _setCameraZoomRatio = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>,
            double)>('tx_device_manager_set_camera_zoom_ratio');
  // NOTE: the C symbol name is misleading. `tx_device_manager_is_audio_focus_enabled`
  // actually wraps the C++ `ITXDeviceManager::isAutoFocusEnabled()` (camera
  // auto-focus query, mobile only) in sdk/common/manager/c/tx_device_manager.cc.
  // The symbol name cannot be changed without breaking ABI, so keep it as is.
late final int Function(ffi.Pointer<ffi.Void>) _isAudioFocusEnabled = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_device_manager_is_audio_focus_enabled');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _enableCameraAutoFocus = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('tx_device_manager_enable_camera_auto_focus');
  late final int Function(ffi.Pointer<ffi.Void>, double, double) _setCameraFocusPosition = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Float, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>, double,
            double)>('tx_device_manager_set_camera_focus_position');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _enableCameraTorch = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('tx_device_manager_enable_camera_torch');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setAudioRoute = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_set_audio_route');

  late final int Function(ffi.Pointer<ffi.Void>, int) _getDeviceCount = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_get_device_count');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, int, ffi.Pointer<tx_device_info_t>)
      _getDeviceInfo = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32, ffi.Pointer<tx_device_info_t>),
        int Function(ffi.Pointer<ffi.Void>, int, int,
            ffi.Pointer<tx_device_info_t>)>('tx_device_manager_get_device_info');
  late final int Function(ffi.Pointer<ffi.Void>, int, ffi.Pointer<ffi.Char>) _setCurrentDevice = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>, int,
            ffi.Pointer<ffi.Char>)>('tx_device_manager_set_current_device');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, ffi.Pointer<tx_device_info_t>)
      _getCurrentDevice = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Pointer<tx_device_info_t>),
        int Function(ffi.Pointer<ffi.Void>, int,
            ffi.Pointer<tx_device_info_t>)>('tx_device_manager_get_current_device');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _setCurrentDeviceVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Uint32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('tx_device_manager_set_current_device_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _getCurrentDeviceVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_get_current_device_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int, bool) _setCurrentDeviceMute = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int,
            bool)>('tx_device_manager_set_current_device_mute');
  late final int Function(ffi.Pointer<ffi.Void>, int) _getCurrentDeviceMute = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_get_current_device_mute');
  late final int Function(ffi.Pointer<ffi.Void>, int, bool) _enableFollowingDefaultAudioDevice = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int,
            bool)>('tx_device_manager_enable_following_default_audio_device');

  late final int Function(ffi.Pointer<ffi.Void>, int) _startMicDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Uint32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_start_mic_device_test');
  late final int Function(ffi.Pointer<ffi.Void>, int, bool) _startMicDeviceTestAndPlayback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Uint32, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int,
            bool)>('tx_device_manager_start_mic_device_test_and_playback');
  late final int Function(ffi.Pointer<ffi.Void>) _stopMicDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_device_manager_stop_mic_device_test');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _startSpeakerDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('tx_device_manager_start_speaker_device_test');
  late final int Function(ffi.Pointer<ffi.Void>) _stopSpeakerDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('tx_device_manager_stop_speaker_device_test');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>) _startCameraDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>)>('tx_device_manager_start_camera_device_test');
  late final int Function(ffi.Pointer<ffi.Void>) _stopCameraDeviceTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('tx_device_manager_stop_camera_device_test');
  late final int Function(ffi.Pointer<ffi.Void>, tx_video_render_callback) _startCameraDeviceTestAndCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_video_render_callback),
        int Function(ffi.Pointer<ffi.Void>, tx_video_render_callback)>('tx_device_manager_start_camera_device_test_and_callback');

  late final int Function(ffi.Pointer<ffi.Void>, int) _setSystemVolumeType = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_set_system_volume_type');

  late final int Function(ffi.Pointer<ffi.Void>, int) _setApplicationPlayVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_device_manager_set_application_play_volume');
  late final int Function(ffi.Pointer<ffi.Void>) _getApplicationPlayVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('tx_device_manager_get_application_play_volume');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _setApplicationMuteState = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('tx_device_manager_set_application_mute_state');
  late final int Function(ffi.Pointer<ffi.Void>) _getApplicationMuteState = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('tx_device_manager_get_application_mute_state');
  late final int Function(ffi.Pointer<ffi.Void>, tx_camera_capture_param_t) _setCameraCaptureParam = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_camera_capture_param_t),
        int Function(ffi.Pointer<ffi.Void>,
            tx_camera_capture_param_t)>('tx_device_manager_set_camera_capture_param');
  late final int Function(ffi.Pointer<ffi.Void>, tx_device_observer) _setDeviceObserver = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_device_observer),
        int Function(ffi.Pointer<ffi.Void>,
            tx_device_observer)>('tx_device_manager_set_device_observer');

  static TxDeviceManagerFFIBindings load() =>
      TxDeviceManagerFFIBindings._(loadSdkLibrary());

  tx_device_observer createDeviceObserver(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxDeviceObserverOnDeviceChanged>> handler) =>
      _createDeviceObserver(instance, handler);
  void destroyDeviceObserver(tx_device_observer observer) =>
      _destroyDeviceObserver(observer);

  int isFrontCamera(ffi.Pointer<ffi.Void> instance) => _isFrontCamera(instance);
  int switchCamera(ffi.Pointer<ffi.Void> instance, bool frontCamera) =>
      _switchCamera(instance, frontCamera);
  double getCameraZoomMaxRatio(ffi.Pointer<ffi.Void> instance) =>
      _getCameraZoomMaxRatio(instance);
  int setCameraZoomRatio(ffi.Pointer<ffi.Void> instance, double ratio) =>
      _setCameraZoomRatio(instance, ratio);
  int isAudioFocusEnabled(ffi.Pointer<ffi.Void> instance) =>
      _isAudioFocusEnabled(instance);
  int enableCameraAutoFocus(ffi.Pointer<ffi.Void> instance, bool enabled) =>
      _enableCameraAutoFocus(instance, enabled);
  int setCameraFocusPosition(
          ffi.Pointer<ffi.Void> instance, double x, double y) =>
      _setCameraFocusPosition(instance, x, y);
  int enableCameraTorch(ffi.Pointer<ffi.Void> instance, bool enabled) =>
      _enableCameraTorch(instance, enabled);
  int setAudioRoute(ffi.Pointer<ffi.Void> instance, int route) =>
      _setAudioRoute(instance, route);

  int getDeviceCount(ffi.Pointer<ffi.Void> instance, int type) =>
      _getDeviceCount(instance, type);
  int getDeviceInfo(ffi.Pointer<ffi.Void> instance, int type, int index,
          ffi.Pointer<tx_device_info_t> info) =>
      _getDeviceInfo(instance, type, index, info);
  int setCurrentDevice(
          ffi.Pointer<ffi.Void> instance, int type, ffi.Pointer<ffi.Char> deviceId) =>
      _setCurrentDevice(instance, type, deviceId);
  int getCurrentDevice(ffi.Pointer<ffi.Void> instance, int type,
          ffi.Pointer<tx_device_info_t> info) =>
      _getCurrentDevice(instance, type, info);
  int setCurrentDeviceVolume(
          ffi.Pointer<ffi.Void> instance, int type, int volume) =>
      _setCurrentDeviceVolume(instance, type, volume);
  int getCurrentDeviceVolume(ffi.Pointer<ffi.Void> instance, int type) =>
      _getCurrentDeviceVolume(instance, type);
  int setCurrentDeviceMute(
          ffi.Pointer<ffi.Void> instance, int type, bool mute) =>
      _setCurrentDeviceMute(instance, type, mute);
  int getCurrentDeviceMute(ffi.Pointer<ffi.Void> instance, int type) =>
      _getCurrentDeviceMute(instance, type);
  int enableFollowingDefaultAudioDevice(
          ffi.Pointer<ffi.Void> instance, int type, bool enable) =>
      _enableFollowingDefaultAudioDevice(instance, type, enable);

  int startMicDeviceTest(ffi.Pointer<ffi.Void> instance, int interval) =>
      _startMicDeviceTest(instance, interval);
  int startMicDeviceTestAndPlayback(
          ffi.Pointer<ffi.Void> instance, int interval, bool playback) =>
      _startMicDeviceTestAndPlayback(instance, interval, playback);
  int stopMicDeviceTest(ffi.Pointer<ffi.Void> instance) =>
      _stopMicDeviceTest(instance);
  int startSpeakerDeviceTest(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> filePath) =>
      _startSpeakerDeviceTest(instance, filePath);
  int stopSpeakerDeviceTest(ffi.Pointer<ffi.Void> instance) =>
      _stopSpeakerDeviceTest(instance);
  int startCameraDeviceTest(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Void> view) =>
      _startCameraDeviceTest(instance, view);
  int stopCameraDeviceTest(ffi.Pointer<ffi.Void> instance) =>
      _stopCameraDeviceTest(instance);
  int startCameraDeviceTestAndCallback(ffi.Pointer<ffi.Void> instance,
          tx_video_render_callback callback) =>
      _startCameraDeviceTestAndCallback(instance, callback);

  int setSystemVolumeType(ffi.Pointer<ffi.Void> instance, int volumeType) =>
      _setSystemVolumeType(instance, volumeType);

  int setApplicationPlayVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setApplicationPlayVolume(instance, volume);
  int getApplicationPlayVolume(ffi.Pointer<ffi.Void> instance) =>
      _getApplicationPlayVolume(instance);
  int setApplicationMuteState(ffi.Pointer<ffi.Void> instance, bool mute) =>
      _setApplicationMuteState(instance, mute);
  int getApplicationMuteState(ffi.Pointer<ffi.Void> instance) =>
      _getApplicationMuteState(instance);
  int setCameraCaptureParam(
          ffi.Pointer<ffi.Void> instance, tx_camera_capture_param_t params) =>
      _setCameraCaptureParam(instance, params);
  int setDeviceObserver(
          ffi.Pointer<ffi.Void> instance, tx_device_observer observer) =>
      _setDeviceObserver(instance, observer);
}
