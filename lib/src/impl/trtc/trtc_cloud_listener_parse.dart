import 'dart:convert';
import 'dart:typed_data';

import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_listener.dart';
import 'package:tencent_rtc_sdk/src/api/tx_device_manager.dart';
import 'trtc_image_encoder.dart';

class TRTCCloudListenerParse {
  TRTCCloudListenerParse(this._trtcCloud, this._listeners);

  final Set<TRTCCloudListener> _listeners;
  final int _trtcCloud;

  /// 快照迭代派发：回调中注册/反注册 listener 不会触发 ConcurrentModificationError。
  /// 不做 try/catch 隔离：listener 自身抛出的异常原样上抛，便于客户通过
  /// FlutterError.onError / 崩溃上报定位自己的问题。
  void _forEachListener(void Function(TRTCCloudListener l) action) {
    for (final l in Set<TRTCCloudListener>.from(_listeners)) {
      action(l);
    }
  }

  void handleEvent(String type, Map<String, dynamic> params) {
    switch (type) {
      case 'onError':
        _handleOnError(params);
        break;
      case 'onWarning':
        _handleOnWarning(params);
        break;
      case 'onEnterRoom':
        _handleOnEnterRoom(params);
        break;
      case 'onExitRoom':
        _handleOnExitRoom(params);
        break;
      case 'onSwitchRole':
        _handleOnSwitchRole(params);
        break;
      case 'onSwitchRoom':
        _handleOnSwitchRoom(params);
        break;
      case 'onConnectOtherRoom':
        _handleOnConnectOtherRoom(params);
        break;
      case 'onDisconnectOtherRoom':
        _handleOnDisconnectOtherRoom(params);
        break;
      case 'onRemoteUserEnterRoom':
        _handleOnRemoteUserEnterRoom(params);
        break;
      case 'onRemoteUserLeaveRoom':
        _handleOnRemoteUserLeaveRoom(params);
        break;
      case 'onUserVideoAvailable':
        _handleOnUserVideoAvailable(params);
        break;
      case 'onUserSubStreamAvailable':
        _handleOnUserSubStreamAvailable(params);
        break;
      case 'onUserAudioAvailable':
        _handleOnUserAudioAvailable(params);
        break;
      case 'onFirstVideoFrame':
        _handleOnFirstVideoFrame(params);
        break;
      case 'onFirstAudioFrame':
        _handleOnFirstAudioFrame(params);
        break;
      case 'onSendFirstLocalVideoFrame':
        _handleOnSendFirstLocalVideoFrame(params);
        break;
      case 'onSendFirstLocalAudioFrame':
        _handleOnSendFirstLocalAudioFrame(params);
        break;
      case 'onRemoteVideoStatusUpdated':
        _handleOnRemoteVideoStatusUpdated(params);
        break;
      case 'onRemoteAudioStatusUpdated':
        _handleOnRemoteAudioStatusUpdated(params);
        break;
      case 'onUserVideoSizeChanged':
        _handleOnUserVideoSizeChanged(params);
        break;
      case 'onNetworkQuality':
        _handleOnNetworkQuality(params);
        break;
      case 'onStatistics':
        _handleOnStatistics(params);
        break;
      case 'onConnectionLost':
        _handleOnConnectionLost(params);
        break;
      case 'onTryToReconnect':
        _handleOnTryToReconnect(params);
        break;
      case 'onConnectionRecovery':
        _handleOnConnectionRecovery(params);
        break;
      case 'onCameraDidReady':
        _handleOnCameraDidReady(params);
        break;
      case 'onMicDidReady':
        _handleOnMicDidReady(params);
        break;
      case 'onAudioRouteChanged':
        _handleOnAudioRouteChanged(params);
        break;
      case 'onUserVoiceVolume':
        _handleOnUserVoiceVolume(params);
        break;
      case 'onAudioDeviceCaptureVolumeChanged':
        _handleOnAudioDeviceCaptureVolumeChanged(params);
        break;
      case 'onAudioDevicePlayoutVolumeChanged':
        _handleOnAudioDevicePlayoutVolumeChanged(params);
        break;
      case 'onSystemAudioLoopbackError':
        _handleOnSystemAudioLoopbackError(params);
        break;
      case 'onScreenCaptureStarted':
        _handleOnScreenCaptureStarted(params);
        break;
      case 'onScreenCapturePaused':
        _handleOnScreenCapturePaused(params);
        break;
      case 'onScreenCaptureResumed':
        _handleOnScreenCaptureResumed(params);
        break;
      case 'onScreenCaptureStopped':
        _handleOnScreenCaptureStopped(params);
        break;
      case 'onScreenCaptureCovered':
        _handleOnScreenCaptureCovered(params);
        break;
      case 'onTestMicVolume':
        _handleOnTestMicVolume(params);
        break;
      case 'onTestSpeakerVolume':
        _handleOnTestSpeakerVolume(params);
        break;
      case 'onRecvCustomCmdMsg':
        _handleOnRecvCustomCmdMsg(params);
        break;
      case 'onMissCustomCmdMsg':
        _handleOnMissCustomCmdMsg(params);
        break;
      case 'onRecvSEIMsg':
        _handleOnRecvSEIMsg(params);
        break;
      case 'onStartPublishMediaStream':
        _handleOnStartPublishMediaStream(params);
        break;
      case 'onUpdatePublishMediaStream':
        _handleOnUpdatePublishMediaStream(params);
        break;
      case 'onStopPublishMediaStream':
        _handleOnStopPublishMediaStream(params);
        break;
      case 'onCdnStreamStateChanged':
        _handleOnCdnStreamStateChanged(params);
        break;
      case 'onLocalRecordBegin':
        _handleOnLocalRecordBegin(params);
        break;
      case 'onLocalRecording':
        _handleOnLocalRecording(params);
        break;
      case 'onLocalRecordFragment':
        _handleOnLocalRecordFragment(params);
        break;
      case 'onLocalRecordComplete':
        _handleOnLocalRecordComplete(params);
        break;
      case 'onSpeedTestResult':
        _handleOnSpeedTestResult(params);
        break;
      case 'onSnapshotComplete':
        _handleOnSnapshotComplete(params);
        break;
      case 'onExperimentalEvent':
        _handleOnExperimentalEvent(params);
        break;
    }
  }

