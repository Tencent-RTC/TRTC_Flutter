// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_CHORUS_MUSIC_PLAYER_EVENT_DISPATCHER_H_
#define SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_CHORUS_MUSIC_PLAYER_EVENT_DISPATCHER_H_

#include <stdint.h>

#include "../../dart_api_dl/dart_api_dl.h"
#include "../../sdk/tx_chorus_music_player.h"

enum TRTCChorusEventId {
  kChorusEventError = 1,
  kChorusEventRequireLoadMusic = 2,
  kChorusEventMusicLoadProgress = 3,
  kChorusEventMusicLoadSucceed = 4,
  kChorusEventStarted = 5,
  kChorusEventPaused = 6,
  kChorusEventResumed = 7,
  kChorusEventStopped = 8,
  kChorusEventMusicProgressUpdated = 9,
};

#ifdef __cplusplus
extern "C" {
#endif

TRTC_FFI_EXPORT void TRTCEventOnChorusError(tx_chorus_music_player instance,
                                            int err_code,
                                            const char* err_msg,
                                            const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusRequireLoadMusic(tx_chorus_music_player instance,
                                                       const char* music_id,
                                                       const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusMusicLoadProgress(tx_chorus_music_player instance,
                                                        const char* music_id,
                                                        float progress,
                                                        const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusMusicLoadSucceed(tx_chorus_music_player instance,
                                                       const char* music_id,
                                                       const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusStarted(tx_chorus_music_player instance,
                                              const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusPaused(tx_chorus_music_player instance,
                                             const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusResumed(tx_chorus_music_player instance,
                                              const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusStopped(tx_chorus_music_player instance,
                                              int reason,
                                              const void* user_data);
TRTC_FFI_EXPORT void TRTCEventOnChorusMusicProgressUpdated(tx_chorus_music_player instance,
                                                           int64_t progress_ms,
                                                           int64_t duration_ms,
                                                           const void* user_data);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_FLUTTER_LIB_NATIVE_EVENT_DISPATCHER_TRTC_CHORUS_MUSIC_PLAYER_EVENT_DISPATCHER_H_
