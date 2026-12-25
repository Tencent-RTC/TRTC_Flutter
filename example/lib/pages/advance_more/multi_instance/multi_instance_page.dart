import 'package:api_example/common/room_id_spec.dart';
import 'package:api_example/common/room_input_prefs.dart';
import 'package:api_example/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tencent_rtc_sdk/trtc_cloud.dart';
import 'multi_instance_state.dart';

/// 多实例多房间测试界面。
///
/// 同一窗口同时显示主房间与子房间的渲染画面，并支持创建 / 销毁主实例、
/// 子实例，以及分别开关麦克风、扬声器、视频画面的 mute / unmute。
class MultiInstancePage extends StatefulWidget {
  const MultiInstancePage({Key? key}) : super(key: key);

  @override
  State<MultiInstancePage> createState() => _MultiInstancePageState();
}

class _MultiInstancePageState extends State<MultiInstancePage> {
  final MultiInstanceState _state = MultiInstanceState();

  late final TextEditingController _mainUserIdCtrl;
  late final TextEditingController _mainRoomIdCtrl;
  late final TextEditingController _subUserIdCtrl;
  late final TextEditingController _subRoomIdCtrl;

  @override
  void initState() {
    super.initState();
    final mainUserId = RoomInputPrefs.lastUserId;
    final mainRoomId = RoomInputPrefs.lastStrRoomId;
    _mainUserIdCtrl = TextEditingController(text: mainUserId);
    _mainRoomIdCtrl = TextEditingController(text: mainRoomId);
    _subUserIdCtrl = TextEditingController(text: 'sub_$mainUserId');
    _subRoomIdCtrl = TextEditingController(text: '${mainRoomId}_sub');
    // 子房间号始终跟随主房间号：默认在主房间号后追加 _sub。
    _mainRoomIdCtrl.addListener(_syncSubRoomId);
  }

  void _syncSubRoomId() {
    final mainRoom = _mainRoomIdCtrl.text.trim();
    final next = mainRoom.isEmpty ? '' : '${mainRoom}_sub';
    if (_subRoomIdCtrl.text != next) {
      _subRoomIdCtrl.text = next;
    }
  }

  @override
  void dispose() {
    _mainUserIdCtrl.dispose();
    _mainRoomIdCtrl.dispose();
    _subUserIdCtrl.dispose();
    _subRoomIdCtrl.dispose();
    _state.dispose();
    super.dispose();
  }

  RoomIdSpec _mainRoomSpec() =>
      RoomIdSpec(strRoomId: _mainRoomIdCtrl.text.trim());
  RoomIdSpec _subRoomSpec() => RoomIdSpec(strRoomId: _subRoomIdCtrl.text.trim());

  void _createMain() {
    final userId = _mainUserIdCtrl.text.trim();
    final roomId = _mainRoomIdCtrl.text.trim();
    if (userId.isEmpty || roomId.isEmpty) return;
    // 与其他测试页一致：持久化最近使用的主实例 User ID / 房间号。
    RoomInputPrefs.saveUserId(userId);
    RoomInputPrefs.saveStrRoomId(roomId);
    _state.createMain(userId, _mainRoomSpec());
  }

