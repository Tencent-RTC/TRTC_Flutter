import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import 'package:tencent_rtc_sdk/src/api/trtc_cloud_def.dart';
import 'trtc_cloud_video_view_impl.dart';

class TRTCSnapshotErrorCode {
  TRTCSnapshotErrorCode._();
  static const int success = 0;
  static const int invalidParameter = -6001;
  static const int permissionDenied = -6002;
  static const int fileNotExist = -6101;
  static const int isDirectory = -6102;
  static const int fileAlreadyExists = -6103;
  static const int storageUnmounted = -6104;
  static const int parentDirCreateFail = -6105;
  static const int ioError = -6106;
  static const int emptyData = -6201;
  static const int invalidImageData = -6202;
  static const int zeroSizeImage = -6203;
  static const int unsupportedFormat = -6204;
}

const int _kPixelFormatI420 = 1;
const int _kPixelFormatBgra32 = 3;
const int _kPixelFormatNv21 = 4;
const int _kPixelFormatRgba32 = 5;

const int _kJpegQuality = 80;

typedef TRTCImageWriteResult = ({String path, int errCode, String errMsg});

typedef TRTCSnapshotEncodedImage = ({
  Uint8List bytes,
  int errCode,
  String errMsg
});

class SnapshotParam {
  SnapshotParam({
    required this.userId,
    required this.streamType,
    required this.path,
    required this.createdAt,
  });

  final String userId;
  final int streamType;
  final String? path;
  final DateTime createdAt;

  bool get isExpired =>
      DateTime.now().difference(createdAt) > TRTCImageEncoder._requestTimeout;
}

class TRTCImageEncoder {
  TRTCImageEncoder._();

  static final TRTCImageEncoder instance = TRTCImageEncoder._();

  static const int pixelFormatI420 = _kPixelFormatI420;
  static const int pixelFormatBgra32 = _kPixelFormatBgra32;
  static const int pixelFormatNv21 = _kPixelFormatNv21;
  static const int pixelFormatRgba32 = _kPixelFormatRgba32;

  static const MethodChannel _methodChannel =
      MethodChannel('trtc_flutter_sdk/main_method_channel');

  static const Duration _requestTimeout = Duration(seconds: 10);

  final Map<String, int> _boundViewIds = {};
  final Map<int, List<SnapshotParam>> _snapshotParams = {};

  void bindView(int trtcCloud, int viewId,
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    final key = renderKey(trtcCloud, userId, streamType);
    _boundViewIds.removeWhere((_, v) => v == viewId);
    _boundViewIds[key] = viewId;
  }

  void unbindView(int trtcCloud,
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    _boundViewIds.remove(renderKey(trtcCloud, userId, streamType));
  }

  void removeView(int trtcCloud, int viewId,
      {String? userId,
      TRTCVideoStreamType streamType = TRTCVideoStreamType.big}) {
    final key = renderKey(trtcCloud, userId, streamType);
    if (_boundViewIds[key] == viewId) _boundViewIds.remove(key);
  }

  void clearInstance(int trtcCloud) {
    final prefix = '$trtcCloud|';
    _boundViewIds.removeWhere((k, _) => k.startsWith(prefix));
    _snapshotParams.remove(trtcCloud);
  }

  int? getViewId(
      int trtcCloud, String? userId, TRTCVideoStreamType streamType) {
    final viewId = _boundViewIds[renderKey(trtcCloud, userId, streamType)];
    if (viewId != null) return viewId;
    if (streamType == TRTCVideoStreamType.sub) return null;
    final fallback = streamType == TRTCVideoStreamType.big
        ? TRTCVideoStreamType.small
        : TRTCVideoStreamType.big;
    return _boundViewIds[renderKey(trtcCloud, userId, fallback)];
  }

  String renderKey(
          int trtcCloud, String? userId, TRTCVideoStreamType streamType) =>
      '$trtcCloud|${userId ?? ''}|${streamType.value()}';

