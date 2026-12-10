// Copyright (c) 2025 Tencent. All rights reserved.
// Author: kleinjia

#ifndef SDK_COMMON_MANAGER_C_TX_AI_TRANSCRIBER_MANAGER_H_
#define SDK_COMMON_MANAGER_C_TX_AI_TRANSCRIBER_MANAGER_H_

#include <stdint.h>
#include "tx_manager_define.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef void* tx_ai_transcriber_manager;
typedef void* tx_ai_transcriber_listener;

typedef struct {
  const char* transcriber_robot_id;
  const char* source_language;
  const char** user_ids_to_transcribe;
  int user_ids_count;
  const char** translation_languages;
  int translation_languages_count;
} tx_ai_transcriber_params_t;

typedef struct {
  const char* segment_id;
  const char* speaker_user_id;
  const char* source_text;
  const char** translation_texts_keys;
  const char** translation_texts_values;
  int translation_texts_count;
  int64_t timestamp;
  int is_completed;
} tx_ai_transcriber_message_t;

typedef void (*tx_ai_transcriber_listener_on_started_handler)(tx_ai_transcriber_manager instance,
                                                              const char* room_id,
                                                              const char* transcriber_robot_id);

typedef void (*tx_ai_transcriber_listener_on_message_received_handler)(
    tx_ai_transcriber_manager instance,
    const char* room_id,
    tx_ai_transcriber_message_t* message);

typedef void (*tx_ai_transcriber_listener_on_stopped_handler)(tx_ai_transcriber_manager instance,
                                                              const char* room_id,
                                                              const char* transcriber_robot_id,
                                                              int reason);

typedef void (*tx_ai_transcriber_listener_on_error_handler)(tx_ai_transcriber_manager instance,
                                                            const char* room_id,
                                                            const char* transcriber_robot_id,
                                                            int error,
                                                            const char* error_info);

// 1.1
liteav_c_api tx_ai_transcriber_listener tx_ai_transcriber_manager_create_transcriber_listener(
    tx_ai_transcriber_manager instance,
    tx_ai_transcriber_listener_on_started_handler on_started_handler,
    tx_ai_transcriber_listener_on_message_received_handler on_message_received_handler,
    tx_ai_transcriber_listener_on_stopped_handler on_stopped_handler,
    tx_ai_transcriber_listener_on_error_handler on_error_handler);

// 1.2
liteav_c_api void tx_ai_transcriber_manager_add_transcriber_listener(
    tx_ai_transcriber_manager instance,
    tx_ai_transcriber_listener listener);

// 1.3
liteav_c_api void tx_ai_transcriber_manager_remove_transcriber_listener(
    tx_ai_transcriber_manager instance,
    tx_ai_transcriber_listener listener);

// 1.4
liteav_c_api void tx_ai_transcriber_manager_destroy_transcriber_listener(
    tx_ai_transcriber_listener listener);

// 1.5
liteav_c_api int tx_ai_transcriber_manager_start_realtime_transcriber(
    tx_ai_transcriber_manager instance,
    tx_ai_transcriber_params_t* params);

// 1.6
liteav_c_api int tx_ai_transcriber_manager_stop_realtime_transcriber(
    tx_ai_transcriber_manager instance,
    const char* transcriber_robot_id);

// 1.7
liteav_c_api int tx_ai_transcriber_manager_pause_receiving_message(
    tx_ai_transcriber_manager instance);

// 1.8
liteav_c_api int tx_ai_transcriber_manager_resume_receiving_message(
    tx_ai_transcriber_manager instance);

#ifdef __cplusplus
}
#endif

#endif  // SDK_COMMON_MANAGER_C_TX_AI_TRANSCRIBER_MANAGER_H_
