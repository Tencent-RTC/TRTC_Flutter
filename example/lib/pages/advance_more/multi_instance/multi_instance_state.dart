import 'package:flutter/foundation.dart';
import 'package:api_example/common/room_id_spec.dart';
import 'package:api_example/debug/generate_test_user_sig.dart';
import 'package:tencent_rtc_sdk/trtc_cloud.dart';

/// 单个远端用户的渲染与媒体状态。
class RemoteUser {
  final String userId;
  int viewId = 0;
  bool videoMuted = false;
  bool audioMuted = false;

  RemoteUser(this.userId);
}

/// 一个房间（主实例或子实例）的运行时状态。
class _RoomData {
  final bool isSub;
  String userId;
  RoomIdSpec roomIdSpec;
  TRTCCloud? cloud;
  TRTCCloudListener? listener;
  String status = 'idle';
  bool entered = false;
  int localViewId = 0;
  final Map<String, RemoteUser> remoteUsers = {};
  bool micMuted = false;
  bool speakerMuted = false;
  bool videoMuted = false;

  _RoomData({
    required this.isSub,
    required this.userId,
    required this.roomIdSpec,
  });
}

/// 多实例多房间测试的状态管理。
///
/// 负责主实例（[TRTCCloud.sharedInstance]）与子实例（[TRTCCloud.createSubCloud]）
/// 的创建、销毁、进房、退出，以及各自麦克风 / 扬声器 / 视频画面的 mute / unmute。
class MultiInstanceState extends ChangeNotifier {
  MultiInstanceState();

  final _RoomData _main =
      _RoomData(isSub: false, userId: '', roomIdSpec: const RoomIdSpec());
  _RoomData? _sub;
  TRTCCloud? _mainCloud;
  bool _disposed = false;

  // ---------- 主实例状态 ----------
  bool get mainCreated => _main.cloud != null;
  bool get mainEntered => _main.entered;
  String get mainStatus => _main.status;
  bool get mainMicMuted => _main.micMuted;
  bool get mainSpeakerMuted => _main.speakerMuted;
  bool get mainVideoMuted => _main.videoMuted;
  List<RemoteUser> get mainRemoteUsers => _main.remoteUsers.values.toList();

  // ---------- 子实例状态 ----------
  bool get subCreated => _sub?.cloud != null;
  bool get subEntered => _sub?.entered ?? false;
  String get subStatus => _sub?.status ?? 'idle';
  bool get subMicMuted => _sub?.micMuted ?? false;
  bool get subSpeakerMuted => _sub?.speakerMuted ?? false;
  bool get subVideoMuted => _sub?.videoMuted ?? false;
  List<RemoteUser> get subRemoteUsers =>
      _sub?.remoteUsers.values.toList() ?? const [];

  // ---------- 主实例生命周期 ----------
  Future<void> createMain(String userId, RoomIdSpec roomIdSpec) async {
    if (_mainCloud != null) return;
    _main.userId = userId;
    _main.roomIdSpec = roomIdSpec;
    _main.status = 'initializing';
    _safeNotify();

    _mainCloud = await TRTCCloud.sharedInstance();
    if (_mainCloud == null) {
      _main.status = 'create failed';
      _safeNotify();
      return;
    }
    _main.cloud = _mainCloud;
    _main.listener = _listenerFor(_main);
    _enterRoom(_main);
    _safeNotify();
  }

  void destroyMain() {
    _teardownAll();
    _main.status = 'destroyed';
    _safeNotify();
  }

  // ---------- 子实例生命周期 ----------
  void createSub(String userId, RoomIdSpec roomIdSpec) {
    final mainCloud = _mainCloud;
    if (mainCloud == null || _sub != null) return;
    final sub = mainCloud.createSubCloud();
    if (sub == null) return;
    _sub = _RoomData(isSub: true, userId: userId, roomIdSpec: roomIdSpec);
    _sub!.cloud = sub;
    _sub!.listener = _listenerFor(_sub!);
    _enterRoom(_sub!);
    _safeNotify();
  }

  void destroySub() {
    final sub = _sub;
    if (sub == null) return;
    _leaveRoom(sub);
    if (_mainCloud != null && sub.cloud != null) {
      _mainCloud!.destroySubCloud(sub.cloud!);
    }
    _sub = null;
    _safeNotify();
  }

  // ---------- 进房 / 退房 ----------
  void _enterRoom(_RoomData room) {
    final cloud = room.cloud;
    if (cloud == null) return;
    room.status = 'entering';
    cloud.registerListener(room.listener!);
    cloud.enterRoom(
        TRTCParams(
          sdkAppId: GenerateTestUserSig.sdkAppId,
          userId: room.userId,
          roomId: room.roomIdSpec.effectiveRoomId,
          strRoomId: room.roomIdSpec.effectiveStrRoomId,
          role: TRTCRoleType.anchor,
          userSig: GenerateTestUserSig.genTestSig(room.userId),
        ),
        TRTCAppScene.videoCall);
    cloud.startLocalAudio(TRTCAudioQuality.speech);
  }

