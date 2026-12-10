import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:tencent_rtc_sdk/src/api/tx_audio_effect_manager.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer_ffi.dart';
import 'tx_audio_effect_manager_ffi.dart';

// Event ids posted by audio_effect_manager_event_dispatcher.cc.
const int _kMusicEventPlayStart = 1;
const int _kMusicEventPlayProgress = 2;
const int _kMusicEventPlayComplete = 3;
const int _kMusicEventPreloadProgress = 4;
const int _kMusicEventPreloadError = 5;

class TXAudioEffectManagerNative {
  TXAudioEffectManagerNative._(this._handle);

  static final TxAudioEffectManagerFFIBindings _bindings =
      TxAudioEffectManagerFFIBindings.load();

  final TRTCObserverFFIBindings _observerBindings =
      TRTCObserverFFIBindings.load();

  ffi.Pointer<ffi.Void> _handle;

  final Map<int, TXMusicPlayObserver> _musicObservers = {};
  final Map<int, ffi.Pointer<ffi.Void>> _musicObserverHandles = {};

  TXMusicPreloadObserver? _preloadObserver;
  ffi.Pointer<ffi.Void>? _preloadObserverHandle;

  // Music/preload observers post to this port, keyed by the manager instance.
  NativeEventPort? _eventPort;

  static TXAudioEffectManagerNative create(ffi.Pointer<ffi.Void> handle) =>
      TXAudioEffectManagerNative._(handle);

  void enableVoiceEarMonitor(bool enable) =>
      _bindings.enableVoiceEarMonitor(_handle, enable);

  void setVoiceEarMonitorVolume(int volume) =>
      _bindings.setVoiceEarMonitorVolume(_handle, volume);

  void setVoiceReverbType(TXVoiceReverbType type) =>
      _bindings.setVoiceReverbType(_handle, type.value());

  void setVoiceChangerType(TXVoiceChangerType type) =>
      _bindings.setVoiceChangerType(_handle, type.value());

  void setVoiceCaptureVolume(int volume) =>
      _bindings.setVoiceCaptureVolume(_handle, volume);

  void setVoicePitch(double pitch) => _bindings.setVoicePitch(_handle, pitch);

  void setMusicObserver(int musicId, TXMusicPlayObserver? observer) {
    final existing = _musicObservers.remove(musicId);
    if (existing != null) {
      _bindings.setMusicObserver(_handle, musicId, ffi.nullptr);
      _destroyMusicPlayObserver(musicId);
    }
    if (observer == null) {
      return;
    }

    _ensureEventPort();
    final handle = _observerBindings.createMusicPlayObserver(_handle);
    if (handle == ffi.nullptr) {
      return;
    }
    _musicObservers[musicId] = observer;
    _musicObserverHandles[musicId] = handle;
    _bindings.setMusicObserver(_handle, musicId, handle);
  }

  void _ensureEventPort() {
    _eventPort ??= NativeEventPort(
      NativeEventKind.audioEffect,
      _handle,
      _onNativeEvent,
    );
  }

  void _onNativeEvent(List<Object?> message) {
    switch (NativeEventPort.integer(message[0])) {
      case _kMusicEventPlayStart:
        final id = NativeEventPort.integer(message[1]);
        _musicObservers[id]?.onStart(id, NativeEventPort.integer(message[2]));
        break;
      case _kMusicEventPlayProgress:
        final id = NativeEventPort.integer(message[1]);
        _musicObservers[id]?.onPlayProgress(
          id,
          NativeEventPort.integer(message[2]),
          NativeEventPort.integer(message[3]),
        );
        break;
      case _kMusicEventPlayComplete:
        final id = NativeEventPort.integer(message[1]);
        _musicObservers[id]
            ?.onComplete(id, NativeEventPort.integer(message[2]));
        break;
      case _kMusicEventPreloadProgress:
        final id = NativeEventPort.integer(message[1]);
        _preloadObserver?.onLoadProgress(
            id, NativeEventPort.integer(message[2]));
        break;
      case _kMusicEventPreloadError:
        final id = NativeEventPort.integer(message[1]);
        _preloadObserver?.onLoadError(id, NativeEventPort.integer(message[2]));
        break;
    }
  }

  void _destroyMusicPlayObserver(int musicId) {
    final handle = _musicObserverHandles.remove(musicId);
    if (handle != null) {
      _observerBindings.destroyMusicPlayObserver(handle);
    }
  }