  void _handleOnError(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final errMsg = _str(p, 'errMsg');
    _forEachListener((l) => l.onError?.call(errCode, errMsg));
  }

  void _handleOnWarning(Map<String, dynamic> p) {
    final warningCode = _int(p, 'warningCode');
    final warningMsg = _str(p, 'warningMsg');
    _forEachListener((l) => l.onWarning?.call(warningCode, warningMsg));
  }

  void _handleOnEnterRoom(Map<String, dynamic> p) {
    final result = _int(p, 'result');
    _forEachListener((l) => l.onEnterRoom?.call(result));
  }

  void _handleOnExitRoom(Map<String, dynamic> p) {
    final reason = _int(p, 'reason');
    _forEachListener((l) => l.onExitRoom?.call(reason));
  }

  void _handleOnSwitchRole(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final errMsg = _str(p, 'errMsg');
    _forEachListener((l) => l.onSwitchRole?.call(errCode, errMsg));
  }

  void _handleOnSwitchRoom(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final errMsg = _str(p, 'errMsg');
    _forEachListener((l) => l.onSwitchRoom?.call(errCode, errMsg));
  }

  void _handleOnConnectOtherRoom(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final errCode = _int(p, 'errCode');
    final errMsg = _str(p, 'errMsg');
    _forEachListener((l) => l.onConnectOtherRoom?.call(userId, errCode, errMsg));
  }

  void _handleOnDisconnectOtherRoom(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final errMsg = _str(p, 'errMsg');
    _forEachListener((l) => l.onDisconnectOtherRoom?.call(errCode, errMsg));
  }

