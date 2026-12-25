import 'dart:ffi' as ffi;
import 'load_dynamic_lib.dart';
import 'trtc_cloud_ffi.dart' show trtc_cloud;

class TRTCObserverFFIBindings {
  TRTCObserverFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'TRTCInitDartApiDL',
    'TRTCRegisterObserver',
    'TRTCUnRegisterObserver',
    'TRTCReleaseCloudCallback',
    'TRTCUnbindVideoStreams',
    'TRTCBindVideoStream',
    'TRTCUnbindVideoStream',
    'TRTCUnbindVideoStreamByViewId',
    'TRTCSetVideoRenderFillMode',
    'TRTCEventBindPort',
    'TRTCEventUnbindPort',
    'TRTCCreateMusicPlayObserver',
    'TRTCDestroyMusicPlayObserver',
    'TRTCCreateMusicPreloadObserver',
    'TRTCDestroyMusicPreloadObserver',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  static final TRTCObserverFFIBindings instance =
      TRTCObserverFFIBindings._(loadPluginLibrary());

  static TRTCObserverFFIBindings load() => instance;

  final ffi.DynamicLibrary _lib;

  late final int Function(ffi.Pointer<ffi.Void>) _initDartApiDL = _lib.lookupFunction<
        ffi.IntPtr Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('TRTCInitDartApiDL');
  late final void Function(int, trtc_cloud) _registerObserver = _lib.lookupFunction<
        ffi.Void Function(ffi.Int64, trtc_cloud),
        void Function(int, trtc_cloud)>('TRTCRegisterObserver');
  late final void Function(trtc_cloud) _unRegisterObserver = _lib.lookupFunction<ffi.Void Function(trtc_cloud),
        void Function(trtc_cloud)>('TRTCUnRegisterObserver');
  late final void Function(trtc_cloud) _releaseCloudCallback = _lib.lookupFunction<ffi.Void Function(trtc_cloud),
        void Function(trtc_cloud)>('TRTCReleaseCloudCallback');
  late final void Function(trtc_cloud) _unbindVideoStreams = _lib.lookupFunction<ffi.Void Function(trtc_cloud),
        void Function(trtc_cloud)>('TRTCUnbindVideoStreams');
  late final int Function(trtc_cloud, ffi.Pointer<ffi.Char>, int, int) _bindVideoStream =
      _lib.lookupFunction<ffi.Int32 Function(trtc_cloud, ffi.Pointer<ffi.Char>, ffi.Int, ffi.Int64),
          int Function(trtc_cloud, ffi.Pointer<ffi.Char>, int, int)>('TRTCBindVideoStream');
  late final void Function(trtc_cloud, ffi.Pointer<ffi.Char>, int) _unbindVideoStream =
      _lib.lookupFunction<ffi.Void Function(trtc_cloud, ffi.Pointer<ffi.Char>, ffi.Int),
          void Function(trtc_cloud, ffi.Pointer<ffi.Char>, int)>('TRTCUnbindVideoStream');
  late final void Function(int) _unbindVideoStreamByViewId =
      _lib.lookupFunction<ffi.Void Function(ffi.Int64), void Function(int)>(
          'TRTCUnbindVideoStreamByViewId');
  late final void Function(trtc_cloud, ffi.Pointer<ffi.Char>, int, int) _setVideoRenderFillMode =
      _lib.lookupFunction<ffi.Void Function(trtc_cloud, ffi.Pointer<ffi.Char>, ffi.Int, ffi.Int),
          void Function(trtc_cloud, ffi.Pointer<ffi.Char>, int, int)>(
              'TRTCSetVideoRenderFillMode');
  late final void Function(int, ffi.Pointer<ffi.Void>, int) _bindEventPort = _lib.lookupFunction<
        ffi.Void Function(ffi.Int32, ffi.Pointer<ffi.Void>, ffi.Int64),
        void Function(int, ffi.Pointer<ffi.Void>, int)>('TRTCEventBindPort');
  late final void Function(int, ffi.Pointer<ffi.Void>, int) _unbindEventPort = _lib.lookupFunction<
        ffi.Void Function(ffi.Int32, ffi.Pointer<ffi.Void>, ffi.Int64),
        void Function(int, ffi.Pointer<ffi.Void>, int)>('TRTCEventUnbindPort');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>)
      _createMusicPlayObserver = _lib.lookupFunction<
          ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
          ffi.Pointer<ffi.Void> Function(
              ffi.Pointer<ffi.Void>)>('TRTCCreateMusicPlayObserver');
  late final void Function(ffi.Pointer<ffi.Void>) _destroyMusicPlayObserver =
      _lib.lookupFunction<ffi.Void Function(ffi.Pointer<ffi.Void>),
          void Function(ffi.Pointer<ffi.Void>)>('TRTCDestroyMusicPlayObserver');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>)
      _createMusicPreloadObserver = _lib.lookupFunction<
          ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
          ffi.Pointer<ffi.Void> Function(
              ffi.Pointer<ffi.Void>)>('TRTCCreateMusicPreloadObserver');
  late final void Function(ffi.Pointer<ffi.Void>) _destroyMusicPreloadObserver =
      _lib.lookupFunction<
          ffi.Void Function(ffi.Pointer<ffi.Void>),
          void Function(
              ffi.Pointer<ffi.Void>)>('TRTCDestroyMusicPreloadObserver');

  int initDartApiDL(ffi.Pointer<ffi.Void> data) => _initDartApiDL(data);

  void registerObserver(int sendPort, trtc_cloud instance) =>
      _registerObserver(sendPort, instance);

  void unRegisterObserver(trtc_cloud instance) => _unRegisterObserver(instance);

  void releaseCloudCallback(trtc_cloud instance) =>
      _releaseCloudCallback(instance);

  void unbindVideoStreams(trtc_cloud instance) =>
      _unbindVideoStreams(instance);

  int bindVideoStream(trtc_cloud instance, ffi.Pointer<ffi.Char> userId, int streamType, int viewId) =>
      _bindVideoStream(instance, userId, streamType, viewId);

  void unbindVideoStream(trtc_cloud instance, ffi.Pointer<ffi.Char> userId, int streamType) =>
      _unbindVideoStream(instance, userId, streamType);

  void unbindVideoStreamByViewId(int viewId) => _unbindVideoStreamByViewId(viewId);

  void setVideoRenderFillMode(
          trtc_cloud instance, ffi.Pointer<ffi.Char> userId, int streamType, int fillMode) =>
      _setVideoRenderFillMode(instance, userId, streamType, fillMode);

  void bindEventPort(int kind, ffi.Pointer<ffi.Void> instance, int sendPort) =>
      _bindEventPort(kind, instance, sendPort);

  void unbindEventPort(
          int kind, ffi.Pointer<ffi.Void> instance, int sendPort) =>
      _unbindEventPort(kind, instance, sendPort);

  ffi.Pointer<ffi.Void> createMusicPlayObserver(
          ffi.Pointer<ffi.Void> instance) =>
      _createMusicPlayObserver(instance);

  void destroyMusicPlayObserver(ffi.Pointer<ffi.Void> observer) =>
      _destroyMusicPlayObserver(observer);

  ffi.Pointer<ffi.Void> createMusicPreloadObserver(
          ffi.Pointer<ffi.Void> instance) =>
      _createMusicPreloadObserver(instance);

  void destroyMusicPreloadObserver(ffi.Pointer<ffi.Void> observer) =>
      _destroyMusicPreloadObserver(observer);

  ffi.Pointer<ffi.NativeFunction<T>> lookupHandler<T extends Function>(
          String symbol) =>
      _lib.lookup<ffi.NativeFunction<T>>(symbol);
}
