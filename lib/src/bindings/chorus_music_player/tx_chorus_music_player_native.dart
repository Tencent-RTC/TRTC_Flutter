import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/api/chorus_music_player.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_cloud_ffi.dart';
import 'tx_chorus_music_player_ffi.dart';

int _chorusRoleToInt(ChorusRole role) {
  switch (role) {
    case ChorusRole.leadSinger:
      return 1;
    case ChorusRole.backSinger:
      return 2;
    case ChorusRole.anchor:
      return 3;
    case ChorusRole.audience:
      return 4;
  }
}

int _chorusMusicTrackToInt(ChorusMusicTrack track) {
  switch (track) {
    case ChorusMusicTrack.accompaniment:
      return 1;
    case ChorusMusicTrack.originalSong:
      return 2;
  }
}

ChorusError _chorusErrorFrom(int value) {
  switch (value) {
    case 2:
      return ChorusError.trtcCloudNotFound;
    case 3:
      return ChorusError.restrictedToLeadSinger;
    case 4:
      return ChorusError.musicPreloadRequired;
    case 5:
      return ChorusError.musicLoadFailed;
    case 6:
      return ChorusError.musicDecodeFailed;
    case 7:
      return ChorusError.enterRoomFailed;
    case 8:
      return ChorusError.roomDisconnected;
    case 9:
      return ChorusError.trtcError;
    case 1:
    default:
      return ChorusError.invalidParameters;
  }
}

class TXChorusPlayerEvents {
  const TXChorusPlayerEvents({
    this.onChorusError,
    this.onChorusRequireLoadMusic,
    this.onChorusMusicLoadProgress,
    this.onChorusMusicLoadSucceed,
    this.onChorusStarted,
    this.onChorusPaused,
    this.onChorusResumed,
    this.onChorusStopped,
    this.onMusicProgressUpdated,
  });

  final void Function(ChorusError errCode, String errMsg)? onChorusError;
  final void Function(String musicId)? onChorusRequireLoadMusic;
  final void Function(String musicId, double progress)? onChorusMusicLoadProgress;
  final void Function(String musicId)? onChorusMusicLoadSucceed;
  final void Function()? onChorusStarted;
  final void Function()? onChorusPaused;
  final void Function()? onChorusResumed;
  final void Function()? onChorusStopped;
  final void Function(int progressMs, int durationMs)? onMusicProgressUpdated;
}

class TXChorusMusicPlayerNative {
  TXChorusMusicPlayerNative._(this._handle);

  static final TxChorusMusicPlayerFFIBindings _bindings =
      TxChorusMusicPlayerFFIBindings.load();

  static final _onErrorHandler = NativeEventPort
      .handler<TxChorusOnError>('TRTCEventOnChorusError');
  static final _onRequireLoadMusicHandler = NativeEventPort
      .handler<TxChorusOnMusicId>('TRTCEventOnChorusRequireLoadMusic');
  static final _onLoadProgressHandler = NativeEventPort
      .handler<TxChorusOnLoadProgress>('TRTCEventOnChorusMusicLoadProgress');
  static final _onLoadSucceedHandler = NativeEventPort
      .handler<TxChorusOnLoadSucceed>('TRTCEventOnChorusMusicLoadSucceed');
  static final _onStartedHandler = NativeEventPort
      .handler<TxChorusOnSimple>('TRTCEventOnChorusStarted');
  static final _onPausedHandler = NativeEventPort
      .handler<TxChorusOnSimple>('TRTCEventOnChorusPaused');
  static final _onResumedHandler = NativeEventPort
      .handler<TxChorusOnSimple>('TRTCEventOnChorusResumed');
  static final _onStoppedHandler = NativeEventPort
      .handler<TxChorusOnStopped>('TRTCEventOnChorusStopped');
  static final _onProgressUpdatedHandler = NativeEventPort
      .handler<TxChorusOnProgressUpdated>(
          'TRTCEventOnChorusMusicProgressUpdated');

  tx_chorus_music_player _handle;

  NativeEventPort? _eventPort;

  static TXChorusMusicPlayerNative create(
      ffi.Pointer<ffi.Void> cloudHandle, String roomId) {
    final roomIdPtr = roomId.toNativeUtf8().cast<ffi.Char>();
    try {
      final handle = _bindings.create(cloudHandle, roomIdPtr);
      return TXChorusMusicPlayerNative._(handle);
    } finally {
      calloc.free(roomIdPtr);
    }
  }

  void destroy() {
    try {
      setEvents(null);
      _bindings.destroy(_handle);
    } finally {
      _handle = ffi.nullptr;
    }
  }

