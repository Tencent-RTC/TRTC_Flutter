import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'package:tencent_rtc_sdk/src/api/trtc_cloud_video_view.dart';
import 'package:tencent_rtc_sdk/src/impl/flutter_event_bus.dart';
import 'package:tencent_rtc_sdk/src/impl/trtc/trtc_cloud_impl.dart';
import 'package:tencent_rtc_sdk/src/bindings/trtc/trtc_observer_ffi.dart';

class TRTCRenderTextureHandle {
  const TRTCRenderTextureHandle({
    required this.textureId,
    required this.viewId,
  });

  final int textureId;
  final int viewId;
}

const MethodChannel _methodChannel = MethodChannel(
  'trtc_flutter_sdk/main_method_channel',
);

class TRTCCloudVideoViewState extends State<TRTCCloudVideoView> {
  static final Set<int> _viewIds = {};

  static void addViewId(int viewId) {
    _viewIds.add(viewId);
  }

  static void removeViewId(int viewId) {
    _viewIds.remove(viewId);
  }

  static bool containsViewId(int viewId) {
    return _viewIds.contains(viewId);
  }

  bool get _isOhos => Platform.operatingSystem == 'ohos';

  @override
  Widget build(BuildContext context) {
    final useTexture = TRTCCloudImpl.useTextureRender || _isOhos;
    if (useTexture) {
      return TRTCRenderTexture(onViewCreated: widget.onViewCreated);
    }
    return TRTCRenderPlatformView(onViewCreated: widget.onViewCreated);
  }
}

class TRTCRenderPlatformView extends StatefulWidget {
  const TRTCRenderPlatformView({super.key, this.onViewCreated});

  final ValueChanged<int>? onViewCreated;

  @override
  State<TRTCRenderPlatformView> createState() => _TRTCRenderPlatformViewState();
}

class _TRTCRenderPlatformViewState extends State<TRTCRenderPlatformView> {
  static const String _platformViewType = 'trtc_flutter_sdk/platform_view';

  int? _platformViewHandle;

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid) {
      return AndroidView(
        viewType: _platformViewType,
        hitTestBehavior: PlatformViewHitTestBehavior.transparent,
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    } else if (Platform.isIOS) {
      return UiKitView(
        viewType: _platformViewType,
        hitTestBehavior: PlatformViewHitTestBehavior.transparent,
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    }
    return Container(color: Colors.black);
  }

  Future<void> _onPlatformViewCreated(int id) async {
    final handle = await _getPlatformViewHandle(id);
    if (handle == null || handle == 0) return;
    if (!mounted) {
      _releasePlatformViewHandle(handle);
      return;
    }
    _platformViewHandle = handle;
    TRTCCloudVideoViewState.addViewId(handle);
    widget.onViewCreated?.call(handle);
  }

  Future<int?> _getPlatformViewHandle(int viewId) async {
    try {
      return await _methodChannel.invokeMethod<int>(
        'platformView.getPlatformViewHandle',
        {'viewId': viewId},
      );
    } catch (e) {
      return null;
    }
  }

  void _releasePlatformViewHandle(int handle) {
    _methodChannel.invokeMethod('platformView.releasePlatformViewHandle', {
      'handle': handle,
    });
  }

  @override
  void dispose() {
    final handle = _platformViewHandle;
    if (handle != null && handle != 0) {
      TRTCCloudVideoViewState.removeViewId(handle);
      _releasePlatformViewHandle(handle);
    }
    super.dispose();
  }
}

class TRTCVideoViewSnapshot {
  TRTCVideoViewSnapshot._();

  static final Map<int, _TRTCRenderTextureState> _views = {};
  static Future<ui.Image?> capture(int viewId) async {
    final state = _views[viewId];
    if (state == null) return null;
    return state._capture();
  }
}

class TRTCRenderTexture extends StatefulWidget {
  const TRTCRenderTexture({super.key, this.onViewCreated});

  final ValueChanged<int>? onViewCreated;

  @override
  State<TRTCRenderTexture> createState() => _TRTCRenderTextureState();
}

class _TRTCRenderTextureState extends State<TRTCRenderTexture> {
  bool get _isOhos => Platform.operatingSystem == 'ohos';

  final GlobalKey _boundaryKey = GlobalKey();

  int? _viewId;

  int? _textureId;

  double? _frameWidth;
  double? _frameHeight;
  TRTCVideoFillMode _fillMode = TRTCVideoFillMode.fill;

  bool _renderSizeInitialized = false;

  StreamSubscription<Map<String, dynamic>>? _eventSub;

  @override
  void initState() {
    super.initState();
    _initTexture();
  }

  Future<void> _initTexture() async {
    final handle = await _createTexture();
    if (handle == null) return;
    if (!mounted) {
      _destroyTexture(handle.textureId);
      return;
    }

    _textureId = handle.textureId;
    _viewId = handle.viewId;
    TRTCCloudVideoViewState.addViewId(_viewId!);
    TRTCVideoViewSnapshot._views[_viewId!] = this;
    _subscribeRenderEvents();
    if (mounted) setState(() {});
    widget.onViewCreated?.call(_viewId!);
  }

