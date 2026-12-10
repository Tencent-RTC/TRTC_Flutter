// Copyright (c) 2026 Tencent. All rights reserved.
// Author: joeyxyliu

#ifndef SDK_TRTC_C_TX_CHORUS_MUSIC_PLAYER_H_
#define SDK_TRTC_C_TX_CHORUS_MUSIC_PLAYER_H_

#include <stdbool.h>
#include <stdint.h>

#include "trtc_cloud_type.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef void* tx_chorus_music_player;

typedef enum {
  tx_chorus_role_lead_singer = 1,
  tx_chorus_role_back_singer = 2,
  tx_chorus_role_anchor = 3,
  tx_chorus_role_audience = 4,
} tx_chorus_role;

typedef enum {
  tx_chorus_music_track_accompaniment = 1,
  tx_chorus_music_track_original_song = 2,
} tx_chorus_music_track;

typedef enum {
  tx_chorus_error_invalid_parameters = 1,
  tx_chorus_error_trtc_cloud_not_found = 2,
  tx_chorus_error_restricted_to_lead_singer = 3,
  tx_chorus_error_music_preload_required = 4,
  tx_chorus_error_music_load_failed = 5,
  tx_chorus_error_music_decode_failed = 6,
  tx_chorus_error_enter_room_failed = 7,
  tx_chorus_error_room_disconnected = 8,
  tx_chorus_error_trtc_error = 9,
} tx_chorus_error;

typedef enum {
  tx_chorus_stop_reason_stopped = 1,
  tx_chorus_stop_reason_completed = 2,
  tx_chorus_stop_reason_error = 3,
  tx_chorus_stop_reason_lead_singer_disconnected = 4,
} tx_chorus_stop_reason;

typedef struct {
  const char* music_id;
  const char* music_url;
  const char* accompany_url;
} tx_chorus_external_music_params_t;

typedef void (*tx_chorus_callback_on_error_handler)(tx_chorus_music_player instance,
                                                    int err_code,
                                                    const char* err_msg,
                                                    const void* user_data);

typedef void (*tx_chorus_callback_on_require_load_music_handler)(tx_chorus_music_player instance,
                                                                 const char* music_id,
                                                                 const void* user_data);

typedef void (*tx_chorus_callback_on_music_load_progress_handler)(tx_chorus_music_player instance,
                                                                  const char* music_id,
                                                                  float progress,
                                                                  const void* user_data);

typedef void (*tx_chorus_callback_on_music_load_succeed_handler)(tx_chorus_music_player instance,
                                                                 const char* music_id,
                                                                 const void* user_data);

typedef void (*tx_chorus_callback_on_started_handler)(tx_chorus_music_player instance,
                                                      const void* user_data);

typedef void (*tx_chorus_callback_on_paused_handler)(tx_chorus_music_player instance,
                                                     const void* user_data);

typedef void (*tx_chorus_callback_on_resumed_handler)(tx_chorus_music_player instance,
                                                      const void* user_data);

typedef void (*tx_chorus_callback_on_stopped_handler)(tx_chorus_music_player instance,
                                                      int reason,
                                                      const void* user_data);

typedef void (*tx_chorus_callback_on_music_progress_updated_handler)(
    tx_chorus_music_player instance,
    int64_t progress_ms,
    int64_t duration_ms,
    const void* user_data);

trtc_c_api tx_chorus_music_player tx_chorus_music_player_create(trtc_cloud cloud,
                                                                const char* room_id);

trtc_c_api void tx_chorus_music_player_destroy(tx_chorus_music_player instance);

trtc_c_api int tx_chorus_music_player_set_chorus_role(tx_chorus_music_player instance,
                                                      int role,
                                                      trtc_params_t* trtc_params);

trtc_c_api int tx_chorus_music_player_load_external_music(tx_chorus_music_player instance,
                                                          tx_chorus_external_music_params_t params);

trtc_c_api int tx_chorus_music_player_start(tx_chorus_music_player instance);

trtc_c_api int tx_chorus_music_player_stop(tx_chorus_music_player instance);

trtc_c_api int tx_chorus_music_player_pause(tx_chorus_music_player instance);

trtc_c_api int tx_chorus_music_player_resume(tx_chorus_music_player instance);

trtc_c_api int tx_chorus_music_player_seek(tx_chorus_music_player instance, int64_t timestamp_ms);

trtc_c_api int tx_chorus_music_player_switch_music_track(tx_chorus_music_player instance,
                                                         int track);

trtc_c_api int tx_chorus_music_player_set_playout_volume(tx_chorus_music_player instance,
                                                         int32_t volume);

trtc_c_api int tx_chorus_music_player_set_publish_volume(tx_chorus_music_player instance,
                                                         int32_t volume);

trtc_c_api int tx_chorus_music_player_set_music_pitch(tx_chorus_music_player instance, float pitch);

trtc_c_api int tx_chorus_music_player_call_experimental_api(tx_chorus_music_player instance,
                                                            const char* json_str);

trtc_c_api void tx_chorus_music_player_set_on_error_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_error_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_require_load_music_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_require_load_music_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_music_load_progress_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_music_load_progress_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_music_load_succeed_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_music_load_succeed_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_started_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_started_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_paused_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_paused_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_resumed_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_resumed_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_stopped_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_stopped_handler handler,
    const void* user_data);

trtc_c_api void tx_chorus_music_player_set_on_music_progress_updated_handler(
    tx_chorus_music_player instance,
    tx_chorus_callback_on_music_progress_updated_handler handler,
    const void* user_data);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_C_TX_CHORUS_MUSIC_PLAYER_H_
