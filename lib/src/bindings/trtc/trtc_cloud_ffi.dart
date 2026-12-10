import 'dart:ffi' as ffi;
import 'load_dynamic_lib.dart';

typedef trtc_cloud = ffi.Pointer<ffi.Void>;

typedef tx_device_manager = ffi.Pointer<ffi.Void>;

typedef tx_audio_effect_manager = ffi.Pointer<ffi.Void>;

typedef trtc_log_callback = ffi.Pointer<ffi.Void>;

typedef TRTCLogCallbackOnLog = ffi.Void Function(
    trtc_cloud instance,
    ffi.Pointer<ffi.Char> log,
    ffi.Int32 log_level,
    ffi.Pointer<ffi.Char> module);

typedef trtc_audio_frame_callback = ffi.Pointer<ffi.Void>;

typedef trtc_screen_capture_source_list = ffi.Pointer<ffi.Void>;

typedef trtc_video_frame_callback = ffi.Pointer<ffi.Void>;

typedef trtc_video_render_callback = ffi.Pointer<ffi.Void>;

typedef tx_beauty_manager = ffi.Pointer<ffi.Void>;

typedef TRTCAudioFrameCallbackOnCaptured = ffi.Void Function(
    trtc_cloud instance, ffi.Pointer<trtc_audio_frame_t> frame);
typedef TRTCAudioFrameCallbackOnLocalProcessed = ffi.Void Function(
    trtc_cloud instance, ffi.Pointer<trtc_audio_frame_t> frame);
typedef TRTCAudioFrameCallbackOnPlay = ffi.Void Function(
    trtc_cloud instance,
    ffi.Pointer<trtc_audio_frame_t> frame,
    ffi.Pointer<ffi.Char> user_id);
typedef TRTCAudioFrameCallbackOnMixedPlay = ffi.Void Function(
    trtc_cloud instance, ffi.Pointer<trtc_audio_frame_t> frame);
typedef TRTCAudioFrameCallbackOnMixedAll = ffi.Void Function(
    trtc_cloud instance, ffi.Pointer<trtc_audio_frame_t> frame);

typedef TRTCVideoRenderCallbackOnRenderVideoFrame = ffi.Void Function(
    trtc_cloud instance,
    ffi.Pointer<ffi.Char> user_id,
    ffi.Int32 stream_type,
    ffi.Pointer<trtc_video_frame_t> frame);
typedef TRTCVideoFrameCallbackOnGlContextCreated = ffi.Void Function(
    trtc_cloud instance);
typedef TRTCVideoFrameCallbackOnProcessVideoFrame = ffi.Void Function(
    trtc_cloud instance,
    ffi.Pointer<trtc_video_frame_t> src_frame,
    ffi.Pointer<trtc_video_frame_t> dst_frame);
typedef TRTCVideoFrameCallbackOnGlContextDestroy = ffi.Void Function(
    trtc_cloud instance);

final class trtc_params_t extends ffi.Struct {
  @ffi.Uint32()
  external int sdk_app_id;

  external ffi.Pointer<ffi.Char> user_id;

  external ffi.Pointer<ffi.Char> user_sig;

  @ffi.Uint32()
  external int room_id;

  external ffi.Pointer<ffi.Char> str_room_id;

  @ffi.Int32()
  external int role;

  external ffi.Pointer<ffi.Char> stream_id;

  external ffi.Pointer<ffi.Char> user_define_record_id;

  external ffi.Pointer<ffi.Char> private_map_key;

  external ffi.Pointer<ffi.Char> business_info;
}

final class trtc_video_enc_param_t extends ffi.Struct {
  @ffi.Int32()
  external int video_resolution;

  @ffi.Int32()
  external int res_mode;

  @ffi.Uint32()
  external int video_fps;

  @ffi.Uint32()
  external int video_bitrate;

  @ffi.Uint32()
  external int min_video_bitrate;

  @ffi.Int32()
  external int enable_adjust_res;
}

final class trtc_render_params_t extends ffi.Struct {
  @ffi.Int32()
  external int rotation;

  @ffi.Int32()
  external int fill_mode;

  @ffi.Int32()
  external int mirror_type;
}

final class trtc_image_buffer_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> buffer;

  @ffi.Uint32()
  external int length;

  @ffi.Uint32()
  external int width;

  @ffi.Uint32()
  external int height;
}

final class trtc_switch_room_config_t extends ffi.Struct {
  @ffi.Uint32()
  external int room_id;

  external ffi.Pointer<ffi.Char> str_room_id;

  external ffi.Pointer<ffi.Char> user_sig;

  external ffi.Pointer<ffi.Char> private_map_key;
}

final class trtc_local_recording_params_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> file_path;

  @ffi.Int32()
  external int record_type;

  @ffi.Int32()
  external int interval;

  @ffi.Int32()
  external int max_duration_per_file;
}

final class trtc_log_param_t extends ffi.Struct {
  @ffi.Int32()
  external int level;

  @ffi.Int32()
  external int console_enabled;

  @ffi.Int32()
  external int compress_enabled;

  external ffi.Pointer<ffi.Char> path;
}

final class trtc_rect_t extends ffi.Struct {
  @ffi.Int32()
  external int left;

  @ffi.Int32()
  external int top;

  @ffi.Int32()
  external int right;

  @ffi.Int32()
  external int bottom;
}

final class trtc_user_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> user_id;

  @ffi.Uint32()
  external int int_room_id;

  external ffi.Pointer<ffi.Char> str_room_id;
}

final class trtc_publish_cdn_url_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> rtmp_url;

  @ffi.Int32()
  external int is_internal_line;
}

final class trtc_publish_target_t extends ffi.Struct {
  @ffi.Int32()
  external int mode;

  external ffi.Pointer<trtc_publish_cdn_url_t> cdn_url_list;

  @ffi.Uint32()
  external int cdn_url_list_size;

  external ffi.Pointer<trtc_user_t> mix_stream_identity;
}

final class trtc_stream_encoder_param_t extends ffi.Struct {
  @ffi.Uint32()
  external int video_encoded_width;

  @ffi.Uint32()
  external int video_encoded_height;

  @ffi.Uint32()
  external int video_encoded_fps;

  @ffi.Uint32()
  external int video_encoded_gop;

  @ffi.Uint32()
  external int video_encoded_kbps;

  @ffi.Uint32()
  external int audio_encoded_sample_rate;

  @ffi.Uint32()
  external int audio_encoded_channel_num;

  @ffi.Uint32()
  external int audio_encoded_kbps;

  @ffi.Uint32()
  external int audio_encoded_codec_type;

  @ffi.Uint32()
  external int video_encoded_codec_type;

  external ffi.Pointer<ffi.Char> video_sei_params;
}

final class trtc_video_layout_t extends ffi.Struct {
  external trtc_rect_t rect;

  @ffi.Int32()
  external int z_order;

  @ffi.Int32()
  external int fill_mode;

  @ffi.Uint32()
  external int corner_radius;

  @ffi.Uint32()
  external int background_color;

  external ffi.Pointer<ffi.Char> place_holder_image;

  external ffi.Pointer<trtc_user_t> fixed_video_user;

  @ffi.Int32()
  external int fixed_video_stream_type;
}

final class trtc_watermark_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> watermark_url;

  external trtc_rect_t rect;

  @ffi.Int32()
  external int z_order;
}

final class trtc_stream_mixing_config_t extends ffi.Struct {
  @ffi.Uint32()
  external int background_color;

  external ffi.Pointer<ffi.Char> background_image;

  external ffi.Pointer<trtc_video_layout_t> video_layout_list;

  @ffi.Uint32()
  external int video_layout_list_size;

  external ffi.Pointer<trtc_user_t> audio_mix_user_list;

  @ffi.Uint32()
  external int audio_mix_user_list_size;

  external ffi.Pointer<trtc_watermark_t> watermark_list;

  @ffi.Uint32()
  external int watermark_list_size;
}

final class trtc_mix_user_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> user_id;

  external ffi.Pointer<ffi.Char> room_id;

  external trtc_rect_t rect;

  @ffi.Int32()
  external int z_order;

  @ffi.Int32()
  external int stream_type;

  @ffi.Int32()
  external int pure_audio;

  @ffi.Int32()
  external int input_type;

  @ffi.Uint32()
  external int render_mode;

  @ffi.Uint32()
  external int corner_radius;

  @ffi.Uint32()
  external int sound_level;

  external ffi.Pointer<ffi.Char> image;
}

