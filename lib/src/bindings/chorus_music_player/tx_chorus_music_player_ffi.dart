import 'dart:ffi' as ffi;
import 'package:tencent_rtc_sdk/src/bindings/trtc/load_dynamic_lib.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_cloud_ffi.dart';

typedef tx_chorus_music_player = ffi.Pointer<ffi.Void>;

final class tx_chorus_external_music_params_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> music_id;

  external ffi.Pointer<ffi.Char> music_url;

  external ffi.Pointer<ffi.Char> accompany_url;
}

typedef TxChorusOnError = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Int32 err_code,
    ffi.Pointer<ffi.Char> err_msg,
    ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnMusicId = ffi.Void Function(ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> music_id, ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnLoadSucceed = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> music_id,
    ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnLoadProgress = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> music_id,
    ffi.Float progress,
    ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnSimple = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnStopped = ffi.Void Function(ffi.Pointer<ffi.Void> instance,
    ffi.Int32 reason, ffi.Pointer<ffi.Void> user_data);

typedef TxChorusOnProgressUpdated = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Int64 progress_ms,
    ffi.Int64 duration_ms,
    ffi.Pointer<ffi.Void> user_data);

class TxChorusMusicPlayerFFIBindings {
  TxChorusMusicPlayerFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'tx_chorus_music_player_create',
    'tx_chorus_music_player_destroy',
    'tx_chorus_music_player_set_chorus_role',
    'tx_chorus_music_player_load_external_music',
    'tx_chorus_music_player_start',
    'tx_chorus_music_player_stop',
    'tx_chorus_music_player_pause',
    'tx_chorus_music_player_resume',
    'tx_chorus_music_player_seek',
    'tx_chorus_music_player_switch_music_track',
    'tx_chorus_music_player_set_playout_volume',
    'tx_chorus_music_player_set_publish_volume',
    'tx_chorus_music_player_set_music_pitch',
    'tx_chorus_music_player_call_experimental_api',
    'tx_chorus_music_player_set_on_error_handler',
    'tx_chorus_music_player_set_on_require_load_music_handler',
    'tx_chorus_music_player_set_on_music_load_progress_handler',
    'tx_chorus_music_player_set_on_music_load_succeed_handler',
    'tx_chorus_music_player_set_on_started_handler',
    'tx_chorus_music_player_set_on_paused_handler',
    'tx_chorus_music_player_set_on_resumed_handler',
    'tx_chorus_music_player_set_on_stopped_handler',
    'tx_chorus_music_player_set_on_music_progress_updated_handler',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  static TxChorusMusicPlayerFFIBindings load() =>
      TxChorusMusicPlayerFFIBindings._(loadSdkLibrary());

  final ffi.DynamicLibrary _lib;

