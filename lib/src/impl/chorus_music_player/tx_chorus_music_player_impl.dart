import 'dart:collection';

import 'package:tencent_rtc_sdk/src/api/chorus_music_player.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/bindings/chorus_music_player/tx_chorus_music_player_native.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_cloud_native.dart';

class ChorusMusicPlayerImpl implements ChorusMusicPlayer {
  ChorusMusicPlayerImpl(String roomId)
      : _native = TXChorusMusicPlayerNative.create(
            TRTCCloudNative.sharedInstanceNativePointer, roomId);

  final TXChorusMusicPlayerNative _native;

  final Set<ChorusPlayerEventListener> _listeners =
      LinkedHashSet<ChorusPlayerEventListener>();
  bool _disposed = false;

  /// 快照迭代派发：回调中注册/反注册 listener 安全。
  /// 不做 try/catch 隔离：listener 自身的异常原样上抛，便于客户定位问题。
  void _forEachListener(void Function(ChorusPlayerEventListener l) action) {
    for (final l in Set<ChorusPlayerEventListener>.from(_listeners)) {
      action(l);
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _native.setEvents(null);
    _listeners.clear();
    _native.destroy();
  }

  @override
  void setChorusRole(ChorusRole role, {TRTCParams? trtcParamsForPlayer}) =>
      _native.setChorusRole(role, trtcParamsForPlayer);

  @override
  void loadExternalMusic(ChorusExternalMusicParams params) =>
      _native.loadExternalMusic(params);

  @override
  void start() => _native.start();

  @override
  void stop() => _native.stop();

  @override
  void pause() => _native.pause();

  @override
  void resume() => _native.resume();

  @override
  void seek(int timestampMs) => _native.seek(timestampMs);

  @override
  void switchMusicTrack(ChorusMusicTrack track) =>
      _native.switchMusicTrack(track);

  @override
  void setPlayoutVolume(int volume) => _native.setPlayoutVolume(volume);

  @override
  void setPublishVolume(int volume) => _native.setPublishVolume(volume);

  @override
  void setMusicPitch(double pitch) => _native.setMusicPitch(pitch);

  @override
  void callExperimentalAPI(String jsonStr) =>
      _native.callExperimentalAPI(jsonStr);

  @override
  void addListener(ChorusPlayerEventListener listener) {
    if (_disposed) return;
    _listeners.add(listener);
    if (_listeners.length == 1) {
      _native.setEvents(TXChorusPlayerEvents(
        onChorusError: (errCode, errMsg) {
          _forEachListener((l) => l.onChorusError?.call(errCode, errMsg));
        },
        onChorusRequireLoadMusic: (musicId) {
          _forEachListener((l) => l.onChorusRequireLoadMusic?.call(musicId));
        },
        onChorusMusicLoadProgress: (musicId, progress) {
          _forEachListener((l) => l.onChorusMusicLoadProgress?.call(musicId, progress));
        },
        onChorusMusicLoadSucceed: (musicId) {
          _forEachListener((l) => l.onChorusMusicLoadSucceed?.call(musicId));
        },
        onChorusStarted: () {
          _forEachListener((l) => l.onChorusStarted?.call());
        },
        onChorusPaused: () {
          _forEachListener((l) => l.onChorusPaused?.call());
        },
        onChorusResumed: () {
          _forEachListener((l) => l.onChorusResumed?.call());
        },
        onChorusStopped: () {
          _forEachListener((l) => l.onChorusStopped?.call());
        },
        onMusicProgressUpdated: (progressMs, durationMs) {
          _forEachListener((l) => l.onMusicProgressUpdated?.call(progressMs, durationMs));
        },
      ));
    }
  }

  @override
  void removeListener(ChorusPlayerEventListener listener) {
    if (_disposed) return;
    _listeners.remove(listener);
    if (_listeners.isEmpty) {
      _native.setEvents(null);
    }
  }
}