  void _handleOnRemoteUserEnterRoom(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    _forEachListener((l) => l.onRemoteUserEnterRoom?.call(userId));
  }

  void _handleOnRemoteUserLeaveRoom(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final reason = _int(p, 'reason');
    _forEachListener((l) => l.onRemoteUserLeaveRoom?.call(userId, reason));
  }

  void _handleOnUserVideoAvailable(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final available = _bool(p, 'available');
    _forEachListener((l) => l.onUserVideoAvailable?.call(userId, available));
  }

  void _handleOnUserSubStreamAvailable(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final available = _bool(p, 'available');
    _forEachListener((l) => l.onUserSubStreamAvailable?.call(userId, available));
  }

  void _handleOnUserAudioAvailable(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final available = _bool(p, 'available');
    _forEachListener((l) => l.onUserAudioAvailable?.call(userId, available));
  }

  void _handleOnFirstVideoFrame(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final streamType = _streamTypeFrom(p['streamType']);
    final width = _int(p, 'width');
    final height = _int(p, 'height');
    _forEachListener((l) => l.onFirstVideoFrame?.call(userId, streamType, width, height));
  }

  void _handleOnFirstAudioFrame(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    _forEachListener((l) => l.onFirstAudioFrame?.call(userId));
  }

  void _handleOnSendFirstLocalVideoFrame(Map<String, dynamic> p) {
    final streamType = _streamTypeFrom(p['streamType']);
    _forEachListener((l) => l.onSendFirstLocalVideoFrame?.call(streamType));
  }

  void _handleOnSendFirstLocalAudioFrame(Map<String, dynamic> p) {
    _forEachListener((l) => l.onSendFirstLocalAudioFrame?.call());
  }

  void _handleOnRemoteVideoStatusUpdated(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final streamType = _streamTypeFrom(p['streamType']);
    final status = _avStatusFrom(_int(p, 'status'));
    final reason = _avReasonFrom(_int(p, 'reason'));
    _forEachListener((l) => l.onRemoteVideoStatusUpdated?.call(userId, streamType, status, reason));
  }

  void _handleOnRemoteAudioStatusUpdated(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final status = _avStatusFrom(_int(p, 'status'));
    final reason = _avReasonFrom(_int(p, 'reason'));
    _forEachListener((l) => l.onRemoteAudioStatusUpdated?.call(userId, status, reason));
  }

  void _handleOnUserVideoSizeChanged(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final streamType = _streamTypeFrom(p['streamType']);
    final newWidth = _int(p, 'newWidth');
    final newHeight = _int(p, 'newHeight');
    _forEachListener((l) => l.onUserVideoSizeChanged?.call(userId, streamType, newWidth, newHeight));
  }

  void _handleOnNetworkQuality(Map<String, dynamic> p) {
    final localQuality = _qualityInfoFrom(p['localQuality']);
    final remoteRaw = p['remoteQuality'];
    final remoteQuality = <TRTCQualityInfo>[];
    for (final v in _asList(remoteRaw)) {
      remoteQuality.add(_qualityInfoFrom(v));
    }
    _forEachListener((l) => l.onNetworkQuality?.call(localQuality, remoteQuality));
  }

  void _handleOnStatistics(Map<String, dynamic> p) {
    final statistics = _statisticsFrom(_str(p, 'statistics'));
    _forEachListener((l) => l.onStatistics?.call(statistics));
  }

  void _handleOnConnectionLost(Map<String, dynamic> p) {
    _forEachListener((l) => l.onConnectionLost?.call());
  }

  void _handleOnTryToReconnect(Map<String, dynamic> p) {
    _forEachListener((l) => l.onTryToReconnect?.call());
  }

  void _handleOnConnectionRecovery(Map<String, dynamic> p) {
    _forEachListener((l) => l.onConnectionRecovery?.call());
  }

