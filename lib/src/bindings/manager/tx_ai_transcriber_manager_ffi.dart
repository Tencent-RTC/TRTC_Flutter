import 'dart:ffi' as ffi;
import 'package:tencent_rtc_sdk/src/bindings/trtc/load_dynamic_lib.dart';

typedef tx_ai_transcriber_manager = ffi.Pointer<ffi.Void>;
typedef tx_ai_transcriber_listener = ffi.Pointer<ffi.Void>;

typedef TxAITranscriberListenerOnStarted = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> room_id,
    ffi.Pointer<ffi.Char> transcriber_robot_id);

typedef TxAITranscriberListenerOnMessageReceived = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> room_id,
    ffi.Pointer<tx_ai_transcriber_message_t> message);

typedef TxAITranscriberListenerOnStopped = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> room_id,
    ffi.Pointer<ffi.Char> transcriber_robot_id,
    ffi.Int32 reason);

typedef TxAITranscriberListenerOnError = ffi.Void Function(
    ffi.Pointer<ffi.Void> instance,
    ffi.Pointer<ffi.Char> room_id,
    ffi.Pointer<ffi.Char> transcriber_robot_id,
    ffi.Int32 error,
    ffi.Pointer<ffi.Char> error_info);

final class tx_ai_transcriber_params_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> transcriber_robot_id;

  external ffi.Pointer<ffi.Char> source_language;

  external ffi.Pointer<ffi.Pointer<ffi.Char>> user_ids_to_transcribe;

  @ffi.Int32()
  external int user_ids_count;

  external ffi.Pointer<ffi.Pointer<ffi.Char>> translation_languages;

  @ffi.Int32()
  external int translation_languages_count;
}

final class tx_ai_transcriber_message_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> segment_id;

  external ffi.Pointer<ffi.Char> speaker_user_id;

  external ffi.Pointer<ffi.Char> source_text;

  external ffi.Pointer<ffi.Pointer<ffi.Char>> translation_texts_keys;

  external ffi.Pointer<ffi.Pointer<ffi.Char>> translation_texts_values;

  @ffi.Int32()
  external int translation_texts_count;

  @ffi.Int64()
  external int timestamp;

  @ffi.Int32()
  external int is_completed;
}

class TxAITranscriberManagerFFIBindings {
  TxAITranscriberManagerFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'tx_ai_transcriber_manager_create_transcriber_listener',
    'tx_ai_transcriber_manager_add_transcriber_listener',
    'tx_ai_transcriber_manager_remove_transcriber_listener',
    'tx_ai_transcriber_manager_destroy_transcriber_listener',
    'tx_ai_transcriber_manager_start_realtime_transcriber',
    'tx_ai_transcriber_manager_stop_realtime_transcriber',
    'tx_ai_transcriber_manager_pause_receiving_message',
    'tx_ai_transcriber_manager_resume_receiving_message',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  final ffi.DynamicLibrary _lib;

  late final tx_ai_transcriber_listener Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStarted>>,
      ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnMessageReceived>>,
      ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStopped>>,
      ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnError>>)
      _createTranscriberListener = _lib.lookupFunction<
        tx_ai_transcriber_listener Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStarted>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnMessageReceived>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStopped>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnError>>),
        tx_ai_transcriber_listener Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStarted>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnMessageReceived>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStopped>>,
            ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnError>>)>('tx_ai_transcriber_manager_create_transcriber_listener');
  late final void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener) _addTranscriberListener = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener),
        void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener)>('tx_ai_transcriber_manager_add_transcriber_listener');
  late final void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener) _removeTranscriberListener = _lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener),
        void Function(ffi.Pointer<ffi.Void>, tx_ai_transcriber_listener)>('tx_ai_transcriber_manager_remove_transcriber_listener');
  late final void Function(tx_ai_transcriber_listener) _destroyTranscriberListener = _lib.lookupFunction<
        ffi.Void Function(tx_ai_transcriber_listener),
        void Function(tx_ai_transcriber_listener)>('tx_ai_transcriber_manager_destroy_transcriber_listener');

  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<tx_ai_transcriber_params_t>)
      _startRealtimeTranscriber = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<tx_ai_transcriber_params_t>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<tx_ai_transcriber_params_t>)>('tx_ai_transcriber_manager_start_realtime_transcriber');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _stopRealtimeTranscriber = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('tx_ai_transcriber_manager_stop_realtime_transcriber');
  late final int Function(ffi.Pointer<ffi.Void>) _pauseReceivingMessage = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_ai_transcriber_manager_pause_receiving_message');
  late final int Function(ffi.Pointer<ffi.Void>) _resumeReceivingMessage = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('tx_ai_transcriber_manager_resume_receiving_message');

  static TxAITranscriberManagerFFIBindings load() =>
      TxAITranscriberManagerFFIBindings._(loadSdkLibrary());

  tx_ai_transcriber_listener createTranscriberListener(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStarted>> onStarted,
          ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnMessageReceived>>
              onMessageReceived,
          ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnStopped>> onStopped,
          ffi.Pointer<ffi.NativeFunction<TxAITranscriberListenerOnError>> onError) =>
      _createTranscriberListener(
          instance, onStarted, onMessageReceived, onStopped, onError);
  void addTranscriberListener(
          ffi.Pointer<ffi.Void> instance, tx_ai_transcriber_listener listener) =>
      _addTranscriberListener(instance, listener);
  void removeTranscriberListener(
          ffi.Pointer<ffi.Void> instance, tx_ai_transcriber_listener listener) =>
      _removeTranscriberListener(instance, listener);
  void destroyTranscriberListener(tx_ai_transcriber_listener listener) =>
      _destroyTranscriberListener(listener);

  int startRealtimeTranscriber(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<tx_ai_transcriber_params_t> params) =>
      _startRealtimeTranscriber(instance, params);
  int stopRealtimeTranscriber(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> transcriberRobotId) =>
      _stopRealtimeTranscriber(instance, transcriberRobotId);
  int pauseReceivingMessage(ffi.Pointer<ffi.Void> instance) =>
      _pauseReceivingMessage(instance);
  int resumeReceivingMessage(ffi.Pointer<ffi.Void> instance) =>
      _resumeReceivingMessage(instance);
}