  void addSnapshotRequest(
    int trtcCloud, {
    required String userId,
    required TRTCVideoStreamType streamType,
    String? path,
  }) {
    final list = _snapshotParams.putIfAbsent(trtcCloud, () => []);
    list.removeWhere((param) => param.isExpired);
    list.add(SnapshotParam(
      userId: userId,
      streamType: streamType.value(),
      path: path,
      createdAt: DateTime.now(),
    ));
  }

  SnapshotParam? consumeSnapshotRequest(
    int trtcCloud, {
    required String userId,
    required int streamType,
  }) {
    final list = _snapshotParams[trtcCloud];
    if (list == null || list.isEmpty) return null;
    list.removeWhere((param) => param.isExpired);
    if (list.isEmpty) {
      _snapshotParams.remove(trtcCloud);
      return null;
    }
    final index = list.indexWhere((param) =>
        param.userId == userId && param.streamType == streamType);
    if (index < 0) return null;
    return list.removeAt(index);
  }

  Future<TRTCImageWriteResult> snapshotTextureView({
    required int trtcCloud,
    required String userId,
    required TRTCVideoStreamType streamType,
    String? path,
  }) async {
    final viewId = getViewId(trtcCloud, userId, streamType);
    if (viewId == null) {
      return _fail(
          TRTCSnapshotErrorCode.invalidParameter,
          'view is not bound: userId=${userId.isEmpty ? 'local' : userId}, '
          'streamType=${streamType.name}');
    }
    return snapshotWithView(viewId, path: path);
  }