  void _handleOnCameraDidReady(Map<String, dynamic> p) {
    _forEachListener((l) => l.onCameraDidReady?.call());
  }

  void _handleOnMicDidReady(Map<String, dynamic> p) {
    _forEachListener((l) => l.onMicDidReady?.call());
  }

  void _handleOnAudioRouteChanged(Map<String, dynamic> p) {
    final newRoute = _audioRouteFrom(_int(p, 'newRoute'));
    final oldRoute = _audioRouteFrom(_int(p, 'oldRoute'));
    _forEachListener((l) => l.onAudioRouteChanged?.call(newRoute, oldRoute));
  }

  void _handleOnUserVoiceVolume(Map<String, dynamic> p) {
    final raw = p['userVolumes'];
    final totalVolume = _int(p, 'totalVolume');
    final userVolumes = <TRTCVolumeInfo>[];
    for (final item in _asList(raw)) {
      if (item is Map) {
        userVolumes.add(TRTCVolumeInfo(
          userId: (item['userId'] as String?) ?? '',
          volume: (item['volume'] as num?)?.toInt() ?? -1,
          vad: (item['vad'] as num?)?.toInt() ?? -1,
          pitch: (item['pitch'] as num?)?.toDouble() ?? -1,
          spectrumData: (item['spectrumData'] as List?)
              ?.map((e) => (e as num).toDouble())
              .toList(),
        ));
      }
    }
    _forEachListener((l) => l.onUserVoiceVolume?.call(userVolumes, totalVolume));
  }

  void _handleOnAudioDeviceCaptureVolumeChanged(Map<String, dynamic> p) {
    final volume = _int(p, 'volume');
    final muted = _bool(p, 'muted');
    _forEachListener((l) => l.onAudioDeviceCaptureVolumeChanged?.call(volume, muted));
  }

  void _handleOnAudioDevicePlayoutVolumeChanged(Map<String, dynamic> p) {
    final volume = _int(p, 'volume');
    final muted = _bool(p, 'muted');
    _forEachListener((l) => l.onAudioDevicePlayoutVolumeChanged?.call(volume, muted));
  }

  void _handleOnSystemAudioLoopbackError(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    _forEachListener((l) => l.onSystemAudioLoopbackError?.call(errCode));
  }

  void _handleOnScreenCaptureStarted(Map<String, dynamic> p) {
    _forEachListener((l) => l.onScreenCaptureStarted?.call());
  }

  void _handleOnScreenCapturePaused(Map<String, dynamic> p) {
    final reason = _int(p, 'reason');
    _forEachListener((l) => l.onScreenCapturePaused?.call(reason));
  }

  void _handleOnScreenCaptureResumed(Map<String, dynamic> p) {
    final reason = _int(p, 'reason');
    _forEachListener((l) => l.onScreenCaptureResumed?.call(reason));
  }

  void _handleOnScreenCaptureStopped(Map<String, dynamic> p) {
    final reason = _int(p, 'reason');
    _forEachListener((l) => l.onScreenCaptureStopped?.call(reason));
  }

  void _handleOnScreenCaptureCovered(Map<String, dynamic> p) {
    _forEachListener((l) => l.onScreenCaptureCovered?.call());
  }

  void _handleOnTestMicVolume(Map<String, dynamic> p) {
    final volume = _int(p, 'volume');
    _forEachListener((l) => l.onTestMicVolume?.call(volume));
  }

  void _handleOnTestSpeakerVolume(Map<String, dynamic> p) {
    final volume = _int(p, 'volume');
    _forEachListener((l) => l.onTestSpeakerVolume?.call(volume));
  }

  void _handleOnRecvCustomCmdMsg(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final cmdId = _int(p, 'cmdId');
    final seq = _int(p, 'seq');
    final message = utf8.decode(_bytesFromBase64(p['message']));
    _forEachListener((l) => l.onRecvCustomCmdMsg?.call(userId, cmdId, seq, message));
  }