  late final tx_chorus_music_player Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)
      _create = _lib.lookupFunction<
        tx_chorus_music_player Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        tx_chorus_music_player Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)>('tx_chorus_music_player_create');
  late final void Function(tx_chorus_music_player) _destroy = _lib.lookupFunction<
        ffi.Void Function(tx_chorus_music_player),
        void Function(tx_chorus_music_player)>('tx_chorus_music_player_destroy');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, ffi.Pointer<trtc_params_t>)
      _setChorusRole = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Int,
            ffi.Pointer<trtc_params_t>),
        int Function(
            ffi.Pointer<ffi.Void>, int, ffi.Pointer<trtc_params_t>)>('tx_chorus_music_player_set_chorus_role');
  late final int Function(ffi.Pointer<ffi.Void>,
      tx_chorus_external_music_params_t)
      _loadExternalMusic = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, tx_chorus_external_music_params_t),
        int Function(ffi.Pointer<ffi.Void>, tx_chorus_external_music_params_t)>('tx_chorus_music_player_load_external_music');
  late final int Function(ffi.Pointer<ffi.Void>) _start = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_start');
  late final int Function(ffi.Pointer<ffi.Void>) _stop = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_stop');
  late final int Function(ffi.Pointer<ffi.Void>) _pause = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_pause');
  late final int Function(ffi.Pointer<ffi.Void>) _resume = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_resume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _seek = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Int64),
        int Function(ffi.Pointer<ffi.Void>, int)>('tx_chorus_music_player_seek');
  late final int Function(ffi.Pointer<ffi.Void>, int) _switchMusicTrack = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Int),
        int Function(ffi.Pointer<ffi.Void>, int)>('tx_chorus_music_player_switch_music_track');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setPlayoutVolume = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)>('tx_chorus_music_player_set_playout_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setPublishVolume = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)>('tx_chorus_music_player_set_publish_volume');
  late final int Function(ffi.Pointer<ffi.Void>, double) _setMusicPitch = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>, double)>('tx_chorus_music_player_set_music_pitch');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _callExperimentalAPI = _lib.lookupFunction<
        ffi.Int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)>('tx_chorus_music_player_call_experimental_api');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnError>>,
      ffi.Pointer<ffi.Void>)
      _setOnErrorHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnError>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnError>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_error_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnMusicId>>,
      ffi.Pointer<ffi.Void>)
      _setOnRequireLoadMusicHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnMusicId>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnMusicId>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_require_load_music_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadProgress>>,
      ffi.Pointer<ffi.Void>)
      _setOnMusicLoadProgressHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadProgress>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadProgress>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_music_load_progress_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadSucceed>>,
      ffi.Pointer<ffi.Void>)
      _setOnMusicLoadSucceedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadSucceed>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadSucceed>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_music_load_succeed_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
      ffi.Pointer<ffi.Void>)
      _setOnStartedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_started_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
      ffi.Pointer<ffi.Void>)
      _setOnPausedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_paused_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
      ffi.Pointer<ffi.Void>)
      _setOnResumedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_resumed_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnStopped>>,
      ffi.Pointer<ffi.Void>)
      _setOnStoppedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnStopped>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnStopped>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_stopped_handler');
  late final void Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxChorusOnProgressUpdated>>,
      ffi.Pointer<ffi.Void>)
      _setOnMusicProgressUpdatedHandler = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnProgressUpdated>>,
            ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxChorusOnProgressUpdated>>,
            ffi.Pointer<ffi.Void>)>('tx_chorus_music_player_set_on_music_progress_updated_handler');

  tx_chorus_music_player create(
          ffi.Pointer<ffi.Void> cloud, ffi.Pointer<ffi.Char> roomId) =>
      _create(cloud, roomId);

  void destroy(tx_chorus_music_player player) => _destroy(player);

  void setChorusRole(ffi.Pointer<ffi.Void> instance, int role,
          ffi.Pointer<trtc_params_t> trtcParams) =>
      _setChorusRole(instance, role, trtcParams);

  void loadExternalMusic(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<tx_chorus_external_music_params_t> params) =>
      _loadExternalMusic(instance, params.ref);

  void start(ffi.Pointer<ffi.Void> instance) => _start(instance);

  void stop(ffi.Pointer<ffi.Void> instance) => _stop(instance);

  void pause(ffi.Pointer<ffi.Void> instance) => _pause(instance);

  void resume(ffi.Pointer<ffi.Void> instance) => _resume(instance);

  void seek(ffi.Pointer<ffi.Void> instance, int timestampMs) =>
      _seek(instance, timestampMs);

  void switchMusicTrack(ffi.Pointer<ffi.Void> instance, int track) =>
      _switchMusicTrack(instance, track);

  void setPlayoutVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setPlayoutVolume(instance, volume);

  void setPublishVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setPublishVolume(instance, volume);

  void setMusicPitch(ffi.Pointer<ffi.Void> instance, double pitch) =>
      _setMusicPitch(instance, pitch);

  void callExperimentalAPI(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> jsonStr) =>
      _callExperimentalAPI(instance, jsonStr);

  void setOnErrorHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnError>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnErrorHandler(instance, handler, userData);

  void setOnRequireLoadMusicHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnMusicId>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnRequireLoadMusicHandler(instance, handler, userData);

  void setOnMusicLoadProgressHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadProgress>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnMusicLoadProgressHandler(instance, handler, userData);

  void setOnMusicLoadSucceedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnLoadSucceed>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnMusicLoadSucceedHandler(instance, handler, userData);

  void setOnStartedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnStartedHandler(instance, handler, userData);

  void setOnPausedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnPausedHandler(instance, handler, userData);

  void setOnResumedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnSimple>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnResumedHandler(instance, handler, userData);

  void setOnStoppedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnStopped>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnStoppedHandler(instance, handler, userData);

  void setOnMusicProgressUpdatedHandler(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxChorusOnProgressUpdated>> handler,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnMusicProgressUpdatedHandler(instance, handler, userData);
}