  void _destroyPreloadObserver() {
    final handle = _preloadObserverHandle;
    _preloadObserverHandle = null;
    if (handle != null) {
      _observerBindings.destroyMusicPreloadObserver(handle);
    }
  }

  void startPlayMusic(AudioMusicParam musicParam) {
    final p = _buildMusicParam(musicParam);
    try {
      _bindings.startPlayMusic(_handle, p.ref);
    } finally {
      calloc.free(p.ref.path);
      calloc.free(p);
    }
  }

  void stopPlayMusic(int id) => _bindings.stopPlayMusic(_handle, id);

  void pausePlayMusic(int id) => _bindings.pausePlayMusic(_handle, id);

  void resumePlayMusic(int id) => _bindings.resumePlayMusic(_handle, id);

  void setAllMusicVolume(int volume) =>
      _bindings.setAllMusicVolume(_handle, volume);

  void setMusicPublishVolume(int id, int volume) =>
      _bindings.setMusicPublishVolume(_handle, id, volume);

  void setMusicPlayoutVolume(int id, int volume) =>
      _bindings.setMusicPlayoutVolume(_handle, id, volume);

  void setMusicPitch(int id, double pitch) =>
      _bindings.setMusicPitch(_handle, id, pitch);

  void setMusicSpeedRate(int id, double rate) =>
      _bindings.setMusicSpeedRate(_handle, id, rate);

  int getMusicCurrentPosInMS(int id) =>
      _bindings.getCurrentPosInMs(_handle, id);

  int getMusicDurationInMS(String path) {
    final pathPtr = path.toNativeUtf8().cast<ffi.Char>();
    try {
      return _bindings.getMusicDurationInMs(_handle, pathPtr);
    } finally {
      calloc.free(pathPtr);
    }
  }

  void seekMusicToPosInTime(int id, int pts) =>
      _bindings.seekMusicToPosInTime(_handle, id, pts);

  void setMusicScratchSpeedRate(int id, double scratchSpeedRate) =>
      _bindings.setMusicScratchSpeedRate(_handle, id, scratchSpeedRate);

  void setPreloadObserver(TXMusicPreloadObserver? observer) {
    final existing = _preloadObserver;
    _preloadObserver = null;
    if (existing != null) {
      _bindings.setPreloadObserver(_handle, ffi.nullptr);
      _destroyPreloadObserver();
    }
    if (observer == null) {
      return;
    }

    _ensureEventPort();
    final handle = _observerBindings.createMusicPreloadObserver(_handle);
    if (handle == ffi.nullptr) {
      return;
    }
    _preloadObserver = observer;
    _preloadObserverHandle = handle;
    _bindings.setPreloadObserver(_handle, handle);
  }

  void preloadMusic(AudioMusicParam musicParam) {
    final p = _buildMusicParam(musicParam);
    try {
      _bindings.preloadMusic(_handle, p.ref);
    } finally {
      calloc.free(p.ref.path);
      calloc.free(p);
    }
  }

  int getMusicTrackCount(int id) => _bindings.getMusicTrackCount(_handle, id);

  void setMusicTrack(int id, int trackIndex) =>
      _bindings.setMusicTrack(_handle, id, trackIndex);

  ffi.Pointer<tx_audio_music_param_t> _buildMusicParam(AudioMusicParam p) {
    final param = calloc<tx_audio_music_param_t>();
    param.ref.id = p.id;
    param.ref.path = p.path.toNativeUtf8().cast<ffi.Char>();
    param.ref.loop_count = p.loopCount;
    param.ref.publish = p.publish ? 1 : 0;
    param.ref.is_short_file = p.isShortFile ? 1 : 0;
    param.ref.start_time_ms = p.startTimeMS;
    param.ref.end_time_ms = p.endTimeMS;
    return param;
  }

  void dispose() => disposeAll();

  void disposeAll() {
    try {
      for (final musicId in _musicObservers.keys.toList()) {
        _bindings.setMusicObserver(_handle, musicId, ffi.nullptr);
        _destroyMusicPlayObserver(musicId);
      }
      _musicObservers.clear();
      if (_preloadObserver != null) {
        _bindings.setPreloadObserver(_handle, ffi.nullptr);
        _preloadObserver = null;
        _destroyPreloadObserver();
      }
      _eventPort?.close();
      _eventPort = null;
    } finally {
      _handle = ffi.nullptr;
    }
  }
}