  Future<TRTCRenderTextureHandle?> _createTexture() async {
    final result = await _methodChannel.invokeMethod<Map>(
      'trtcPlugin.createTexture',
    );
    if (result == null) return null;
    final textureId = result['textureId'];
    if (textureId is! int) return null;

    if (_isOhos) {
      final surfaceId = result['surfaceId'];
      if (surfaceId is! int) return null;
      return TRTCRenderTextureHandle(textureId: textureId, viewId: surfaceId);
    }
    final rendererCreated = await _methodChannel.invokeMethod<bool>(
      'trtcPlugin.createVideoRenderer',
      {'textureId': textureId},
    );
    if (rendererCreated != true) {
      await _methodChannel.invokeMethod('trtcPlugin.destroyTexture', {
        'textureId': textureId,
      });
      return null;
    }
    return TRTCRenderTextureHandle(textureId: textureId, viewId: textureId);
  }

  void _destroyTexture(int textureId) {
    if (!_isOhos) {
      TRTCObserverFFIBindings.instance.unbindVideoStreamByViewId(textureId);
      _methodChannel
          .invokeMethod('trtcPlugin.destroyVideoRenderer', {
            'textureId': textureId,
          })
          .catchError((Object _) {});
    }
    _methodChannel
        .invokeMethod('trtcPlugin.destroyTexture', {'textureId': textureId})
        .catchError((Object _) {});
  }

  BoxFit _fillModeToBoxFit(TRTCVideoFillMode mode) {
    switch (mode) {
      case TRTCVideoFillMode.fill:
        return BoxFit.cover;
      case TRTCVideoFillMode.fit:
        return BoxFit.contain;
      case TRTCVideoFillMode.scaleFill:
        return BoxFit.fill;
    }
  }

  void _subscribeRenderEvents() {
    if (_viewId == null) return;
    _eventSub = FlutterEventBus.instance
        .on<Map<String, dynamic>>(
          (raw) => raw['type'] == 'trtcPlugin' ? raw : null,
        )
        .listen(_onRenderEvent, onError: (Object _) {});
  }

  void _onRenderEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    if (event['viewId'] != _viewId) return;

    bool changed = false;

    final w = event['width'];
    final h = event['height'];
    if (w is int && h is int && w > 0 && h > 0) {
      final dw = w.toDouble();
      final dh = h.toDouble();
      if (_frameWidth != dw || _frameHeight != dh) {
        _frameWidth = dw;
        _frameHeight = dh;
        changed = true;
      }
    }

    final fillMode = event['fillMode'];
    if (fillMode is int) {
      TRTCVideoFillMode mode;
      try {
        mode = TRTCVideoFillModeExt.fromValue(fillMode);
      } on ArgumentError {
        mode = TRTCVideoFillMode.fill;
      }
      if (mode != _fillMode) {
        _fillMode = mode;
        changed = true;
      }
    }

    if (changed) setState(() {});
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _eventSub = null;
    final id = _viewId;
    final tid = _textureId;
    if (id != null) {
      TRTCCloudVideoViewState.removeViewId(id);
      if (identical(TRTCVideoViewSnapshot._views[id], this)) {
        TRTCVideoViewSnapshot._views.remove(id);
      }
    }
    if (tid != null) {
      _destroyTexture(tid);
    }
    super.dispose();
  }

  Future<ui.Image?> _capture() async {
    if (!mounted || _textureId == null) return null;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;
    final boundaryContext = _boundaryKey.currentContext;
    final renderObject = boundaryContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary || !renderObject.attached) {
      return null;
    }
    if (renderObject.size.isEmpty) return null;
    final pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0;
    return renderObject.toImage(pixelRatio: pixelRatio);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(key: _boundaryKey, child: _buildContent());
  }

  Widget _buildContent() {
    final tid = _textureId;
    if (tid == null) return Container(color: Colors.black);

    final texture = Texture(textureId: tid);

    final w = _frameWidth;
    final h = _frameHeight;
    if (w != null && h != null) {
      return LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
          child: ClipRect(
            child: FittedBox(
              fit: _fillModeToBoxFit(_fillMode),
              clipBehavior: Clip.hardEdge,
              child: SizedBox(width: w, height: h, child: texture),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _syncRenderSize(context, constraints);
        return Container(color: Colors.black, child: texture);
      },
    );
  }

  void _syncRenderSize(BuildContext context, BoxConstraints constraints) {
    if (!_isOhos || _renderSizeInitialized) return;
    if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) return;
    _renderSizeInitialized = true;
    final pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0;
    final width = (constraints.maxWidth * pixelRatio).toInt();
    final height = (constraints.maxHeight * pixelRatio).toInt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tid = _textureId;
      if (mounted && tid != null) {
        _methodChannel
            .invokeMethod('trtcPlugin.setRenderSize', {
              'textureId': tid,
              'width': width,
              'height': height,
            })
            .catchError((Object _) {});
      }
    });
  }
}