  void _handleOnMissCustomCmdMsg(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final cmdId = _int(p, 'cmdId');
    final errCode = _int(p, 'errCode');
    final missed = _int(p, 'missed');
    _forEachListener((l) => l.onMissCustomCmdMsg?.call(userId, cmdId, errCode, missed));
  }

  void _handleOnRecvSEIMsg(Map<String, dynamic> p) {
    final userId = _str(p, 'userId');
    final message = utf8.decode(_bytesFromBase64(p['message']));
    _forEachListener((l) => l.onRecvSEIMsg?.call(userId, message));
  }

  void _handleOnStartPublishMediaStream(Map<String, dynamic> p) {
    final taskId = _str(p, 'taskId');
    final code = _int(p, 'code');
    final message = _str(p, 'message');
    final extraInfo = _str(p, 'extraInfo');
    _forEachListener((l) => l.onStartPublishMediaStream?.call(taskId, code, message, extraInfo));
  }

  void _handleOnUpdatePublishMediaStream(Map<String, dynamic> p) {
    final taskId = _str(p, 'taskId');
    final code = _int(p, 'code');
    final message = _str(p, 'message');
    final extraInfo = _str(p, 'extraInfo');
    _forEachListener((l) => l.onUpdatePublishMediaStream?.call(taskId, code, message, extraInfo));
  }

  void _handleOnStopPublishMediaStream(Map<String, dynamic> p) {
    final taskId = _str(p, 'taskId');
    final code = _int(p, 'code');
    final message = _str(p, 'message');
    final extraInfo = _str(p, 'extraInfo');
    _forEachListener((l) => l.onStopPublishMediaStream?.call(taskId, code, message, extraInfo));
  }

  void _handleOnCdnStreamStateChanged(Map<String, dynamic> p) {
    final cdnUrl = _str(p, 'cdnUrl');
    final status = _int(p, 'status');
    final code = _int(p, 'code');
    final msg = _str(p, 'msg');
    final extraInfo = _str(p, 'extraInfo');
    _forEachListener((l) => l.onCdnStreamStateChanged?.call(cdnUrl, status, code, msg, extraInfo));
  }

  void _handleOnLocalRecordBegin(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final storagePath = _str(p, 'storagePath');
    _forEachListener((l) => l.onLocalRecordBegin?.call(errCode, storagePath));
  }

  void _handleOnLocalRecording(Map<String, dynamic> p) {
    final duration = _int(p, 'duration');
    final storagePath = _str(p, 'storagePath');
    _forEachListener((l) => l.onLocalRecording?.call(duration, storagePath));
  }

  void _handleOnLocalRecordFragment(Map<String, dynamic> p) {
    final storagePath = _str(p, 'storagePath');
    _forEachListener((l) => l.onLocalRecordFragment?.call(storagePath));
  }

  void _handleOnLocalRecordComplete(Map<String, dynamic> p) {
    final errCode = _int(p, 'errCode');
    final storagePath = _str(p, 'storagePath');
    _forEachListener((l) => l.onLocalRecordComplete?.call(errCode, storagePath));
  }

  void _handleOnSpeedTestResult(Map<String, dynamic> p) {
    final result = _speedTestResultFrom(_str(p, 'result'));
    _forEachListener((l) => l.onSpeedTestResult?.call(result));
  }

  Future<void> _handleOnSnapshotComplete(Map<String, dynamic> p) async {
    final userId = _str(p, 'userId');
    final streamType = _int(p, 'streamType');
    final width = _int(p, 'width');
    final height = _int(p, 'height');
    final data = _bytesFromBase64(p['data']);
    final pixelFormat = _int(p, 'pixelFormat');
    final param = TRTCImageEncoder.instance.consumeSnapshotRequest(
      _trtcCloud,
      userId: userId,
      streamType: streamType,
    );
    try {
      final result = await TRTCImageEncoder.instance.saveSnapshot(
        data,
        width,
        height,
        pixelFormat: pixelFormat,
        path: param?.path,
      );
      emitSnapshotComplete(userId, result.path, result.errCode, result.errMsg);
    } catch (e) {
      emitSnapshotComplete(userId, '', TRTCSnapshotErrorCode.ioError,
          'save snapshot failed: $e');
    }
  }

