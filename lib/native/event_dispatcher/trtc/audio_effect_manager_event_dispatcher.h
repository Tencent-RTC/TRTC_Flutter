// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AUDIO_EFFECT_MANAGER_EVENT_DISPATCHER_H_
#define SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AUDIO_EFFECT_MANAGER_EVENT_DISPATCHER_H_

#include <stdint.h>

#include "../../dart_api_dl/dart_api_dl.h"
#include "../../sdk/tx_audio_effect_manager.h"

enum TRTCMusicEventId {
  kMusicEventPlayStart = 1,
  kMusicEventPlayProgress = 2,
  kMusicEventPlayComplete = 3,
  kMusicEventPreloadProgress = 4,
  kMusicEventPreloadError = 5,
};

#ifdef __cplusplus
extern "C" {
#endif

// Creates the SDK music play observer. Its callbacks are posted to the
// kTRTCEventTypeAudioEffect port bound for |instance| as
// [TRTCMusicEventId, music_id, ...]. |user_data| is always null, so a callback
// that arrives after the observer is destroyed only finds a missing port.
TRTC_FFI_EXPORT tx_music_play_observer
TRTCCreateMusicPlayObserver(tx_audio_effect_manager instance);
TRTC_FFI_EXPORT void TRTCDestroyMusicPlayObserver(tx_music_play_observer observer);
TRTC_FFI_EXPORT tx_music_preload_observer
TRTCCreateMusicPreloadObserver(tx_audio_effect_manager instance);
TRTC_FFI_EXPORT void TRTCDestroyMusicPreloadObserver(tx_music_preload_observer observer);

TRTC_FFI_EXPORT void TRTCEventOnMusicPlayStart(tx_audio_effect_manager instance,
                                               int music_id,
                                               int err_code,
                                               const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnMusicPlayProgress(tx_audio_effect_manager instance,
                                                  int music_id,
                                                  int64_t cur_pts_ms,
                                                  int64_t duration_ms,
                                                  const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnMusicPlayComplete(tx_audio_effect_manager instance,
                                                  int music_id,
                                                  int err_code,
                                                  const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnMusicPreloadProgress(tx_audio_effect_manager instance,
                                                     int music_id,
                                                     int progress,
                                                     const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnMusicPreloadError(tx_audio_effect_manager instance,
                                                  int music_id,
                                                  int error_code,
                                                  const void* user_data);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_AUDIO_EFFECT_MANAGER_EVENT_DISPATCHER_H_
