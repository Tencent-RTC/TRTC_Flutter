import 'dart:ffi' as ffi;
import 'package:tencent_rtc_sdk/src/bindings/trtc/load_dynamic_lib.dart';

typedef tx_music_play_observer = ffi.Pointer<ffi.Void>;
typedef tx_music_preload_observer = ffi.Pointer<ffi.Void>;

final class tx_audio_music_param_t extends ffi.Struct {
  @ffi.Int32()
  external int id;

  external ffi.Pointer<ffi.Char> path;

  @ffi.Int32()
  external int loop_count;

  @ffi.Int32()
  external int publish;

  @ffi.Int32()
  external int is_short_file;

  @ffi.Int32()
  external int start_time_ms;

  @ffi.Int32()
  external int end_time_ms;
}

class TxAudioEffectManagerFFIBindings {
  TxAudioEffectManagerFFIBindings._(this._lib);

  /// Native symbols this module needs from the SDK library. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  ///
  /// The music/preload observer symbols are resolved by the plugin's native
  /// dispatcher (see audio_effect_manager_event_dispatcher.cc), not here.
  static const List<String> kBoundSymbols = <String>[
    'tx_audio_effect_manager_create_music_play_observer',
    'tx_audio_effect_manager_destroy_music_play_observer',
    'tx_audio_effect_manager_create_music_preload_observer',
    'tx_audio_effect_manager_destroy_music_preload_observer',
    'tx_audio_effect_manager_enable_voice_ear_monitor',
    'tx_audio_effect_manager_set_voice_ear_monitor_volume',
    'tx_audio_effect_manager_set_voice_reverb_type',
    'tx_audio_effect_manager_set_voice_changer_type',
    'tx_audio_effect_manager_set_voice_capture_volume',
    'tx_audio_effect_manager_set_voice_pitch',
    'tx_audio_effect_manager_set_music_observer',
    'tx_audio_effect_manager_start_play_music',
    'tx_audio_effect_manager_stop_play_music',
    'tx_audio_effect_manager_pause_play_music',
    'tx_audio_effect_manager_resume_play_music',
    'tx_audio_effect_manager_set_all_music_volume',
    'tx_audio_effect_manager_set_music_publish_volume',
    'tx_audio_effect_manager_set_music_playout_volume',
    'tx_audio_effect_manager_set_music_pitch',
    'tx_audio_effect_manager_set_music_speed_rate',
    'tx_audio_effect_manager_get_current_pos_in_ms',
    'tx_audio_effect_manager_get_music_duration_in_ms',
    'tx_audio_effect_manager_seek_music_to_pos_in_time',
    'tx_audio_effect_manager_set_music_scratch_speed_rate',
    'tx_audio_effect_manager_set_preload_observer',
    'tx_audio_effect_manager_preload_music',
    'tx_audio_effect_manager_get_music_track_count',
    'tx_audio_effect_manager_set_music_track',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  final ffi.DynamicLibrary _lib;

  late final int Function(ffi.Pointer<ffi.Void>, bool) _enableVoiceEarMonitor = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('tx_audio_effect_manager_enable_voice_ear_monitor');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setVoiceEarMonitorVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_set_voice_ear_monitor_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setVoiceReverbType = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_set_voice_reverb_type');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setVoiceChangerType = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_set_voice_changer_type');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setVoiceCaptureVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_set_voice_capture_volume');
  late final int Function(ffi.Pointer<ffi.Void>, double) _setVoicePitch = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Double),
        int Function(ffi.Pointer<ffi.Void>,
            double)>('tx_audio_effect_manager_set_voice_pitch');

  late final int Function(ffi.Pointer<ffi.Void>, int, tx_music_play_observer) _setMusicObserver = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, tx_music_play_observer),
        int Function(ffi.Pointer<ffi.Void>, int,
            tx_music_play_observer)>('tx_audio_effect_manager_set_music_observer');
  late final int Function(ffi.Pointer<ffi.Void>, tx_audio_music_param_t) _startPlayMusic = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_audio_music_param_t),
        int Function(ffi.Pointer<ffi.Void>,
            tx_audio_music_param_t)>('tx_audio_effect_manager_start_play_music');
  late final int Function(ffi.Pointer<ffi.Void>, int) _stopPlayMusic = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_stop_play_music');
  late final int Function(ffi.Pointer<ffi.Void>, int) _pausePlayMusic = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_pause_play_music');
  late final int Function(ffi.Pointer<ffi.Void>, int) _resumePlayMusic = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_resume_play_music');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setAllMusicVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_set_all_music_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _setMusicPublishVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('tx_audio_effect_manager_set_music_publish_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _setMusicPlayoutVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('tx_audio_effect_manager_set_music_playout_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int, double) _setMusicPitch = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>, int,
            double)>('tx_audio_effect_manager_set_music_pitch');
  late final int Function(ffi.Pointer<ffi.Void>, int, double) _setMusicSpeedRate = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>, int,
            double)>('tx_audio_effect_manager_set_music_speed_rate');
  late final int Function(ffi.Pointer<ffi.Void>, int) _getCurrentPosInMs = _lib.lookupFunction<
        ffi.Int64 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_get_current_pos_in_ms');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _getMusicDurationInMs = _lib.lookupFunction<
        ffi.Int64 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('tx_audio_effect_manager_get_music_duration_in_ms');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _seekMusicToPosInTime = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('tx_audio_effect_manager_seek_music_to_pos_in_time');
  late final int Function(ffi.Pointer<ffi.Void>, int, double) _setMusicScratchSpeedRate = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Float),
        int Function(ffi.Pointer<ffi.Void>, int,
            double)>('tx_audio_effect_manager_set_music_scratch_speed_rate');
  late final int Function(ffi.Pointer<ffi.Void>, tx_music_preload_observer) _setPreloadObserver = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_music_preload_observer),
        int Function(ffi.Pointer<ffi.Void>,
            tx_music_preload_observer)>('tx_audio_effect_manager_set_preload_observer');
  late final int Function(ffi.Pointer<ffi.Void>, tx_audio_music_param_t) _preloadMusic = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, tx_audio_music_param_t),
        int Function(ffi.Pointer<ffi.Void>,
            tx_audio_music_param_t)>('tx_audio_effect_manager_preload_music');
  late final int Function(ffi.Pointer<ffi.Void>, int) _getMusicTrackCount = _lib.lookupFunction<
        ffi.Int64 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('tx_audio_effect_manager_get_music_track_count');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _setMusicTrack = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('tx_audio_effect_manager_set_music_track');

  static TxAudioEffectManagerFFIBindings load() =>
      TxAudioEffectManagerFFIBindings._(loadSdkLibrary());

  int enableVoiceEarMonitor(ffi.Pointer<ffi.Void> instance, bool enable) =>
      _enableVoiceEarMonitor(instance, enable);
  int setVoiceEarMonitorVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setVoiceEarMonitorVolume(instance, volume);
  int setVoiceReverbType(ffi.Pointer<ffi.Void> instance, int type) =>
      _setVoiceReverbType(instance, type);
  int setVoiceChangerType(ffi.Pointer<ffi.Void> instance, int type) =>
      _setVoiceChangerType(instance, type);
  int setVoiceCaptureVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setVoiceCaptureVolume(instance, volume);
  int setVoicePitch(ffi.Pointer<ffi.Void> instance, double pitch) =>
      _setVoicePitch(instance, pitch);

  int setMusicObserver(ffi.Pointer<ffi.Void> instance, int musicId,
          tx_music_play_observer observer) =>
      _setMusicObserver(instance, musicId, observer);
  int startPlayMusic(
          ffi.Pointer<ffi.Void> instance, tx_audio_music_param_t param) =>
      _startPlayMusic(instance, param);
  int stopPlayMusic(ffi.Pointer<ffi.Void> instance, int musicId) =>
      _stopPlayMusic(instance, musicId);
  int pausePlayMusic(ffi.Pointer<ffi.Void> instance, int musicId) =>
      _pausePlayMusic(instance, musicId);
  int resumePlayMusic(ffi.Pointer<ffi.Void> instance, int musicId) =>
      _resumePlayMusic(instance, musicId);
  int setAllMusicVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setAllMusicVolume(instance, volume);
  int setMusicPublishVolume(
          ffi.Pointer<ffi.Void> instance, int musicId, int volume) =>
      _setMusicPublishVolume(instance, musicId, volume);
  int setMusicPlayoutVolume(
          ffi.Pointer<ffi.Void> instance, int musicId, int volume) =>
      _setMusicPlayoutVolume(instance, musicId, volume);
  int setMusicPitch(ffi.Pointer<ffi.Void> instance, int musicId, double pitch) =>
      _setMusicPitch(instance, musicId, pitch);
  int setMusicSpeedRate(
          ffi.Pointer<ffi.Void> instance, int musicId, double rate) =>
      _setMusicSpeedRate(instance, musicId, rate);
  int getCurrentPosInMs(ffi.Pointer<ffi.Void> instance, int musicId) =>
      _getCurrentPosInMs(instance, musicId);
  int getMusicDurationInMs(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> path) =>
      _getMusicDurationInMs(instance, path);
  int seekMusicToPosInTime(ffi.Pointer<ffi.Void> instance, int musicId, int pts) =>
      _seekMusicToPosInTime(instance, musicId, pts);
  int setMusicScratchSpeedRate(
          ffi.Pointer<ffi.Void> instance, int musicId, double rate) =>
      _setMusicScratchSpeedRate(instance, musicId, rate);
  int setPreloadObserver(
          ffi.Pointer<ffi.Void> instance, tx_music_preload_observer observer) =>
      _setPreloadObserver(instance, observer);
  int preloadMusic(
          ffi.Pointer<ffi.Void> instance, tx_audio_music_param_t param) =>
      _preloadMusic(instance, param);
  int getMusicTrackCount(ffi.Pointer<ffi.Void> instance, int musicId) =>
      _getMusicTrackCount(instance, musicId);
  int setMusicTrack(
          ffi.Pointer<ffi.Void> instance, int musicId, int trackIndex) =>
      _setMusicTrack(instance, musicId, trackIndex);
}