  void emitSnapshotComplete(
      String userId, String path, int errCode, String errMsg) {
    _forEachListener((l) => l.onSnapshotComplete?.call(userId, path, errCode, errMsg));
  }

  void _handleOnExperimentalEvent(Map<String, dynamic> p) {
    final eventName = _str(p, 'eventName');
    final params = _str(p, 'params');
    _forEachListener((l) => l.onExperimentalEvent?.call(eventName, params));
  }

  int _int(Map<String, dynamic> p, String key) =>
      (p[key] as num?)?.toInt() ?? 0;

  bool _bool(Map<String, dynamic> p, String key) => p[key] as bool? ?? false;

  String _str(Map<String, dynamic> p, String key) => p[key] as String? ?? '';

  List<dynamic> _asList(dynamic v) {
    if (v is List) return v;
    if (v is String && v.isNotEmpty) {
      try {
        final decoded = jsonDecode(v);
        if (decoded is List) return decoded;
      } catch (_) {}
    }
    return const [];
  }

  Uint8List _bytesFromBase64(dynamic v) {
    if (v is String && v.isNotEmpty) {
      try {
        return base64Decode(v);
      } catch (_) {}
    }
    return Uint8List(0);
  }

  TRTCAVStatusType _avStatusFrom(int v) {
    for (final e in TRTCAVStatusType.values) {
      if (e.value() == v) return e;
    }
    return TRTCAVStatusType.stopped;
  }

  TRTCAVStatusChangeReason _avReasonFrom(int v) {
    for (final e in TRTCAVStatusChangeReason.values) {
      if (e.value() == v) return e;
    }
    return TRTCAVStatusChangeReason.internal;
  }

  TRTCQuality _qualityFrom(dynamic v) {
    int val = 0;
    if (v is num) {
      val = v.toInt();
    } else if (v is String) {
      val = int.tryParse(v.trim()) ?? 0;
    }
    for (final e in TRTCQuality.values) {
      if (e.value() == val) return e;
    }
    return TRTCQuality.unknown;
  }

  TRTCVideoStreamType _streamTypeFrom(dynamic v) {
    int val = 0;
    if (v is num) {
      val = v.toInt();
    } else if (v is String) {
      val = int.tryParse(v.trim()) ?? 0;
    }
    for (final e in TRTCVideoStreamType.values) {
      if (e.value() == val) return e;
    }
    return TRTCVideoStreamType.big;
  }

  TXAudioRoute _audioRouteFrom(int v) {
    for (final e in TXAudioRoute.values) {
      if (e.value() == v) return e;
    }
    return TXAudioRoute.unknown;
  }

