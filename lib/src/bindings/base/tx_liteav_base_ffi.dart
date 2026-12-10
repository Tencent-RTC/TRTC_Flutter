import 'dart:ffi' as ffi;
import '../trtc/load_dynamic_lib.dart';

typedef TxLiteAvBaseCallbackOnUpdateNetworkTime = ffi.Void Function(
    ffi.Int32 err_code,
    ffi.Pointer<ffi.Char> err_msg,
    ffi.Pointer<ffi.Void> user_data);

class TxLiteAvBaseFFIBindings {
  TxLiteAvBaseFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'tx_liteav_base_update_network_time',
    'tx_liteav_base_get_network_timestamp',
    'tx_liteav_base_set_on_update_network_time_handler',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  final ffi.DynamicLibrary _lib;

  late final int Function() _updateNetworkTime = _lib.lookupFunction<ffi.Int32 Function(),
        int Function()>('tx_liteav_base_update_network_time');
  late final int Function() _getNetworkTimestamp = _lib.lookupFunction<ffi.Int64 Function(),
        int Function()>('tx_liteav_base_get_network_timestamp');
  late final void Function(
          ffi.Pointer<ffi.NativeFunction<TxLiteAvBaseCallbackOnUpdateNetworkTime>>,
          ffi.Pointer<ffi.Void>)
      _setOnUpdateNetworkTimeHandler = _lib.lookupFunction<
        ffi.Void Function(
            ffi.Pointer<
                ffi.NativeFunction<TxLiteAvBaseCallbackOnUpdateNetworkTime>>,
            ffi.Pointer<ffi.Void>),
        void Function(
            ffi.Pointer<
                ffi.NativeFunction<TxLiteAvBaseCallbackOnUpdateNetworkTime>>,
            ffi.Pointer<ffi.Void>)>('tx_liteav_base_set_on_update_network_time_handler');

  static TxLiteAvBaseFFIBindings load() =>
      TxLiteAvBaseFFIBindings._(loadSdkLibrary());

  int updateNetworkTime() => _updateNetworkTime();
  int getNetworkTimestamp() => _getNetworkTimestamp();
  void setOnUpdateNetworkTimeHandler(
          ffi.Pointer<ffi.NativeFunction<TxLiteAvBaseCallbackOnUpdateNetworkTime>>
              onUpdateNetworkTime,
          ffi.Pointer<ffi.Void> userData) =>
      _setOnUpdateNetworkTimeHandler(onUpdateNetworkTime, userData);
}