final class trtc_transcoding_config_t extends ffi.Struct {
  @ffi.Int32()
  external int mode;

  @ffi.Uint32()
  external int app_id;

  @ffi.Uint32()
  external int biz_id;

  @ffi.Uint32()
  external int video_width;

  @ffi.Uint32()
  external int video_height;

  @ffi.Uint32()
  external int video_bitrate;

  @ffi.Uint32()
  external int video_framerate;

  @ffi.Uint32()
  external int video_gop;

  @ffi.Uint32()
  external int background_color;

  external ffi.Pointer<ffi.Char> background_image;

  @ffi.Uint32()
  external int audio_sample_rate;

  @ffi.Uint32()
  external int audio_bitrate;

  @ffi.Uint32()
  external int audio_channels;

  @ffi.Uint32()
  external int audio_codec;

  external ffi.Pointer<trtc_mix_user_t> mix_users_array;

  @ffi.Uint32()
  external int mix_users_array_size;

  external ffi.Pointer<ffi.Char> stream_id;

  external ffi.Pointer<ffi.Char> video_sei_params;
}

final class trtc_network_qos_param_t extends ffi.Struct {
  @ffi.Int32()
  external int preference;

  @ffi.Int32()
  external int control_mode;
}

final class trtc_speed_test_params_t extends ffi.Struct {
  @ffi.Int32()
  external int sdk_app_id;

  external ffi.Pointer<ffi.Char> user_id;

  external ffi.Pointer<ffi.Char> user_sig;

  @ffi.Int32()
  external int expected_up_bandwidth;

  @ffi.Int32()
  external int expected_down_bandwidth;

  @ffi.Int32()
  external int scene;
}

final class trtc_audio_volume_evaluate_params_t extends ffi.Struct {
  @ffi.Uint32()
  external int interval;

  @ffi.Int32()
  external int enable_vad_detection;

  @ffi.Int32()
  external int enable_pitch_calculation;

  @ffi.Int32()
  external int enable_spectrum_calculation;
}

final class trtc_audio_frame_t extends ffi.Struct {
  @ffi.Int32()
  external int audio_format;

  external ffi.Pointer<ffi.Char> data;

  @ffi.Uint32()
  external int length;

  @ffi.Uint32()
  external int sample_rate;

  @ffi.Uint32()
  external int channel;

  @ffi.Uint64()
  external int timestamp;

  external ffi.Pointer<ffi.Char> extra_data;

  @ffi.Uint32()
  external int extra_data_length;
}

final class trtc_texture_t extends ffi.Struct {
  @ffi.Int32()
  external int gl_texture_id;

  external ffi.Pointer<ffi.Void> gl_context;

  external ffi.Pointer<ffi.Void> d3d11_texture_id;
}

final class trtc_video_frame_t extends ffi.Struct {
  @ffi.Int32()
  external int video_format;

  @ffi.Int32()
  external int buffer_type;

  external ffi.Pointer<trtc_texture_t> texture;

  external ffi.Pointer<ffi.Char> data;

  @ffi.Uint32()
  external int length;

  @ffi.Uint32()
  external int width;

  @ffi.Uint32()
  external int height;

  @ffi.Uint64()
  external int timestamp;

  @ffi.Int32()
  external int rotation;
}

final class trtc_audio_recording_params_t extends ffi.Struct {
  external ffi.Pointer<ffi.Char> file_path;

  @ffi.Int32()
  external int recording_content;

  @ffi.Int32()
  external int max_duration_per_file;
}

final class trtc_size_t extends ffi.Struct {
  @ffi.Int64()
  external int width;

  @ffi.Int64()
  external int height;
}

final class trtc_audio_frame_callback_format_t extends ffi.Struct {
  @ffi.Int32()
  external int sample_rate;

  @ffi.Int32()
  external int channel;

  @ffi.Int32()
  external int samples_per_call;

  @ffi.Int32()
  external int mode;
}

final class trtc_screen_capture_source_info_t extends ffi.Struct {
  @ffi.Int32()
  external int type;

  external ffi.Pointer<ffi.Void> source_id;

  external ffi.Pointer<ffi.Char> source_name;

  external trtc_image_buffer_t thumb_bgra;

  external trtc_image_buffer_t icon_bgra;

  @ffi.Int32()
  external int is_minimize_window;

  @ffi.Int32()
  external int is_main_screen;

  @ffi.Int32()
  external int x;

  @ffi.Int32()
  external int y;

  @ffi.Uint32()
  external int width;

  @ffi.Uint32()
  external int height;
}

final class trtc_screen_capture_property_t extends ffi.Struct {
  @ffi.Int32()
  external int enable_capture_mouse;

  @ffi.Int32()
  external int enable_high_light;

  @ffi.Int32()
  external int enable_high_performance;

  @ffi.Int32()
  external int high_light_color;

  @ffi.Int32()
  external int high_light_width;

  @ffi.Int32()
  external int enable_capture_child_window;
}

class TRTCFFIBindings {
  TRTCFFIBindings._(this._lib);

