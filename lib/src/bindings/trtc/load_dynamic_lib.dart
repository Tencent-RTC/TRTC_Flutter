import 'dart:ffi' as ffi;
import 'dart:io';

ffi.DynamicLibrary loadSdkLibrary() => _load('liteav.dll', 'libliteavsdk.so');

/// Returns the symbols from [symbols] that fail to resolve in [lib].
///
/// Symbol lookup type is irrelevant for probing: `lookup` only resolves the
/// address, the signature is not checked until the function is called.
List<String> findMissingSymbolsIn(
    ffi.DynamicLibrary lib, List<String> symbols) {
  final missing = <String>[];
  for (final symbol in symbols) {
    try {
      lib.lookup<ffi.NativeFunction<ffi.Void Function()>>(symbol);
    } on ArgumentError {
      missing.add(symbol);
    }
  }
  return missing;
}

ffi.DynamicLibrary loadPluginLibrary() =>
    _load('tencent_rtc_sdk_plugin.dll', 'libtencent_rtc_sdk_plugin.so');

ffi.DynamicLibrary _load(String windowsLib, String soLib) {
  if (Platform.isIOS || Platform.isMacOS) {
    return ffi.DynamicLibrary.process();
  }
  if (Platform.isWindows) {
    return ffi.DynamicLibrary.open(windowsLib);
  }
  if (Platform.isAndroid || Platform.operatingSystem == 'ohos') {
    return ffi.DynamicLibrary.open(soLib);
  }
  throw UnsupportedError(
      'tencent_rtc_sdk does not support platform: ${Platform.operatingSystem}');
}