  TRTCSpeedTestResult _speedTestResultFrom(String json) {
    if (json.isEmpty) return TRTCSpeedTestResult();
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return TRTCSpeedTestResult();
      return TRTCSpeedTestResult(
        success: decoded['success'] as bool? ?? false,
        errMsg: (decoded['errMsg'] as String?) ?? '',
        ip: (decoded['ip'] as String?) ?? '',
        quality: _qualityFrom(decoded['quality']),
        upLostRate: (decoded['upLostRate'] as num?)?.toDouble() ?? 0.0,
        downLostRate: (decoded['downLostRate'] as num?)?.toDouble() ?? 0.0,
        rtt: (decoded['rtt'] as num?)?.toInt() ?? 0,
        availableUpBandwidth:
            (decoded['availableUpBandwidth'] as num?)?.toInt() ?? 0,
        availableDownBandwidth:
            (decoded['availableDownBandwidth'] as num?)?.toInt() ?? 0,
        upJitter: (decoded['upJitter'] as num?)?.toInt() ?? 0,
        downJitter: (decoded['downJitter'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return TRTCSpeedTestResult();
    }
  }

  TRTCQualityInfo _qualityInfoFrom(dynamic v) {
    if (v is List) v = v.isNotEmpty ? v.first : null;
    if (v is Map) {
      return TRTCQualityInfo(
        userId: (v['userId'] as String?) ?? '',
        quality: _qualityFrom(v['quality']),
      );
    }
    return TRTCQualityInfo(userId: '', quality: TRTCQuality.unknown);
  }

  TRTCStatistics _statisticsFrom(String json) {
    if (json.isEmpty) return TRTCStatistics();
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return TRTCStatistics();
      return TRTCStatistics(
        appCpu: _intOf(decoded, 'appCpu'),
        systemCpu: _intOf(decoded, 'systemCpu'),
        upLoss: _intOf(decoded, 'upLoss'),
        downLoss: _intOf(decoded, 'downLoss'),
        rtt: _intOf(decoded, 'rtt'),
        gatewayRtt: _intOf(decoded, 'gatewayRtt'),
        sentBytes: _intOf(decoded, 'sentBytes'),
        receivedBytes: _intOf(decoded, 'receivedBytes'),
        localStatisticsArray:
            _localStatsFrom(decoded['localStatisticsArray']),
        remoteStatisticsArray:
            _remoteStatsFrom(decoded['remoteStatisticsArray']),
      );
    } catch (_) {
      return TRTCStatistics();
    }
  }

  List<TRTCLocalStatistics> _localStatsFrom(dynamic v) {
    final list = <TRTCLocalStatistics>[];
    for (final item in _asList(v)) {
      if (item is! Map) continue;
      list.add(TRTCLocalStatistics(
        width: _intOf(item, 'width'),
        height: _intOf(item, 'height'),
        frameRate: _intOf(item, 'frameRate'),
        videoBitrate: _intOf(item, 'videoBitrate'),
        audioSampleRate: _intOf(item, 'audioSampleRate'),
        audioBitrate: _intOf(item, 'audioBitrate'),
        streamType: _streamTypeFrom(item['streamType']),
        audioCaptureState: _intOf(item, 'audioCaptureState'),
      ));
    }
    return list;
  }

  List<TRTCRemoteStatistics> _remoteStatsFrom(dynamic v) {
    final list = <TRTCRemoteStatistics>[];
    for (final item in _asList(v)) {
      if (item is! Map) continue;
      list.add(TRTCRemoteStatistics(
        userId: (item['userId'] as String?) ?? '',
        audioPacketLoss: _intOf(item, 'audioPacketLoss'),
        videoPacketLoss: _intOf(item, 'videoPacketLoss'),
        width: _intOf(item, 'width'),
        height: _intOf(item, 'height'),
        frameRate: _intOf(item, 'frameRate'),
        videoBitrate: _intOf(item, 'videoBitrate'),
        audioSampleRate: _intOf(item, 'audioSampleRate'),
        audioBitrate: _intOf(item, 'audioBitrate'),
        jitterBufferDelay: _intOf(item, 'jitterBufferDelay'),
        point2PointDelay: _intOf(item, 'point2PointDelay'),
        audioTotalBlockTime: _intOf(item, 'audioTotalBlockTime'),
        audioBlockRate: _intOf(item, 'audioBlockRate'),
        videoTotalBlockTime: _intOf(item, 'videoTotalBlockTime'),
        videoBlockRate: _intOf(item, 'videoBlockRate'),
        finalLoss: _intOf(item, 'finalLoss'),
        remoteNetworkUplinkLoss: _intOf(item, 'remoteNetworkUplinkLoss'),
        remoteNetworkRTT: _intOf(item, 'remoteNetworkRTT'),
        streamType: _streamTypeFrom(item['streamType']),
      ));
    }
    return list;
  }

  int _intOf(Map<dynamic, dynamic> m, String key) {
    final v = m[key];
    if (v is num) return v.toInt();
    return -1;
  }
}
