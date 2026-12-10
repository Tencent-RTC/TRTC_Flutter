// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan
#ifndef SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AI_TRANSCRIBER_MANAGER_EVENT_DISPATCHER_H_
#define SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AI_TRANSCRIBER_MANAGER_EVENT_DISPATCHER_H_

#include <stdint.h>

#include "../../dart_api_dl/dart_api_dl.h"
#include "../../sdk/tx_ai_transcriber_manager.h"

#ifdef __cplusplus
extern "C" {
#endif

TRTC_FFI_EXPORT void TRTCEventOnAITranscriberStarted(tx_ai_transcriber_manager instance,
                                                     const char* room_id,
                                                     const char* transcriber_robot_id);
TRTC_FFI_EXPORT void TRTCEventOnAITranscriberMessage(tx_ai_transcriber_manager instance,
                                                     const char* room_id,
                                                     tx_ai_transcriber_message_t* message);
TRTC_FFI_EXPORT void TRTCEventOnAITranscriberStopped(tx_ai_transcriber_manager instance,
                                                     const char* room_id,
                                                     const char* transcriber_robot_id,
                                                     int32_t reason);
TRTC_FFI_EXPORT void TRTCEventOnAITranscriberError(tx_ai_transcriber_manager instance,
                                                   const char* room_id,
                                                   const char* transcriber_robot_id,
                                                   int32_t error,
                                                   const char* error_info);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AI_TRANSCRIBER_MANAGER_EVENT_DISPATCHER_H_
