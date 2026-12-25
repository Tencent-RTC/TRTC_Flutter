// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_EVENT_DISPATCHER_TRTC_TRTC_EVENT_DISPATCHER_H
#define LIB_NATIVE_EVENT_DISPATCHER_TRTC_TRTC_EVENT_DISPATCHER_H

#include <stdint.h>

#include "../../dart_api_dl/dart_api_dl.h"
#include "../../sdk/trtc_cloud.h"
#include "../../sdk/trtc_cloud_callback.h"
#include "../../sdk/tx_device_manager.h"

#ifdef __cplusplus
extern "C" {
#endif

TRTC_FFI_EXPORT intptr_t TRTCInitDartApiDL(void* data);
TRTC_FFI_EXPORT void TRTCEventBindPort(int32_t kind, void* instance, int64_t send_port);
TRTC_FFI_EXPORT void TRTCEventUnbindPort(int32_t kind, void* instance, int64_t send_port);
TRTC_FFI_EXPORT void TRTCRegisterObserver(int64_t send_port, trtc_cloud instance);
TRTC_FFI_EXPORT void TRTCUnRegisterObserver(trtc_cloud instance);
TRTC_FFI_EXPORT void TRTCReleaseCloudCallback(trtc_cloud instance);
TRTC_FFI_EXPORT void TRTCUnbindVideoStreams(trtc_cloud instance);
TRTC_FFI_EXPORT int32_t TRTCBindVideoStream(trtc_cloud instance,
                                            const char* user_id,
                                            int stream_type,
                                            int64_t view_id);
TRTC_FFI_EXPORT void TRTCUnbindVideoStream(trtc_cloud instance,
                                           const char* user_id,
                                           int stream_type);
TRTC_FFI_EXPORT void TRTCUnbindVideoStreamByViewId(int64_t view_id);
TRTC_FFI_EXPORT void TRTCSetVideoRenderFillMode(trtc_cloud instance,
                                                const char* user_id,
                                                int stream_type,
                                                int fill_mode);
TRTC_FFI_EXPORT void TRTCEventOnLog(trtc_cloud instance,
                                    const char* log,
                                    int log_level,
                                    const char* module);

TRTC_FFI_EXPORT void TRTCEventOnCapturedAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame);
TRTC_FFI_EXPORT void TRTCEventOnLocalProcessedAudioFrame(trtc_cloud instance,
                                                         trtc_audio_frame_t* frame);
TRTC_FFI_EXPORT void TRTCEventOnPlayAudioFrame(trtc_cloud instance,
                                               trtc_audio_frame_t* frame,
                                               const char* user_id);
TRTC_FFI_EXPORT void TRTCEventOnMixedPlayAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame);
TRTC_FFI_EXPORT void TRTCEventOnMixedAllAudioFrame(trtc_cloud instance, trtc_audio_frame_t* frame);
TRTC_FFI_EXPORT void TRTCEventOnDeviceChanged(tx_device_manager instance,
                                              const char* device_id,
                                              tx_media_device_type_e type,
                                              tx_media_device_state_e state);

#ifdef __cplusplus
}
#endif

#endif  // LIB_NATIVE_EVENT_DISPATCHER_TRTC_TRTC_EVENT_DISPATCHER_H