  void _leaveRoom(_RoomData room) {
    final cloud = room.cloud;
    if (cloud == null) return;
    if (room.listener != null) {
      cloud.unRegisterListener(room.listener!);
    }
    cloud.stopAllRemoteView();
    cloud.exitRoom();
    room.remoteUsers.clear();
    room.entered = false;
  }

  void _teardownAll() {
    // 销毁主实例：destroySharedInstance 内部会级联销毁其所有子实例。
    _leaveRoom(_main);
    if (_mainCloud != null) {
      TRTCCloud.destroySharedInstance();
      _mainCloud = null;
    }
    _main.cloud = null;
    _main.listener = null;
    _sub = null;
  }

  TRTCCloudListener _listenerFor(_RoomData room) {
    return TRTCCloudListener(
      onError: (code, msg) {
        room.status = 'error $code: $msg';
        _safeNotify();
      },
      onEnterRoom: (result) {
        if (result > 0) {
          room.entered = true;
          room.status = 'entered';
        } else {
          room.entered = false;
          room.status = 'enter failed: $result';
        }
        _safeNotify();
      },
      onExitRoom: (reason) {
        room.entered = false;
        room.status = 'exited';
        _safeNotify();
      },
      onRemoteUserEnterRoom: (userId) {
        if (!room.remoteUsers.containsKey(userId)) {
          room.remoteUsers[userId] = RemoteUser(userId);
          _safeNotify();
        }
      },
      onRemoteUserLeaveRoom: (userId, reason) {
        room.cloud?.stopRemoteView(userId, TRTCVideoStreamType.big);
        room.remoteUsers.remove(userId);
        _safeNotify();
      },
      onUserVideoAvailable: (userId, available) {
        final user = room.remoteUsers[userId];
        if (user == null) return;
        user.videoMuted = !available;
        final viewId = user.viewId;
        if (viewId != 0) {
          if (available) {
            room.cloud
                ?.startRemoteView(userId, TRTCVideoStreamType.big, viewId);
          } else {
            room.cloud?.stopRemoteView(userId, TRTCVideoStreamType.big);
          }
        }
        _safeNotify();
      },
      onUserAudioAvailable: (userId, available) {
        final user = room.remoteUsers[userId];
        if (user == null) return;
        user.audioMuted = !available;
        _safeNotify();
      },
    );
  }

  // ---------- 视图绑定 ----------
  void setMainLocalViewId(int id) => _setLocalViewId(_main, id);
  void setMainRemoteViewId(String userId, int id) =>
      _setRemoteViewId(_main, userId, id);
  void setSubLocalViewId(int id) => _setLocalViewId(_sub, id);
  void setSubRemoteViewId(String userId, int id) =>
      _setRemoteViewId(_sub, userId, id);

  void _setLocalViewId(_RoomData? room, int id) {
    if (room?.cloud == null) return;
    room!.localViewId = id;
    room.cloud!.startLocalPreview(true, id);
    room.cloud!.muteLocalVideo(TRTCVideoStreamType.big, room.videoMuted);
  }

  void _setRemoteViewId(_RoomData? room, String userId, int id) {
    if (room?.cloud == null) return;
    if (!TRTCCloudVideoView.containsViewId(id)) return;
    final user = room!.remoteUsers[userId];
    if (user == null) return;
    user.viewId = id;
    if (user.videoMuted) {
      room.cloud!.stopRemoteView(userId, TRTCVideoStreamType.big);
    } else {
      room.cloud!.startRemoteView(userId, TRTCVideoStreamType.big, id);
    }
  }

  // ---------- mute / unmute ----------
  void toggleMainMic() {
    _main.micMuted = !_main.micMuted;
    _main.cloud?.muteLocalAudio(_main.micMuted);
    _safeNotify();
  }

  void toggleMainSpeaker() {
    _main.speakerMuted = !_main.speakerMuted;
    _main.cloud?.muteAllRemoteAudio(_main.speakerMuted);
    _safeNotify();
  }

  void toggleMainVideo() {
    _main.videoMuted = !_main.videoMuted;
    _main.cloud?.muteLocalVideo(TRTCVideoStreamType.big, _main.videoMuted);
    _safeNotify();
  }

  void toggleSubMic() {
    final sub = _sub;
    if (sub == null) return;
    sub.micMuted = !sub.micMuted;
    sub.cloud?.muteLocalAudio(sub.micMuted);
    _safeNotify();
  }

  void toggleSubSpeaker() {
    final sub = _sub;
    if (sub == null) return;
    sub.speakerMuted = !sub.speakerMuted;
    sub.cloud?.muteAllRemoteAudio(sub.speakerMuted);
    _safeNotify();
  }

  void toggleSubVideo() {
    final sub = _sub;
    if (sub == null) return;
    sub.videoMuted = !sub.videoMuted;
    sub.cloud?.muteLocalVideo(TRTCVideoStreamType.big, sub.videoMuted);
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _teardownAll();
    super.dispose();
  }
}