  /// All native symbols resolved by this binding class. Lookups are
  /// lazy (per symbol, on first use); use [findMissingSymbols] to
  /// diagnose native binary/SDK version mismatch.
  static const List<String> kBoundSymbols = <String>[
    'trtc_cloud_get_instance',
    'trtc_cloud_destroy_instance',
    'trtc_cloud_create_sub_cloud',
    'trtc_cloud_destroy_sub_cloud',
    'trtc_cloud_enter_room',
    'trtc_cloud_exit_room',
    'trtc_cloud_switch_role',
    'trtc_cloud_switch_role_with_private_map_key',
    'trtc_cloud_switch_room',
    'trtc_cloud_connect_other_room',
    'trtc_cloud_disconnect_other_room',
    'trtc_cloud_update_other_room_forward_mode',
    'trtc_cloud_set_default_stream_recv_mode',
    'trtc_cloud_start_publish_media_stream',
    'trtc_cloud_update_publish_media_stream',
    'trtc_cloud_stop_publish_media_stream',
    'trtc_cloud_start_publishing',
    'trtc_cloud_stop_publishing',
    'trtc_cloud_set_mix_transcoding_config',
    'trtc_cloud_start_local_audio',
    'trtc_cloud_stop_local_audio',
    'trtc_cloud_mute_local_audio',
    'trtc_cloud_mute_remote_audio',
    'trtc_cloud_mute_all_remote_audio',
    'trtc_cloud_set_remote_audio_volume',
    'trtc_cloud_set_audio_capture_volume',
    'trtc_cloud_get_audio_capture_volume',
    'trtc_cloud_set_audio_playout_volume',
    'trtc_cloud_get_audio_playout_volume',
    'trtc_cloud_start_local_recording',
    'trtc_cloud_stop_local_recording',
    'trtc_cloud_start_audio_recording',
    'trtc_cloud_stop_audio_recording',
    'trtc_cloud_enable_3d_spatial_audio_effect',
    'trtc_cloud_update_self_3d_spatial_position',
    'trtc_cloud_update_remote_3d_spatial_position',
    'trtc_cloud_set_3d_spatial_receiving_range',
    'trtc_cloud_get_device_manager',
    'trtc_cloud_get_audio_effect_manager',
    'trtc_cloud_get_ai_transcriber_manager',
    'trtc_cloud_get_beauty_manager',
    'trtc_cloud_get_sdk_version',
    'trtc_cloud_set_log_param',
    'trtc_cloud_show_debug_view',
    'trtc_cloud_set_log_callback',
    'trtc_cloud_create_log_callback',
    'trtc_cloud_reset_log_callback',
    'trtc_cloud_destroy_log_callback',
    'trtc_cloud_call_experimental_api',
    'trtc_cloud_write_log',
    'trtc_cloud_start_local_preview',
    'trtc_cloud_stop_local_preview',
    'trtc_cloud_update_local_view',
    'trtc_cloud_start_remote_view',
    'trtc_cloud_update_remote_view',
    'trtc_cloud_stop_remote_view',
    'trtc_cloud_mute_remote_video_stream',
    'trtc_cloud_set_local_render_params',
    'trtc_cloud_set_remote_render_params',
    'trtc_cloud_set_video_mute_image',
    'trtc_cloud_snapshot_video',
    'trtc_cloud_set_water_mark',
    'trtc_cloud_start_screen_capture',
    'trtc_cloud_stop_screen_capture',
    'trtc_cloud_pause_screen_capture',
    'trtc_cloud_resume_screen_capture',
    'trtc_cloud_mute_local_video',
    'trtc_cloud_mute_all_remote_video_streams',
    'trtc_cloud_stop_all_remote_view',
    'trtc_cloud_set_video_encoder_param',
    'trtc_cloud_set_video_encoder_mirror',
    'trtc_cloud_set_video_encoder_rotation',
    'trtc_cloud_set_network_qos_param',
    'trtc_cloud_enable_small_video_stream',
    'trtc_cloud_set_remote_video_stream_type',
    'trtc_cloud_set_sub_stream_encoder_param',
    'trtc_cloud_set_sub_stream_mix_volume',
    'trtc_cloud_enable_audio_volume_evaluation',
    'trtc_cloud_set_beauty_style',
    'trtc_cloud_start_system_audio_loopback',
    'trtc_cloud_stop_system_audio_loopback',
    'trtc_cloud_set_system_audio_loopback_volume',
    'trtc_cloud_enable_custom_audio_capture',
    'trtc_cloud_send_custom_audio_data',
    'trtc_cloud_enable_custom_video_capture',
    'trtc_cloud_send_custom_video_data',
    'trtc_cloud_enable_mix_external_audio_frame',
    'trtc_cloud_mix_external_audio_frame',
    'trtc_cloud_set_mix_external_audio_volume',
    'trtc_cloud_generate_custom_pts',
    'trtc_cloud_send_sustom_cmd_msg',
    'trtc_cloud_send_sei_msg',
    'trtc_cloud_start_speed_test',
    'trtc_cloud_stop_speed_test',
    'trtc_cloud_set_gravity_sensor_adaptive_mode',
    'trtc_cloud_get_screen_capture_source_list',
    'trtc_cloud_get_screen_capture_sources_info',
    'trtc_cloud_release_screen_capture_sources_list',
    'trtc_cloud_select_screen_capture_target',
    'trtc_cloud_add_excluded_share_window',
    'trtc_cloud_remove_excluded_share_window',
    'trtc_cloud_remove_all_excluded_share_windows',
    'trtc_cloud_add_included_share_window',
    'trtc_cloud_remove_included_share_window',
    'trtc_cloud_remove_all_included_share_windows',
    'trtc_cloud_set_audio_frame_callback',
    'trtc_cloud_create_audio_frame_callback',
    'trtc_cloud_reset_audio_frame_callback',
    'trtc_cloud_destroy_audio_frame_callback',
    'trtc_cloud_set_captured_audio_frame_callback_format',
    'trtc_cloud_set_local_processed_audio_frame_callback_format',
    'trtc_cloud_set_mixed_play_audio_frame_callback_format',
    'trtc_cloud_enable_local_video_custom_process',
    'trtc_cloud_create_video_frame_callback',
    'trtc_cloud_reset_video_frame_callback',
    'trtc_cloud_destroy_video_frame_callback',
    'trtc_cloud_set_local_video_custom_process_callback',
    'trtc_cloud_create_video_render_callback',
    'trtc_cloud_reset_video_render_callback',
    'trtc_cloud_destroy_video_render_callback',
    'trtc_cloud_set_local_video_render_callback',
    'trtc_cloud_set_remote_video_render_callback',
    'trtc_cloud_copy_native_memery',
  ];

  /// Returns the symbols that fail to resolve in the loaded native
  /// library (e.g. when the binary is older than this binding).
  List<String> findMissingSymbols() =>
      findMissingSymbolsIn(_lib, kBoundSymbols);


