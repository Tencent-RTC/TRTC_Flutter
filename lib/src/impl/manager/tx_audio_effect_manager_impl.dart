import 'dart:ffi' as ffi;

import 'package:tencent_rtc_sdk/src/bindings/manager/tx_audio_effect_manager_native.dart';
import 'package:tencent_rtc_sdk/src/api/tx_audio_effect_manager.dart';

class TXAudioEffectManagerImpl implements TXAudioEffectManager {
  TXAudioEffectManagerImpl._(this._native);

  final TXAudioEffectManagerNative _native;

  static TXAudioEffectManagerImpl create(ffi.Pointer<ffi.Void> handle) =>
      TXAudioEffectManagerImpl._(TXAudioEffectManagerNative.create(handle));

  void dispose() => _native.dispose();

  @override
  void enableVoiceEarMonitor(bool enable) =>
      _native.enableVoiceEarMonitor(enable);

  @override
  void setVoiceEarMonitorVolume(int volume) =>
      _native.setVoiceEarMonitorVolume(volume);

  @override
  void setVoiceReverbType(TXVoiceReverbType type) =>
      _native.setVoiceReverbType(type);

  @override
  void setVoiceChangerType(TXVoiceChangerType type) =>
      _native.setVoiceChangerType(type);

  @override
  void setVoiceCaptureVolume(int volume) => _native.setVoiceCaptureVolume(volume);

  @override
  void setVoicePitch(double pitch) => _native.setVoicePitch(pitch);

  @override
  void setMusicObserver(int musicId, TXMusicPlayObserver? observer) =>
      _native.setMusicObserver(musicId, observer);

  @override
  void startPlayMusic(AudioMusicParam musicParam) =>
      _native.startPlayMusic(musicParam);

  @override
  void stopPlayMusic(int id) => _native.stopPlayMusic(id);

  @override
  void pausePlayMusic(int id) => _native.pausePlayMusic(id);

  @override
  void resumePlayMusic(int id) => _native.resumePlayMusic(id);

  @override
  void setAllMusicVolume(int volume) => _native.setAllMusicVolume(volume);

  @override
  void setMusicPublishVolume(int id, int volume) =>
      _native.setMusicPublishVolume(id, volume);

  @override
  void setMusicPlayoutVolume(int id, int volume) =>
      _native.setMusicPlayoutVolume(id, volume);

  @override
  void setMusicPitch(int id, double pitch) => _native.setMusicPitch(id, pitch);

  @override
  void setMusicSpeedRate(int id, double rate) =>
      _native.setMusicSpeedRate(id, rate);

  @override
  int getMusicCurrentPosInMS(int id) => _native.getMusicCurrentPosInMS(id);

  @override
  int getMusicDurationInMS(String path) => _native.getMusicDurationInMS(path);

  @override
  void seekMusicToPosInTime(int id, int pts) =>
      _native.seekMusicToPosInTime(id, pts);

  @override
  void setMusicScratchSpeedRate(int id, double scratchSpeedRate) =>
      _native.setMusicScratchSpeedRate(id, scratchSpeedRate);

  @override
  void setPreloadObserver(TXMusicPreloadObserver? observer) =>
      _native.setPreloadObserver(observer);

  @override
  void preloadMusic(AudioMusicParam musicParam) =>
      _native.preloadMusic(musicParam);

  @override
  int getMusicTrackCount(int id) => _native.getMusicTrackCount(id);

  @override
  void setMusicTrack(int id, int trackIndex) => _native.setMusicTrack(id, trackIndex);
}