  void setEvents(TXChorusPlayerEvents? events) {
    final existing = _eventPort;
    _eventPort = null;
    if (existing != null) {
      _clearAllHandlers();
      existing.close();
    }
    if (events == null) return;

    _eventPort = NativeEventPort(NativeEventKind.chorus, _handle, (m) {
      switch (m[0]) {
        case 1:
          events.onChorusError?.call(
              _chorusErrorFrom(NativeEventPort.integer(m[1])),
              NativeEventPort.string(m[2]));
          break;
        case 2:
          events.onChorusRequireLoadMusic?.call(NativeEventPort.string(m[1]));
          break;
        case 3:
          events.onChorusMusicLoadProgress?.call(
              NativeEventPort.string(m[1]), NativeEventPort.float(m[2]));
          break;
        case 4:
          events.onChorusMusicLoadSucceed?.call(NativeEventPort.string(m[1]));
          break;
        case 5:
          events.onChorusStarted?.call();
          break;
        case 6:
          events.onChorusPaused?.call();
          break;
        case 7:
          events.onChorusResumed?.call();
          break;
        case 8:
          events.onChorusStopped?.call();
          break;
        case 9:
          events.onMusicProgressUpdated?.call(
              NativeEventPort.integer(m[1]), NativeEventPort.integer(m[2]));
          break;
      }
    });

    _bindings.setOnErrorHandler(_handle, _onErrorHandler, ffi.nullptr);
    _bindings.setOnRequireLoadMusicHandler(
        _handle, _onRequireLoadMusicHandler, ffi.nullptr);
    _bindings.setOnMusicLoadProgressHandler(
        _handle, _onLoadProgressHandler, ffi.nullptr);
    _bindings.setOnMusicLoadSucceedHandler(
        _handle, _onLoadSucceedHandler, ffi.nullptr);
    _bindings.setOnStartedHandler(_handle, _onStartedHandler, ffi.nullptr);
    _bindings.setOnPausedHandler(_handle, _onPausedHandler, ffi.nullptr);
    _bindings.setOnResumedHandler(_handle, _onResumedHandler, ffi.nullptr);
    _bindings.setOnStoppedHandler(_handle, _onStoppedHandler, ffi.nullptr);
    _bindings.setOnMusicProgressUpdatedHandler(
        _handle, _onProgressUpdatedHandler, ffi.nullptr);
  }

  void _clearAllHandlers() {
    _bindings.setOnErrorHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnRequireLoadMusicHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnMusicLoadProgressHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnMusicLoadSucceedHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnStartedHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnPausedHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnResumedHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnStoppedHandler(_handle, ffi.nullptr, ffi.nullptr);
    _bindings.setOnMusicProgressUpdatedHandler(_handle, ffi.nullptr, ffi.nullptr);
  }

  void setChorusRole(ChorusRole role, TRTCParams? trtcParamsForPlayer) {
    if (trtcParamsForPlayer == null) {
      _bindings.setChorusRole(_handle, _chorusRoleToInt(role), ffi.nullptr);
      return;
    }
    final p = _buildParams(trtcParamsForPlayer);
    try {
      _bindings.setChorusRole(_handle, _chorusRoleToInt(role), p);
    } finally {
      _freeParams(p);
    }
  }

  void loadExternalMusic(ChorusExternalMusicParams params) {
    final p = calloc<tx_chorus_external_music_params_t>();
    p.ref.music_id = _toChar(params.musicId);
    p.ref.music_url = _toChar(params.musicUrl);
    p.ref.accompany_url = _toChar(params.accompanyUrl);
    try {
      _bindings.loadExternalMusic(_handle, p);
    } finally {
      _freeChar(p.ref.music_id);
      _freeChar(p.ref.music_url);
      _freeChar(p.ref.accompany_url);
      calloc.free(p);
    }
  }

  void start() => _bindings.start(_handle);

  void stop() => _bindings.stop(_handle);

  void pause() => _bindings.pause(_handle);

  void resume() => _bindings.resume(_handle);

  void seek(int timestampMs) => _bindings.seek(_handle, timestampMs);

  void switchMusicTrack(ChorusMusicTrack track) =>
      _bindings.switchMusicTrack(_handle, _chorusMusicTrackToInt(track));

  void setPlayoutVolume(int volume) =>
      _bindings.setPlayoutVolume(_handle, volume);

  void setPublishVolume(int volume) =>
      _bindings.setPublishVolume(_handle, volume);

  void setMusicPitch(double pitch) => _bindings.setMusicPitch(_handle, pitch);

  void callExperimentalAPI(String jsonStr) {
    final ptr = jsonStr.toNativeUtf8().cast<ffi.Char>();
    try {
      _bindings.callExperimentalAPI(_handle, ptr);
    } finally {
      calloc.free(ptr);
    }
  }

  static ffi.Pointer<ffi.Char> _toChar(String? value) {
    if (value == null) return ffi.nullptr;
    return value.toNativeUtf8().cast<ffi.Char>();
  }

  static void _freeChar(ffi.Pointer<ffi.Char> ptr) {
    if (ptr != ffi.nullptr) calloc.free(ptr);
  }

  static ffi.Pointer<trtc_params_t> _buildParams(TRTCParams params) {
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

  static void _freeParams(ffi.Pointer<trtc_params_t> p) {
    _freeChar(p.ref.user_id);
    _freeChar(p.ref.user_sig);
    _freeChar(p.ref.str_room_id);
    _freeChar(p.ref.stream_id);
    _freeChar(p.ref.user_define_record_id);
    _freeChar(p.ref.private_map_key);
    _freeChar(p.ref.business_info);
    calloc.free(p);
  }
}