  Future<TRTCImageWriteResult> snapshotWithView(
    int viewId, {
    String? path,
  }) async {
    ui.Image? image;
    try {
      image = await TRTCVideoViewSnapshot.capture(viewId);
      if (image == null) {
        return _fail(
            TRTCSnapshotErrorCode.invalidImageData, 'capture view failed');
      }
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) {
        return _fail(
            TRTCSnapshotErrorCode.invalidImageData, 'read image pixels failed');
      }
      return await saveSnapshot(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        image.width,
        image.height,
        pixelFormat: pixelFormatRgba32,
        path: path,
      );
    } catch (e) {
      return _fail(TRTCSnapshotErrorCode.ioError, 'capture view error: $e');
    } finally {
      image?.dispose();
    }
  }

  Future<TRTCImageWriteResult> saveSnapshot(
    Uint8List pixels,
    int width,
    int height, {
    int pixelFormat = _kPixelFormatBgra32,
    int quality = _kJpegQuality,
    String? path,
  }) async {
    final target = await handleSnapshotPath(path);
    return writeToJpgAsync(pixels, width, height,
        pixelFormat: pixelFormat, quality: quality, path: target);
  }

  Future<String> handleSnapshotPath(String? path) async {
    final hasPath = path != null && path.isNotEmpty;
    if (hasPath && path!.startsWith('/')) return path;

    String? resolved;
    try {
      resolved = await _methodChannel.invokeMethod<String>(
          'trtcPlugin.handleSnapshotPath', {'path': hasPath ? path : ''});
    } catch (_) {
      resolved = null;
    }
    if (resolved == null || resolved.isEmpty) {
      resolved = hasPath ? path! : Directory.systemTemp.path;
    }

    if (hasPath) return resolved;
    return '$resolved/${_uuid()}.jpg';
  }

  static Future<TRTCImageWriteResult> writeToJpgAsync(
    Uint8List pixels,
    int width,
    int height, {
    int pixelFormat = _kPixelFormatBgra32,
    int quality = _kJpegQuality,
    String? path,
  }) {
    return Isolate.run(() => writeToJpg(pixels, width, height,
        pixelFormat: pixelFormat, quality: quality, path: path));
  }

  static TRTCImageWriteResult writeToJpg(
    Uint8List pixels,
    int width,
    int height, {
    int pixelFormat = _kPixelFormatBgra32,
    int quality = _kJpegQuality,
    String? path,
  }) {
    final snapshotPath = (path == null || path.isEmpty) ? null : path;
    if (snapshotPath != null && !_isSupportedImagePath(snapshotPath)) {
      return _fail(TRTCSnapshotErrorCode.unsupportedFormat,
          'unsupported file format, please use .jpg or .png');
    }
    final isPng = _isPngPath(snapshotPath);
    final encoded = encodeImage(pixels, width, height,
        pixelFormat: pixelFormat, quality: quality, isPng: isPng);
    if (encoded.errCode != TRTCSnapshotErrorCode.success) {
      return _fail(encoded.errCode, encoded.errMsg);
    }
    final target = snapshotPath ??
        '${Directory.systemTemp.path}/${_uuid()}.${isPng ? 'png' : 'jpg'}';
    return _writeBytes(target, encoded.bytes);
  }

  static bool _isSupportedImagePath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png');
  }

  static bool _isPngPath(String? path) =>
      path != null && path.toLowerCase().endsWith('.png');

  static TRTCSnapshotEncodedImage encodeImage(
    Uint8List pixels,
    int width,
    int height, {
    int pixelFormat = _kPixelFormatBgra32,
    int quality = _kJpegQuality,
    bool isPng = false,
  }) {
    if (pixels.isEmpty) {
      return (
        bytes: Uint8List(0),
        errCode: TRTCSnapshotErrorCode.emptyData,
        errMsg: 'empty snapshot data',
      );
    }
    if (width <= 0 || height <= 0) {
      return (
        bytes: Uint8List(0),
        errCode: TRTCSnapshotErrorCode.zeroSizeImage,
        errMsg: 'invalid snapshot size: ${width}x$height',
      );
    }

    img.Image? image;
    switch (pixelFormat) {
      case _kPixelFormatBgra32:
        image = _imageFromPixels(pixels, width, height, img.ChannelOrder.bgra);
        break;
      case _kPixelFormatRgba32:
        image = _imageFromPixels(pixels, width, height, img.ChannelOrder.rgba);
        break;
      case _kPixelFormatI420:
        final rgba = _i420ToRgba(pixels, width, height);
        image = rgba == null
            ? null
            : _imageFromPixels(rgba, width, height, img.ChannelOrder.rgba);
        break;
      case _kPixelFormatNv21:
        final rgba = _nv21ToRgba(pixels, width, height);
        image = rgba == null
            ? null
            : _imageFromPixels(rgba, width, height, img.ChannelOrder.rgba);
        break;
      default:
        return (
          bytes: Uint8List(0),
          errCode: TRTCSnapshotErrorCode.invalidImageData,
          errMsg: 'unsupported pixel format: $pixelFormat',
        );
    }

    if (image == null) {
      return (
        bytes: Uint8List(0),
        errCode: TRTCSnapshotErrorCode.invalidImageData,
        errMsg: 'pixel buffer is smaller than ${width}x$height * 4',
      );
    }

    final bytes =
        isPng ? img.encodePng(image) : img.encodeJpg(image, quality: quality);
    return (
      bytes: bytes,
      errCode: TRTCSnapshotErrorCode.success,
      errMsg: 'success',
    );
  }

  static img.Image? _imageFromPixels(
      Uint8List pixels, int width, int height, img.ChannelOrder order) {
    if (pixels.lengthInBytes < width * height * 4) return null;
    return img.Image.fromBytes(
      width: width,
      height: height,
      bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes,
      numChannels: 4,
      order: order,
    );
  }

  static Uint8List? _i420ToRgba(Uint8List yuv, int width, int height) {
    final frameSize = width * height;
    final chromaWidth = (width + 1) >> 1;
    final chromaHeight = (height + 1) >> 1;
    final chromaSize = chromaWidth * chromaHeight;
    if (yuv.lengthInBytes < frameSize + chromaSize * 2) return null;

    final offset = yuv.offsetInBytes;
    final rgba = Uint8List(frameSize * 4);
    for (var y = 0; y < height; y++) {
      final row = y * width;
      final uvRow = (y >> 1) * chromaWidth;
      for (var x = 0; x < width; x++) {
        final luma = yuv[offset + row + x];
        final u = (yuv[offset + frameSize + uvRow + (x >> 1)]) - 128;
        final v =
            (yuv[offset + frameSize + chromaSize + uvRow + (x >> 1)]) - 128;
        _writeRgba(rgba, (row + x) * 4, luma, u, v);
      }
    }
    return rgba;
  }

  static Uint8List? _nv21ToRgba(Uint8List yuv, int width, int height) {
    final frameSize = width * height;
    final chromaWidth = (width + 1) >> 1;
    final chromaHeight = (height + 1) >> 1;
    final chromaSize = chromaWidth * chromaHeight;
    if (yuv.lengthInBytes < frameSize + chromaSize * 2) return null;

    final offset = yuv.offsetInBytes;
    final rgba = Uint8List(frameSize * 4);
    for (var y = 0; y < height; y++) {
      final row = y * width;
      final uvRow = (y >> 1) * chromaWidth;
      for (var x = 0; x < width; x++) {
        final luma = yuv[offset + row + x];
        final uvIndex = offset + frameSize + (uvRow + (x >> 1)) * 2;
        final v = yuv[uvIndex] - 128;
        final u = yuv[uvIndex + 1] - 128;
        _writeRgba(rgba, (row + x) * 4, luma, u, v);
      }
    }
    return rgba;
  }

  static void _writeRgba(Uint8List rgba, int index, int luma, int u, int v) {
    rgba[index] = _clamp8(luma + (1.402 * v).round());
    rgba[index + 1] =
        _clamp8(luma - (0.344136 * u).round() - (0.714136 * v).round());
    rgba[index + 2] = _clamp8(luma + (1.772 * u).round());
    rgba[index + 3] = 255;
  }

  static int _clamp8(int value) => value < 0 ? 0 : (value > 255 ? 255 : value);

  static TRTCImageWriteResult _writeBytes(String target, Uint8List bytes) {
    if (!_isPathSafe(target)) {
      return _fail(TRTCSnapshotErrorCode.invalidParameter,
          'path is unsafe (contains ".."): $target');
    }
    final file = File(target);
    if (FileSystemEntity.isDirectorySync(target)) {
      return _fail(
          TRTCSnapshotErrorCode.isDirectory, 'path is a directory: $target');
    }
    if (file.existsSync()) {
      return _fail(TRTCSnapshotErrorCode.fileAlreadyExists,
          'file already exists: $target');
    }

    final parent = file.parent;
    if (!parent.existsSync()) {
      try {
        parent.createSync(recursive: true);
      } catch (_) {
        return _fail(TRTCSnapshotErrorCode.parentDirCreateFail,
            'parent directory create failed: ${parent.path}');
      }
    }
    if (!_probeWritable(parent)) {
      return _fail(TRTCSnapshotErrorCode.permissionDenied,
          'permission denied: cannot write to ${parent.path}');
    }

    try {
      file.writeAsBytesSync(bytes, flush: true);
      return (
        path: file.path,
        errCode: TRTCSnapshotErrorCode.success,
        errMsg: 'success',
      );
    } on FileSystemException catch (e) {
      return _fail(
          _isPermissionError(e)
              ? TRTCSnapshotErrorCode.permissionDenied
              : TRTCSnapshotErrorCode.ioError,
          _isPermissionError(e)
              ? 'permission denied: $target'
              : 'write file failed: ${e.message}');
    } catch (e) {
      return _fail(TRTCSnapshotErrorCode.ioError, 'write file failed: $e');
    }
  }

  static bool _isPathSafe(String path) {
    final normalized = path.replaceAll('\\', '/');
    return !normalized.split('/').contains('..');
  }

  static bool _probeWritable(Directory dir) {
    try {
      final probe = File('${dir.path}/.trtc_write_${_uuid()}.tmp');
      probe.writeAsBytesSync(const [0]);
      probe.deleteSync();
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool _isPermissionError(FileSystemException e) {
    final code = e.osError?.errorCode;
    final message = e.message.toLowerCase();
    return code == 13 ||
        code == 5 ||
        message.contains('permission denied') ||
        message.contains('read-only');
  }

  static TRTCImageWriteResult _fail(int errCode, String errMsg) =>
      (path: '', errCode: errCode, errMsg: errMsg);

  static String _uuid() {
    final random = Random();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