  final ffi.DynamicLibrary _lib;

  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _getInstance = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_instance');
  late final int Function(ffi.Pointer<ffi.Void>) _destroyInstance = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_destroy_instance');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _createSubCloud = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_create_sub_cloud');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>) _destroySubCloud = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Void>)>('trtc_cloud_destroy_sub_cloud');

  late final int Function(ffi.Pointer<ffi.Void>, trtc_params_t, int) _enterRoom = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_params_t, ffi.Int32),
        int Function(
            ffi.Pointer<ffi.Void>, trtc_params_t, int)>('trtc_cloud_enter_room');
  late final int Function(ffi.Pointer<ffi.Void>) _exitRoom = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_exit_room');
  late final int Function(ffi.Pointer<ffi.Void>, int) _switchRole = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)>('trtc_cloud_switch_role');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_switch_room_config_t) _switchRoom = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_switch_room_config_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_switch_room_config_t)>('trtc_cloud_switch_room');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _connectOtherRoom = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_connect_other_room');
  late final int Function(ffi.Pointer<ffi.Void>) _disconnectOtherRoom = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_disconnect_other_room');
  late final int Function(ffi.Pointer<ffi.Void>, bool, bool) _setDefaultStreamRecvMode = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, bool,
            bool)>('trtc_cloud_set_default_stream_recv_mode');

  late final int Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<trtc_publish_target_t>,
      ffi.Pointer<trtc_stream_encoder_param_t>,
      ffi.Pointer<trtc_stream_mixing_config_t>)
      _startPublishMediaStream = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<trtc_publish_target_t>,
            ffi.Pointer<trtc_stream_encoder_param_t>,
            ffi.Pointer<trtc_stream_mixing_config_t>),
        int Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<trtc_publish_target_t>,
            ffi.Pointer<trtc_stream_encoder_param_t>,
            ffi.Pointer<trtc_stream_mixing_config_t>)>('trtc_cloud_start_publish_media_stream');
  late final int Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.Char>,
      ffi.Pointer<trtc_publish_target_t>,
      ffi.Pointer<trtc_stream_encoder_param_t>,
      ffi.Pointer<trtc_stream_mixing_config_t>)
      _updatePublishMediaStream = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>,
            ffi.Pointer<trtc_publish_target_t>,
            ffi.Pointer<trtc_stream_encoder_param_t>,
            ffi.Pointer<trtc_stream_mixing_config_t>),
        int Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>,
            ffi.Pointer<trtc_publish_target_t>,
            ffi.Pointer<trtc_stream_encoder_param_t>,
            ffi.Pointer<trtc_stream_mixing_config_t>)>('trtc_cloud_update_publish_media_stream');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _stopPublishMediaStream = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_stop_publish_media_stream');

  late final int Function(ffi.Pointer<ffi.Void>, int) _startLocalAudio = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)>('trtc_cloud_start_local_audio');
  late final int Function(ffi.Pointer<ffi.Void>) _stopLocalAudio = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_local_audio');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _muteLocalAudio = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, bool)>('trtc_cloud_mute_local_audio');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, bool)
      _muteRemoteAudio = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            bool)>('trtc_cloud_mute_remote_audio');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _muteAllRemoteAudio = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(
            ffi.Pointer<ffi.Void>, bool)>('trtc_cloud_mute_all_remote_audio');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int)
      _setRemoteAudioVolume = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            int)>('trtc_cloud_set_remote_audio_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setAudioCaptureVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(
            ffi.Pointer<ffi.Void>, int)>('trtc_cloud_set_audio_capture_volume');
  late final int Function(ffi.Pointer<ffi.Void>) _getAudioCaptureVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_audio_capture_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setAudioPlayoutVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(
            ffi.Pointer<ffi.Void>, int)>('trtc_cloud_set_audio_playout_volume');
  late final int Function(ffi.Pointer<ffi.Void>) _getAudioPlayoutVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_audio_playout_volume');
  late final int Function(
      ffi.Pointer<ffi.Void>, trtc_local_recording_params_t)
      _startLocalRecording = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, trtc_local_recording_params_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_local_recording_params_t)>('trtc_cloud_start_local_recording');
  late final int Function(ffi.Pointer<ffi.Void>) _stopLocalRecording = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_local_recording');

  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _getDeviceManager = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_device_manager');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _getAudioEffectManager = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_audio_effect_manager');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _getAITranscriberManager = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_ai_transcriber_manager');

  late final ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void>) _getSDKVersion = _lib.lookupFunction<
        ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Char> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_sdk_version');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_log_param_t) _setLogParams = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_log_param_t),
        int Function(
            ffi.Pointer<ffi.Void>, trtc_log_param_t)>('trtc_cloud_set_log_param');
  late final int Function(ffi.Pointer<ffi.Void>, int) _showDebugView = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)>('trtc_cloud_show_debug_view');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_log_callback) _setLogCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_log_callback),
        int Function(
            ffi.Pointer<ffi.Void>, trtc_log_callback)>('trtc_cloud_set_log_callback');
  late final trtc_log_callback Function(ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TRTCLogCallbackOnLog>>)
      _createLogCallback = _lib.lookupFunction<
        trtc_log_callback Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TRTCLogCallbackOnLog>>),
        trtc_log_callback Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TRTCLogCallbackOnLog>>)>('trtc_cloud_create_log_callback');
  late final void Function(trtc_log_callback) _resetLogCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_log_callback),
        void Function(trtc_log_callback)>('trtc_cloud_reset_log_callback');
  late final void Function(trtc_log_callback) _destroyLogCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_log_callback),
        void Function(trtc_log_callback)>('trtc_cloud_destroy_log_callback');

  late final ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)
      _callExperimentalApi = _lib.lookupFunction<
        ffi.Pointer<ffi.Char> Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_call_experimental_api');

  late final void Function(int, ffi.Pointer<ffi.Char>, ffi.Pointer<ffi.Char>,
      ffi.Pointer<ffi.Char>)
      _writeLog = _lib.lookupFunction<
        ffi.Void Function(ffi.Int32, ffi.Pointer<ffi.Char>,
            ffi.Pointer<ffi.Char>, ffi.Pointer<ffi.Char>),
        void Function(int, ffi.Pointer<ffi.Char>, ffi.Pointer<ffi.Char>,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_write_log');

  late final int Function(
      ffi.Pointer<ffi.Void>, bool, ffi.Pointer<ffi.Void>)
      _startLocalPreview = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Bool, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>, bool,
            ffi.Pointer<ffi.Void>)>('trtc_cloud_start_local_preview');
  late final int Function(ffi.Pointer<ffi.Void>) _stopLocalPreview = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_local_preview');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>)
      _updateLocalView = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Void>)>('trtc_cloud_update_local_view');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
      ffi.Pointer<ffi.Void>)
      _startRemoteView = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
            ffi.Pointer<ffi.Void>)>('trtc_cloud_start_remote_view');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
      ffi.Pointer<ffi.Void>)
      _updateRemoteView = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
            ffi.Pointer<ffi.Void>)>('trtc_cloud_update_remote_view');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int)
      _stopRemoteView = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            int)>('trtc_cloud_stop_remote_view');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int, bool)
      _muteRemoteVideoStream = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
            bool)>('trtc_cloud_mute_remote_video_stream');
  late final int Function(ffi.Pointer<ffi.Void>, int, int, int) _setLocalRenderParams = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int, int,
            int)>('trtc_cloud_set_local_render_params');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
      trtc_render_params_t)
      _setRemoteRenderParams = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, trtc_render_params_t),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
            trtc_render_params_t)>('trtc_cloud_set_remote_render_params');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<trtc_image_buffer_t>, int)
      _setVideoMuteImage = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<trtc_image_buffer_t>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<trtc_image_buffer_t>, int)>('trtc_cloud_set_video_mute_image');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int, int)
      _snapshotVideo = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
            int)>('trtc_cloud_snapshot_video');
  late final int Function(
      ffi.Pointer<ffi.Void>,
      int,
      ffi.Pointer<ffi.Char>,
      int,
      int,
      int,
      double,
      double,
      double,
      bool)
      _setWaterMark = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>,
            ffi.Int32,
            ffi.Pointer<ffi.Char>,
            ffi.Int32,
            ffi.Uint32,
            ffi.Uint32,
            ffi.Float,
            ffi.Float,
            ffi.Float,
            ffi.Bool),
        int Function(
            ffi.Pointer<ffi.Void>,
            int,
            ffi.Pointer<ffi.Char>,
            int,
            int,
            int,
            double,
            double,
            double,
            bool)>('trtc_cloud_set_water_mark');

  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>, int,
      ffi.Pointer<trtc_video_enc_param_t>)
      _startScreenCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>,
            ffi.Int32, ffi.Pointer<trtc_video_enc_param_t>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>, int,
            ffi.Pointer<trtc_video_enc_param_t>)>('trtc_cloud_start_screen_capture');
  late final int Function(ffi.Pointer<ffi.Void>) _stopScreenCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_screen_capture');
  late final int Function(ffi.Pointer<ffi.Void>) _pauseScreenCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_pause_screen_capture');
  late final int Function(ffi.Pointer<ffi.Void>) _resumeScreenCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_resume_screen_capture');

  late final int Function(ffi.Pointer<ffi.Void>, int, bool) _muteLocalVideo = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Bool),
        int Function(
            ffi.Pointer<ffi.Void>, int, bool)>('trtc_cloud_mute_local_video');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _muteAllRemoteVideoStreams = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('trtc_cloud_mute_all_remote_video_streams');
  late final int Function(ffi.Pointer<ffi.Void>) _stopAllRemoteView = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_all_remote_view');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_video_enc_param_t) _setVideoEncoderParam = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_video_enc_param_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_video_enc_param_t)>('trtc_cloud_set_video_encoder_param');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _setVideoEncoderMirror = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(
            ffi.Pointer<ffi.Void>, bool)>('trtc_cloud_set_video_encoder_mirror');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_network_qos_param_t) _setNetworkQosParam = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_network_qos_param_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_network_qos_param_t)>('trtc_cloud_set_network_qos_param');
  late final int Function(
      ffi.Pointer<ffi.Void>, bool, trtc_video_enc_param_t)
      _enableSmallVideoStream = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Bool, trtc_video_enc_param_t),
        int Function(ffi.Pointer<ffi.Void>, bool,
            trtc_video_enc_param_t)>('trtc_cloud_enable_small_video_stream');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int)
      _setRemoteVideoStreamType = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            int)>('trtc_cloud_set_remote_video_stream_type');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, int, int, int, int, bool)
      _setSubStreamEncoderParam = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>,
            ffi.Int32,
            ffi.Int32,
            ffi.Uint32,
            ffi.Uint32,
            ffi.Uint32,
            ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int, int, int, int, int,
            bool)>('trtc_cloud_set_sub_stream_encoder_param');

  late final int Function(
      ffi.Pointer<ffi.Void>, bool, trtc_audio_volume_evaluate_params_t)
      _enableAudioVolumeEvaluation = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool,
            trtc_audio_volume_evaluate_params_t),
        int Function(ffi.Pointer<ffi.Void>, bool,
            trtc_audio_volume_evaluate_params_t)>('trtc_cloud_enable_audio_volume_evaluation');
  late final int Function(ffi.Pointer<ffi.Void>, int, int, int, int) _setBeautyStyle = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Uint32,
            ffi.Uint32, ffi.Uint32),
        int Function(ffi.Pointer<ffi.Void>, int, int, int,
            int)>('trtc_cloud_set_beauty_style');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _startSystemAudioLoopback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_start_system_audio_loopback');
  late final int Function(ffi.Pointer<ffi.Void>) _stopSystemAudioLoopback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_system_audio_loopback');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setSystemAudioLoopbackVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Uint32),
        int Function(
            ffi.Pointer<ffi.Void>, int)>('trtc_cloud_set_system_audio_loopback_volume');

  late final int Function(ffi.Pointer<ffi.Void>, bool) _enableCustomAudioCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(
            ffi.Pointer<ffi.Void>, bool)>('trtc_cloud_enable_custom_audio_capture');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_t) _sendCustomAudioData = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_audio_frame_t)>('trtc_cloud_send_custom_audio_data');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, ffi.Pointer<ffi.Uint8>, int, bool, bool)
      _sendCustomCmdMsg = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32,
            ffi.Pointer<ffi.Uint8>, ffi.Int32, ffi.Bool, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int, ffi.Pointer<ffi.Uint8>, int,
            bool, bool)>('trtc_cloud_send_sustom_cmd_msg');
  late final int Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint8>, int, int)
      _sendSEIMsg = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint8>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint8>, int,
            int)>('trtc_cloud_send_sei_msg');

  late final int Function(ffi.Pointer<ffi.Void>, trtc_speed_test_params_t) _startSpeedTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_speed_test_params_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_speed_test_params_t)>('trtc_cloud_start_speed_test');
  late final int Function(ffi.Pointer<ffi.Void>) _stopSpeedTest = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_speed_test');

  late final int Function(ffi.Pointer<ffi.Void>, int) _setGravitySensorAdaptiveMode = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_set_gravity_sensor_adaptive_mode');
  late final int Function(
      ffi.Pointer<ffi.Void>,
      trtc_size_t,
      trtc_size_t,
      ffi.Pointer<trtc_screen_capture_source_list>,
      ffi.Pointer<ffi.Int32>)
      _getScreenCaptureSourceList = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>,
            trtc_size_t,
            trtc_size_t,
            ffi.Pointer<trtc_screen_capture_source_list>,
            ffi.Pointer<ffi.Int32>),
        int Function(
            ffi.Pointer<ffi.Void>,
            trtc_size_t,
            trtc_size_t,
            ffi.Pointer<trtc_screen_capture_source_list>,
            ffi.Pointer<ffi.Int32>)>('trtc_cloud_get_screen_capture_source_list');
  late final int Function(trtc_screen_capture_source_list, int,
      ffi.Pointer<trtc_screen_capture_source_info_t>)
      _getScreenCaptureSourcesInfo = _lib.lookupFunction<
        ffi.Int32 Function(trtc_screen_capture_source_list, ffi.Int32,
            ffi.Pointer<trtc_screen_capture_source_info_t>),
        int Function(trtc_screen_capture_source_list, int,
            ffi.Pointer<trtc_screen_capture_source_info_t>)>('trtc_cloud_get_screen_capture_sources_info');
  late final void Function(trtc_screen_capture_source_list) _releaseScreenCaptureSourcesList = _lib.lookupFunction<
        ffi.Void Function(trtc_screen_capture_source_list),
        void Function(trtc_screen_capture_source_list)>('trtc_cloud_release_screen_capture_sources_list');
  late final int Function(ffi.Pointer<ffi.Void>,
      trtc_screen_capture_source_info_t, trtc_rect_t,
      trtc_screen_capture_property_t)
      _selectScreenCaptureTarget = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>,
            trtc_screen_capture_source_info_t, trtc_rect_t,
            trtc_screen_capture_property_t),
        int Function(ffi.Pointer<ffi.Void>, trtc_screen_capture_source_info_t,
            trtc_rect_t, trtc_screen_capture_property_t)>('trtc_cloud_select_screen_capture_target');
  late final int Function(ffi.Pointer<ffi.Void>, int) _addExcludedShareWindow = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_add_excluded_share_window');
  late final int Function(ffi.Pointer<ffi.Void>, int) _removeExcludedShareWindow = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_remove_excluded_share_window');
  late final int Function(ffi.Pointer<ffi.Void>) _removeAllExcludedShareWindows = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_remove_all_excluded_share_windows');
  late final int Function(ffi.Pointer<ffi.Void>, int) _addIncludedShareWindow = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_add_included_share_window');
  late final int Function(ffi.Pointer<ffi.Void>, int) _removeIncludedShareWindow = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_remove_included_share_window');
  late final int Function(ffi.Pointer<ffi.Void>) _removeAllIncludedShareWindows = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_remove_all_included_share_windows');

  late final int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback) _setAudioFrameCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback),
        int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback)>('trtc_cloud_set_audio_frame_callback');
  late final trtc_audio_frame_callback Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnCaptured>>,
      ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnLocalProcessed>>,
      ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnPlay>>,
      ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedPlay>>,
      ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedAll>>)
      _createAudioFrameCallback = _lib.lookupFunction<
        trtc_audio_frame_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnCaptured>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnLocalProcessed>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnPlay>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedPlay>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedAll>>),
        trtc_audio_frame_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnCaptured>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnLocalProcessed>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnPlay>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedPlay>>,
            ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedAll>>)>('trtc_cloud_create_audio_frame_callback');
  late final void Function(trtc_audio_frame_callback) _resetAudioFrameCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_audio_frame_callback),
        void Function(trtc_audio_frame_callback)>('trtc_cloud_reset_audio_frame_callback');
  late final void Function(trtc_audio_frame_callback) _destroyAudioFrameCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_audio_frame_callback),
        void Function(trtc_audio_frame_callback)>('trtc_cloud_destroy_audio_frame_callback');
  late final int Function(
      ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)
      _setCapturedAudioFrameCallbackFormat = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t),
        int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)>('trtc_cloud_set_captured_audio_frame_callback_format');
  late final int Function(
      ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)
      _setLocalProcessedAudioFrameCallbackFormat = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t),
        int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)>('trtc_cloud_set_local_processed_audio_frame_callback_format');
  late final int Function(
      ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)
      _setMixedPlayAudioFrameCallbackFormat = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t),
        int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_callback_format_t)>('trtc_cloud_set_mixed_play_audio_frame_callback_format');

  late final int Function(ffi.Pointer<ffi.Void>, int, ffi.Pointer<ffi.Char>) _switchRoleWithPrivateMapKey = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>, int,
            ffi.Pointer<ffi.Char>)>('trtc_cloud_switch_role_with_private_map_key');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>) _updateOtherRoomForwardMode = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)>('trtc_cloud_update_other_room_forward_mode');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int) _startPublishing = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            int)>('trtc_cloud_start_publishing');
  late final int Function(ffi.Pointer<ffi.Void>) _stopPublishing = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_publishing');
  late final int Function(
          ffi.Pointer<ffi.Void>, ffi.Pointer<trtc_transcoding_config_t>)
      _setMixTranscodingConfig = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<trtc_transcoding_config_t>),
        int Function(ffi.Pointer<ffi.Void>,
            ffi.Pointer<trtc_transcoding_config_t>)>('trtc_cloud_set_mix_transcoding_config');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setVideoEncoderRotation = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_set_video_encoder_rotation');
  late final int Function(
          ffi.Pointer<ffi.Void>, trtc_audio_recording_params_t)
      _startAudioRecording = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, trtc_audio_recording_params_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_audio_recording_params_t)>('trtc_cloud_start_audio_recording');
  late final int Function(ffi.Pointer<ffi.Void>) _stopAudioRecording = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)>('trtc_cloud_stop_audio_recording');
  late final int Function(ffi.Pointer<ffi.Void>, bool) _enable3dSpatialAudioEffect = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>,
            bool)>('trtc_cloud_enable_3d_spatial_audio_effect');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>,
          ffi.Pointer<ffi.Float>, ffi.Pointer<ffi.Float>, ffi.Pointer<ffi.Float>)
      _updateSelf3dSpatialPosition = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>,
            ffi.Pointer<ffi.Float>, ffi.Pointer<ffi.Float>,
            ffi.Pointer<ffi.Float>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>,
            ffi.Pointer<ffi.Float>, ffi.Pointer<ffi.Float>,
            ffi.Pointer<ffi.Float>)>('trtc_cloud_update_self_3d_spatial_position');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
      ffi.Pointer<ffi.Int32>)
      _updateRemote3dSpatialPosition = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Pointer<ffi.Int32>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Pointer<ffi.Int32>)>('trtc_cloud_update_remote_3d_spatial_position');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int) _set3dSpatialReceivingRange = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            int)>('trtc_cloud_set_3d_spatial_receiving_range');
  late final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _getBeautyManager = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_get_beauty_manager');
  late final int Function(ffi.Pointer<ffi.Void>, int) _setSubStreamMixVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Uint32),
        int Function(ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_set_sub_stream_mix_volume');
  late final int Function(ffi.Pointer<ffi.Void>, int, bool) _enableCustomVideoCapture = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, int,
            bool)>('trtc_cloud_enable_custom_video_capture');
  late final int Function(ffi.Pointer<ffi.Void>, int, trtc_video_frame_t) _sendCustomVideoData = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Int32, trtc_video_frame_t),
        int Function(ffi.Pointer<ffi.Void>, int,
            trtc_video_frame_t)>('trtc_cloud_send_custom_video_data');
  late final int Function(ffi.Pointer<ffi.Void>, bool, bool) _enableMixExternalAudioFrame = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Bool, ffi.Bool),
        int Function(ffi.Pointer<ffi.Void>, bool,
            bool)>('trtc_cloud_enable_mix_external_audio_frame');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_t) _mixExternalAudioFrame = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_audio_frame_t),
        int Function(ffi.Pointer<ffi.Void>,
            trtc_audio_frame_t)>('trtc_cloud_mix_external_audio_frame');
  late final int Function(ffi.Pointer<ffi.Void>, int, int) _setMixExternalAudioVolume = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int,
            int)>('trtc_cloud_set_mix_external_audio_volume');
  late final int Function(ffi.Pointer<ffi.Void>) _generateCustomPts = _lib.lookupFunction<
        ffi.Uint64 Function(ffi.Pointer<ffi.Void>),
        int Function(
            ffi.Pointer<ffi.Void>)>('trtc_cloud_generate_custom_pts');
  late final int Function(ffi.Pointer<ffi.Void>, bool, int, int) _enableLocalVideoCustomProcess = _lib.lookupFunction<
        ffi.Int32 Function(
            ffi.Pointer<ffi.Void>, ffi.Bool, ffi.Int32, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, bool, int,
            int)>('trtc_cloud_enable_local_video_custom_process');
  late final trtc_video_frame_callback Function(
      ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextCreated>>,
      ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnProcessVideoFrame>>,
      ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextDestroy>>)
      _createVideoFrameCallback = _lib.lookupFunction<
        trtc_video_frame_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextCreated>>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnProcessVideoFrame>>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextDestroy>>),
        trtc_video_frame_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextCreated>>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnProcessVideoFrame>>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextDestroy>>)>('trtc_cloud_create_video_frame_callback');
  late final void Function(trtc_video_frame_callback) _resetVideoFrameCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_video_frame_callback),
        void Function(trtc_video_frame_callback)>('trtc_cloud_reset_video_frame_callback');
  late final void Function(trtc_video_frame_callback) _destroyVideoFrameCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_video_frame_callback),
        void Function(trtc_video_frame_callback)>('trtc_cloud_destroy_video_frame_callback');
  late final int Function(ffi.Pointer<ffi.Void>, trtc_video_frame_callback) _setLocalVideoCustomProcessCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, trtc_video_frame_callback),
        int Function(ffi.Pointer<ffi.Void>, trtc_video_frame_callback)>('trtc_cloud_set_local_video_custom_process_callback');
  late final trtc_video_render_callback Function(
          ffi.Pointer<ffi.Void>,
          ffi.Pointer<
              ffi.NativeFunction<TRTCVideoRenderCallbackOnRenderVideoFrame>>)
      _createVideoRenderCallback = _lib.lookupFunction<
        trtc_video_render_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoRenderCallbackOnRenderVideoFrame>>),
        trtc_video_render_callback Function(
            ffi.Pointer<ffi.Void>,
            ffi.Pointer<
                ffi.NativeFunction<TRTCVideoRenderCallbackOnRenderVideoFrame>>)>('trtc_cloud_create_video_render_callback');
  late final void Function(trtc_video_render_callback) _resetVideoRenderCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_video_render_callback),
        void Function(trtc_video_render_callback)>('trtc_cloud_reset_video_render_callback');
  late final void Function(trtc_video_render_callback) _destroyVideoRenderCallback = _lib.lookupFunction<
        ffi.Void Function(trtc_video_render_callback),
        void Function(trtc_video_render_callback)>('trtc_cloud_destroy_video_render_callback');
  late final int Function(
      ffi.Pointer<ffi.Void>, int, int, trtc_video_frame_callback)
      _setLocalVideoRenderCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32,
            trtc_video_frame_callback),
        int Function(ffi.Pointer<ffi.Void>, int, int,
            trtc_video_frame_callback)>('trtc_cloud_set_local_video_render_callback');
  late final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int,
      int, trtc_video_render_callback)
      _setRemoteVideoRenderCallback = _lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>,
            ffi.Int32, ffi.Int32, trtc_video_render_callback),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>, int, int,
            trtc_video_render_callback)>('trtc_cloud_set_remote_video_render_callback');
  late final ffi.Pointer<ffi.Void> Function(
      ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>, int)
      _copyNativeMemery = _lib.lookupFunction<
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>, ffi.Int32),
        ffi.Pointer<ffi.Void> Function(
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>,
            int)>('trtc_cloud_copy_native_memery');

  static TRTCFFIBindings load() => TRTCFFIBindings._(loadSdkLibrary());

  ffi.Pointer<ffi.Void> getInstance(ffi.Pointer<ffi.Void> context) =>
      _getInstance(context);
  int destroyInstance(ffi.Pointer<ffi.Void> instance) =>
      _destroyInstance(instance);
  ffi.Pointer<ffi.Void> createSubCloud(ffi.Pointer<ffi.Void> instance) =>
      _createSubCloud(instance);
  int destroySubCloud(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Void> subCloud) =>
      _destroySubCloud(instance, subCloud);

  int enterRoom(
          ffi.Pointer<ffi.Void> instance, trtc_params_t param, int scene) =>
      _enterRoom(instance, param, scene);
  int exitRoom(ffi.Pointer<ffi.Void> instance) => _exitRoom(instance);
  int switchRole(ffi.Pointer<ffi.Void> instance, int role) =>
      _switchRole(instance, role);
  int switchRoom(
          ffi.Pointer<ffi.Void> instance, trtc_switch_room_config_t config) =>
      _switchRoom(instance, config);
  int connectOtherRoom(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> jsonParams) =>
      _connectOtherRoom(instance, jsonParams);
  int disconnectOtherRoom(ffi.Pointer<ffi.Void> instance) =>
      _disconnectOtherRoom(instance);
  int setDefaultStreamRecvMode(
          ffi.Pointer<ffi.Void> instance, bool autoRecvAudio, bool autoRecvVideo) =>
      _setDefaultStreamRecvMode(instance, autoRecvAudio, autoRecvVideo);

  int startPublishMediaStream(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<trtc_publish_target_t> target,
          ffi.Pointer<trtc_stream_encoder_param_t> params,
          ffi.Pointer<trtc_stream_mixing_config_t> config) =>
      _startPublishMediaStream(instance, target, params, config);
  int updatePublishMediaStream(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> taskId,
          ffi.Pointer<trtc_publish_target_t> target,
          ffi.Pointer<trtc_stream_encoder_param_t> params,
          ffi.Pointer<trtc_stream_mixing_config_t> config) =>
      _updatePublishMediaStream(instance, taskId, target, params, config);
  int stopPublishMediaStream(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> taskId) =>
      _stopPublishMediaStream(instance, taskId);

  int startLocalAudio(ffi.Pointer<ffi.Void> instance, int quality) =>
      _startLocalAudio(instance, quality);
  int stopLocalAudio(ffi.Pointer<ffi.Void> instance) =>
      _stopLocalAudio(instance);
  int muteLocalAudio(ffi.Pointer<ffi.Void> instance, bool mute) =>
      _muteLocalAudio(instance, mute);
  int muteRemoteAudio(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> userId, bool mute) =>
      _muteRemoteAudio(instance, userId, mute);
  int muteAllRemoteAudio(ffi.Pointer<ffi.Void> instance, bool mute) =>
      _muteAllRemoteAudio(instance, mute);
  int setRemoteAudioVolume(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> userId, int volume) =>
      _setRemoteAudioVolume(instance, userId, volume);
  int setAudioCaptureVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setAudioCaptureVolume(instance, volume);
  int getAudioCaptureVolume(ffi.Pointer<ffi.Void> instance) =>
      _getAudioCaptureVolume(instance);
  int setAudioPlayoutVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setAudioPlayoutVolume(instance, volume);
  int getAudioPlayoutVolume(ffi.Pointer<ffi.Void> instance) =>
      _getAudioPlayoutVolume(instance);
  int startLocalRecording(
          ffi.Pointer<ffi.Void> instance, trtc_local_recording_params_t params) =>
      _startLocalRecording(instance, params);
  int stopLocalRecording(ffi.Pointer<ffi.Void> instance) =>
      _stopLocalRecording(instance);

  ffi.Pointer<ffi.Void> getDeviceManager(ffi.Pointer<ffi.Void> instance) =>
      _getDeviceManager(instance);
  ffi.Pointer<ffi.Void> getAudioEffectManager(ffi.Pointer<ffi.Void> instance) =>
      _getAudioEffectManager(instance);
  ffi.Pointer<ffi.Void> getAITranscriberManager(ffi.Pointer<ffi.Void> instance) =>
      _getAITranscriberManager(instance);

  ffi.Pointer<ffi.Char> getSDKVersion(ffi.Pointer<ffi.Void> instance) =>
      _getSDKVersion(instance);
  int setLogParams(ffi.Pointer<ffi.Void> instance, trtc_log_param_t param) =>
      _setLogParams(instance, param);
  int showDebugView(ffi.Pointer<ffi.Void> instance, int showType) =>
      _showDebugView(instance, showType);
  int setLogCallback(ffi.Pointer<ffi.Void> instance, trtc_log_callback callback) =>
      _setLogCallback(instance, callback);
  trtc_log_callback createLogCallback(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TRTCLogCallbackOnLog>> onLog) =>
      _createLogCallback(instance, onLog);
  void resetLogCallback(trtc_log_callback callback) =>
      _resetLogCallback(callback);
  void destroyLogCallback(trtc_log_callback callback) =>
      _destroyLogCallback(callback);

  ffi.Pointer<ffi.Char> callExperimentalApi(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> jsonStr) =>
      _callExperimentalApi(instance, jsonStr);

  void writeLog(int level, ffi.Pointer<ffi.Char> location,
          ffi.Pointer<ffi.Char> tag, ffi.Pointer<ffi.Char> message) =>
      _writeLog(level, location, tag, message);

  int startLocalPreview(ffi.Pointer<ffi.Void> instance, bool frontCamera,
          ffi.Pointer<ffi.Void> view) =>
      _startLocalPreview(instance, frontCamera, view);
  int stopLocalPreview(ffi.Pointer<ffi.Void> instance) =>
      _stopLocalPreview(instance);
  int updateLocalView(ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Void> view) =>
      _updateLocalView(instance, view);
  int startRemoteView(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType,
          ffi.Pointer<ffi.Void> view) =>
      _startRemoteView(instance, userId, streamType, view);
  int updateRemoteView(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType,
          ffi.Pointer<ffi.Void> view) =>
      _updateRemoteView(instance, userId, streamType, view);
  int stopRemoteView(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType) =>
      _stopRemoteView(instance, userId, streamType);
  int muteRemoteVideoStream(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType, bool mute) =>
      _muteRemoteVideoStream(instance, userId, streamType, mute);
  int setLocalRenderParams(ffi.Pointer<ffi.Void> instance, int rotation,
          int fillMode, int mirrorType) =>
      _setLocalRenderParams(instance, rotation, fillMode, mirrorType);
  int setRemoteRenderParams(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType,
          trtc_render_params_t param) =>
      _setRemoteRenderParams(instance, userId, streamType, param);
  int setVideoMuteImage(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<trtc_image_buffer_t> image, int fps) =>
      _setVideoMuteImage(instance, image, fps);
  int snapshotVideo(ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> userId,
          int streamType, int sourceType) =>
      _snapshotVideo(instance, userId, streamType, sourceType);
  int setWaterMark(ffi.Pointer<ffi.Void> instance, int streamType,
          ffi.Pointer<ffi.Char> srcData, int srcType, int width, int height,
          double xOffset, double yOffset, double fWidthRatio,
          bool isVisibleOnLocalPreview) =>
      _setWaterMark(instance, streamType, srcData, srcType, width, height,
          xOffset, yOffset, fWidthRatio, isVisibleOnLocalPreview);

  int startScreenCapture(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Void> view, int type,
          ffi.Pointer<trtc_video_enc_param_t> param) =>
      _startScreenCapture(instance, view, type, param);
  int stopScreenCapture(ffi.Pointer<ffi.Void> instance) =>
      _stopScreenCapture(instance);
  int pauseScreenCapture(ffi.Pointer<ffi.Void> instance) =>
      _pauseScreenCapture(instance);
  int resumeScreenCapture(ffi.Pointer<ffi.Void> instance) =>
      _resumeScreenCapture(instance);

  int muteLocalVideo(
          ffi.Pointer<ffi.Void> instance, int streamType, bool mute) =>
      _muteLocalVideo(instance, streamType, mute);
  int muteAllRemoteVideoStreams(ffi.Pointer<ffi.Void> instance, bool mute) =>
      _muteAllRemoteVideoStreams(instance, mute);
  int stopAllRemoteView(ffi.Pointer<ffi.Void> instance) =>
      _stopAllRemoteView(instance);
  int setVideoEncoderParam(
          ffi.Pointer<ffi.Void> instance, trtc_video_enc_param_t param) =>
      _setVideoEncoderParam(instance, param);
  int setVideoEncoderMirror(ffi.Pointer<ffi.Void> instance, bool mirror) =>
      _setVideoEncoderMirror(instance, mirror);
  int setNetworkQosParam(
          ffi.Pointer<ffi.Void> instance, trtc_network_qos_param_t param) =>
      _setNetworkQosParam(instance, param);
  int enableSmallVideoStream(ffi.Pointer<ffi.Void> instance, bool enable,
          trtc_video_enc_param_t param) =>
      _enableSmallVideoStream(instance, enable, param);
  int setRemoteVideoStreamType(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int streamType) =>
      _setRemoteVideoStreamType(instance, userId, streamType);
  int setSubStreamEncoderParam(
          ffi.Pointer<ffi.Void> instance,
          int videoResolution,
          int resMode,
          int videoFps,
          int videoBitrate,
          int minVideoBitrate,
          bool enableAdjustRes) =>
      _setSubStreamEncoderParam(instance, videoResolution, resMode, videoFps,
          videoBitrate, minVideoBitrate, enableAdjustRes);

  int enableAudioVolumeEvaluation(ffi.Pointer<ffi.Void> instance, bool enable,
          trtc_audio_volume_evaluate_params_t params) =>
      _enableAudioVolumeEvaluation(instance, enable, params);
  int setBeautyStyle(ffi.Pointer<ffi.Void> instance, int style, int beauty,
          int white, int ruddiness) =>
      _setBeautyStyle(instance, style, beauty, white, ruddiness);
  int startSystemAudioLoopback(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> deviceName) =>
      _startSystemAudioLoopback(instance, deviceName);
  int stopSystemAudioLoopback(ffi.Pointer<ffi.Void> instance) =>
      _stopSystemAudioLoopback(instance);
  int setSystemAudioLoopbackVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setSystemAudioLoopbackVolume(instance, volume);

  int enableCustomAudioCapture(ffi.Pointer<ffi.Void> instance, bool enable) =>
      _enableCustomAudioCapture(instance, enable);
  int sendCustomAudioData(
          ffi.Pointer<ffi.Void> instance, trtc_audio_frame_t frame) =>
      _sendCustomAudioData(instance, frame);
  int sendCustomCmdMsg(ffi.Pointer<ffi.Void> instance, int cmdId,
          ffi.Pointer<ffi.Uint8> data, int dataSize, bool reliable,
          bool ordered) =>
      _sendCustomCmdMsg(instance, cmdId, data, dataSize, reliable, ordered);
  int sendSEIMsg(ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Uint8> data,
          int dataSize, int repeatCount) =>
      _sendSEIMsg(instance, data, dataSize, repeatCount);

  int startSpeedTest(
          ffi.Pointer<ffi.Void> instance, trtc_speed_test_params_t params) =>
      _startSpeedTest(instance, params);
  int stopSpeedTest(ffi.Pointer<ffi.Void> instance) =>
      _stopSpeedTest(instance);

  int setGravitySensorAdaptiveMode(
          ffi.Pointer<ffi.Void> instance, int mode) =>
      _setGravitySensorAdaptiveMode(instance, mode);
  int getScreenCaptureSourceList(
          ffi.Pointer<ffi.Void> instance,
          trtc_size_t thumbnail,
          trtc_size_t icon,
          ffi.Pointer<trtc_screen_capture_source_list> sourceList,
          ffi.Pointer<ffi.Int32> count) =>
      _getScreenCaptureSourceList(instance, thumbnail, icon, sourceList, count);
  int getScreenCaptureSourcesInfo(trtc_screen_capture_source_list sourceList,
          int index, ffi.Pointer<trtc_screen_capture_source_info_t> info) =>
      _getScreenCaptureSourcesInfo(sourceList, index, info);
  void releaseScreenCaptureSourcesList(
          trtc_screen_capture_source_list sourceList) =>
      _releaseScreenCaptureSourcesList(sourceList);
  int selectScreenCaptureTarget(ffi.Pointer<ffi.Void> instance,
          trtc_screen_capture_source_info_t source, trtc_rect_t rect,
          trtc_screen_capture_property_t property) =>
      _selectScreenCaptureTarget(instance, source, rect, property);
  int addExcludedShareWindow(ffi.Pointer<ffi.Void> instance, int windowId) =>
      _addExcludedShareWindow(instance, windowId);
  int removeExcludedShareWindow(ffi.Pointer<ffi.Void> instance, int windowId) =>
      _removeExcludedShareWindow(instance, windowId);
  int removeAllExcludedShareWindows(ffi.Pointer<ffi.Void> instance) =>
      _removeAllExcludedShareWindows(instance);
  int addIncludedShareWindow(ffi.Pointer<ffi.Void> instance, int windowId) =>
      _addIncludedShareWindow(instance, windowId);
  int removeIncludedShareWindow(ffi.Pointer<ffi.Void> instance, int windowId) =>
      _removeIncludedShareWindow(instance, windowId);
  int removeAllIncludedShareWindows(ffi.Pointer<ffi.Void> instance) =>
      _removeAllIncludedShareWindows(instance);

  int setAudioFrameCallback(
          ffi.Pointer<ffi.Void> instance, trtc_audio_frame_callback callback) =>
      _setAudioFrameCallback(instance, callback);
  trtc_audio_frame_callback createAudioFrameCallback(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnCaptured>>
              onCaptured,
          ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnLocalProcessed>>
              onLocalProcessed,
          ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnPlay>> onPlay,
          ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedPlay>>
              onMixedPlay,
          ffi.Pointer<ffi.NativeFunction<TRTCAudioFrameCallbackOnMixedAll>>
              onMixedAll) =>
      _createAudioFrameCallback(
          instance, onCaptured, onLocalProcessed, onPlay, onMixedPlay, onMixedAll);
  void resetAudioFrameCallback(trtc_audio_frame_callback callback) =>
      _resetAudioFrameCallback(callback);
  void destroyAudioFrameCallback(trtc_audio_frame_callback callback) =>
      _destroyAudioFrameCallback(callback);
  int setCapturedAudioFrameCallbackFormat(ffi.Pointer<ffi.Void> instance,
          trtc_audio_frame_callback_format_t format) =>
      _setCapturedAudioFrameCallbackFormat(instance, format);
  int setLocalProcessedAudioFrameCallbackFormat(ffi.Pointer<ffi.Void> instance,
          trtc_audio_frame_callback_format_t format) =>
      _setLocalProcessedAudioFrameCallbackFormat(instance, format);
  int setMixedPlayAudioFrameCallbackFormat(ffi.Pointer<ffi.Void> instance,
          trtc_audio_frame_callback_format_t format) =>
      _setMixedPlayAudioFrameCallbackFormat(instance, format);

  int switchRoleWithPrivateMapKey(ffi.Pointer<ffi.Void> instance, int role,
          ffi.Pointer<ffi.Char> privateMapKey) =>
      _switchRoleWithPrivateMapKey(instance, role, privateMapKey);
  int updateOtherRoomForwardMode(
          ffi.Pointer<ffi.Void> instance, ffi.Pointer<ffi.Char> jsonParams) =>
      _updateOtherRoomForwardMode(instance, jsonParams);
  int startPublishing(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> streamId, int streamType) =>
      _startPublishing(instance, streamId, streamType);
  int stopPublishing(ffi.Pointer<ffi.Void> instance) =>
      _stopPublishing(instance);
  int setMixTranscodingConfig(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<trtc_transcoding_config_t> config) =>
      _setMixTranscodingConfig(instance, config);
  int setVideoEncoderRotation(ffi.Pointer<ffi.Void> instance, int rotation) =>
      _setVideoEncoderRotation(instance, rotation);
  int startAudioRecording(ffi.Pointer<ffi.Void> instance,
          trtc_audio_recording_params_t params) =>
      _startAudioRecording(instance, params);
  int stopAudioRecording(ffi.Pointer<ffi.Void> instance) =>
      _stopAudioRecording(instance);
  int enable3dSpatialAudioEffect(ffi.Pointer<ffi.Void> instance, bool enabled) =>
      _enable3dSpatialAudioEffect(instance, enabled);
  int updateSelf3dSpatialPosition(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Int32> position,
          ffi.Pointer<ffi.Float> axisForward,
          ffi.Pointer<ffi.Float> axisRight,
          ffi.Pointer<ffi.Float> axisUp) =>
      _updateSelf3dSpatialPosition(
          instance, position, axisForward, axisRight, axisUp);
  int updateRemote3dSpatialPosition(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, ffi.Pointer<ffi.Int32> position) =>
      _updateRemote3dSpatialPosition(instance, userId, position);
  int set3dSpatialReceivingRange(ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId, int range) =>
      _set3dSpatialReceivingRange(instance, userId, range);
  ffi.Pointer<ffi.Void> getBeautyManager(ffi.Pointer<ffi.Void> instance) =>
      _getBeautyManager(instance);
  int setSubStreamMixVolume(ffi.Pointer<ffi.Void> instance, int volume) =>
      _setSubStreamMixVolume(instance, volume);
  int enableCustomVideoCapture(
          ffi.Pointer<ffi.Void> instance, int streamType, bool enable) =>
      _enableCustomVideoCapture(instance, streamType, enable);
  int sendCustomVideoData(ffi.Pointer<ffi.Void> instance, int streamType,
          trtc_video_frame_t frame) =>
      _sendCustomVideoData(instance, streamType, frame);
  int enableMixExternalAudioFrame(ffi.Pointer<ffi.Void> instance,
          bool enablePublish, bool enablePlayout) =>
      _enableMixExternalAudioFrame(instance, enablePublish, enablePlayout);
  int mixExternalAudioFrame(
          ffi.Pointer<ffi.Void> instance, trtc_audio_frame_t frame) =>
      _mixExternalAudioFrame(instance, frame);
  int setMixExternalAudioVolume(ffi.Pointer<ffi.Void> instance,
          int publishVolume, int playoutVolume) =>
      _setMixExternalAudioVolume(instance, publishVolume, playoutVolume);
  int generateCustomPts(ffi.Pointer<ffi.Void> instance) =>
      _generateCustomPts(instance);
  int enableLocalVideoCustomProcess(ffi.Pointer<ffi.Void> instance, bool enable,
          int pixelFormat, int bufferType) =>
      _enableLocalVideoCustomProcess(instance, enable, pixelFormat, bufferType);
  trtc_video_frame_callback createVideoFrameCallback(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextCreated>>
              onGlContextCreated,
          ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnProcessVideoFrame>>
              onProcessVideoFrame,
          ffi.Pointer<ffi.NativeFunction<TRTCVideoFrameCallbackOnGlContextDestroy>>
              onGlContextDestroy) =>
      _createVideoFrameCallback(instance, onGlContextCreated,
          onProcessVideoFrame, onGlContextDestroy);
  void resetVideoFrameCallback(trtc_video_frame_callback callback) =>
      _resetVideoFrameCallback(callback);
  void destroyVideoFrameCallback(trtc_video_frame_callback callback) =>
      _destroyVideoFrameCallback(callback);
  int setLocalVideoCustomProcessCallback(ffi.Pointer<ffi.Void> instance,
          trtc_video_frame_callback callback) =>
      _setLocalVideoCustomProcessCallback(instance, callback);
  trtc_video_render_callback createVideoRenderCallback(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.NativeFunction<TRTCVideoRenderCallbackOnRenderVideoFrame>>
              onRenderVideoFrame) =>
      _createVideoRenderCallback(instance, onRenderVideoFrame);
  void resetVideoRenderCallback(trtc_video_render_callback callback) =>
      _resetVideoRenderCallback(callback);
  void destroyVideoRenderCallback(trtc_video_render_callback callback) =>
      _destroyVideoRenderCallback(callback);
  int setLocalVideoRenderCallback(ffi.Pointer<ffi.Void> instance,
          int pixelFormat, int bufferType, trtc_video_frame_callback callback) =>
      _setLocalVideoRenderCallback(
          instance, pixelFormat, bufferType, callback);
  int setRemoteVideoRenderCallback(
          ffi.Pointer<ffi.Void> instance,
          ffi.Pointer<ffi.Char> userId,
          int pixelFormat,
          int bufferType,
          trtc_video_render_callback callback) =>
      _setRemoteVideoRenderCallback(
          instance, userId, pixelFormat, bufferType, callback);
  ffi.Pointer<ffi.Void> copyNativeMemery(ffi.Pointer<ffi.Void> dst,
          ffi.Pointer<ffi.Void> src, int size) =>
      _copyNativeMemery(dst, src, size);
}