  void _createSub() {
    final userId = _subUserIdCtrl.text.trim();
    if (userId.isEmpty || _subRoomIdCtrl.text.trim().isEmpty) return;
    _state.createSub(userId, _subRoomSpec());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ChangeNotifierProvider.value(
      value: _state,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.multiInstanceTitle)),
        body: SafeArea(
          child: Column(
            children: [
              _buildConfigSection(l10n),
              const Divider(height: 1),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: _buildRoomPanel(isMain: true)),
                    const Divider(height: 1),
                    Expanded(child: _buildRoomPanel(isMain: false)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfigSection(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _input(_mainUserIdCtrl, l10n.userIdLabel)),
              const SizedBox(width: 8),
              Expanded(child: _input(_mainRoomIdCtrl, l10n.roomNumberLabel)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _input(_subUserIdCtrl, '${l10n.userIdLabel} (Sub)'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _input(_subRoomIdCtrl, '${l10n.roomNumberLabel} (Sub)'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _input(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }

  Widget _buildRoomPanel({required bool isMain}) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<MultiInstanceState>(
      builder: (context, state, child) {
        final created = isMain ? state.mainCreated : state.subCreated;
        final status = isMain ? state.mainStatus : state.subStatus;
        final title = isMain ? l10n.mainRoom : l10n.subRoom;
        final micMuted = isMain ? state.mainMicMuted : state.subMicMuted;
        final speakerMuted =
            isMain ? state.mainSpeakerMuted : state.subSpeakerMuted;
        final videoMuted = isMain ? state.mainVideoMuted : state.subVideoMuted;
        final remoteUsers =
            isMain ? state.mainRemoteUsers : state.subRemoteUsers;

        return Container(
          color: isMain ? const Color(0xFFE8F0FE) : const Color(0xFFFDE8E8),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                child: Row(
                  children: [
                    Icon(isMain ? Icons.home : Icons.people_alt, size: 18),
                    const SizedBox(width: 6),
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    TextButton(
                      onPressed: created
                          ? null
                          : () {
                              if (isMain) {
                                _createMain();
                              } else {
                                _createSub();
                              }
                            },
                      child: Text(isMain
                          ? l10n.createMainInstance
                          : l10n.createSubInstance),
                    ),
                    TextButton(
                      onPressed: created
                          ? () {
                              if (isMain) {
                                _state.destroyMain();
                              } else {
                                _state.destroySub();
                              }
                            }
                          : null,
                      child: Text(isMain
                          ? l10n.destroyMainInstance
                          : l10n.destroySubInstance),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: created
                    ? _buildVideoRow(isMain, remoteUsers)
                    : _emptyView(l10n),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _toggleButton(
                      icon: micMuted ? Icons.mic_off : Icons.mic,
                      label: l10n.microphone,
                      active: !micMuted,
                      onPressed: created
                          ? () {
                              if (isMain) {
                                _state.toggleMainMic();
                              } else {
                                _state.toggleSubMic();
                              }
                            }
                          : null,
                    ),
                    _toggleButton(
                      icon: speakerMuted ? Icons.volume_off : Icons.volume_up,
                      label: l10n.speaker,
                      active: !speakerMuted,
                      onPressed: created
                          ? () {
                              if (isMain) {
                                _state.toggleMainSpeaker();
                              } else {
                                _state.toggleSubSpeaker();
                              }
                            }
                          : null,
                    ),
                    _toggleButton(
                      icon: videoMuted ? Icons.videocam_off : Icons.videocam,
                      label: l10n.videoLabel,
                      active: !videoMuted,
                      onPressed: created
                          ? () {
                              if (isMain) {
                                _state.toggleMainVideo();
                              } else {
                                _state.toggleSubVideo();
                              }
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyView(AppLocalizations l10n) {
    return Center(
      child: Text(l10n.notInRoom, style: const TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildVideoRow(bool isMain, List<RemoteUser> remoteUsers) {
    final l10n = AppLocalizations.of(context)!;
    final suffix = isMain ? '(M)' : '(S)';
    final prefix = isMain ? 'main' : 'sub';
    final tiles = <Widget>[
      _videoTile(
        key: ValueKey('${prefix}_local'),
        label: '${l10n.localPreview} $suffix',
        muted: false,
        onViewCreated: (id) => isMain
            ? _state.setMainLocalViewId(id)
            : _state.setSubLocalViewId(id),
      ),
      ...remoteUsers.map(
        (user) => _videoTile(
          key: ValueKey('${prefix}_remote_${user.userId}'),
          label: user.userId,
          muted: user.videoMuted,
          onViewCreated: (id) => isMain
              ? _state.setMainRemoteViewId(user.userId, id)
              : _state.setSubRemoteViewId(user.userId, id),
        ),
      ),
    ];

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: tiles.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, index) => tiles[index],
    );
  }

  Widget _videoTile({
    Key? key,
    required String label,
    required bool muted,
    required ValueChanged<int> onViewCreated,
  }) {
    return Container(
      key: key,
      width: 120,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          TRTCCloudVideoView(onViewCreated: onViewCreated),
          Positioned(
            left: 6,
            right: 6,
            bottom: 4,
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
          if (muted)
            const Positioned(
              top: 4,
              right: 4,
              child: Icon(Icons.videocam_off, color: Colors.white, size: 14),
            ),
        ],
      ),
    );
  }

  Widget _toggleButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback? onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon),
          color: active ? Colors.blue : Colors.grey,
        ),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
