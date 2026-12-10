// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#include "audio_effect_manager_event_dispatcher.h"

#include <type_traits>

#include "../../common/sdk_symbol.h"
#include "../event_dispatcher_common.h"

static_assert(std::is_same<decltype(&TRTCEventOnMusicPlayStart),
                           tx_music_play_observer_on_start_handler>::value,
              "TRTCEventOnMusicPlayStart signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMusicPlayProgress),
                           tx_music_play_observer_on_play_progress_handler>::value,
              "TRTCEventOnMusicPlayProgress signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMusicPlayComplete),
                           tx_music_play_observer_on_complete_handler>::value,
              "TRTCEventOnMusicPlayComplete signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMusicPreloadProgress),
                           tx_music_preload_observer_on_load_progress_handler>::value,
              "TRTCEventOnMusicPreloadProgress signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnMusicPreloadError),
                           tx_music_preload_observer_on_load_error_handler>::value,
              "TRTCEventOnMusicPreloadError signature mismatch");

namespace audio_effect_manager_event_dispatcher {

using trtc_event_dispatcher_common::FindPort;
using trtc_event_dispatcher_common::Message;

Trtc_Dart_Port AudioEffectPort(tx_audio_effect_manager instance) {
  return FindPort(kTRTCEventTypeAudioEffect, instance);
}

}  // namespace audio_effect_manager_event_dispatcher

namespace audio_effect = audio_effect_manager_event_dispatcher;

#define AUDIO_EFFECT_GET_PORT_OR_RETURN(instance)                \
  Trtc_Dart_Port port = audio_effect::AudioEffectPort(instance); \
  if (port == 0)                                                 \
    return;

void TRTCEventOnMusicPlayStart(tx_audio_effect_manager instance,
                               int music_id,
                               int err_code,
                               const void* /*user_data*/) {
  AUDIO_EFFECT_GET_PORT_OR_RETURN(instance);
  audio_effect::Message m(kMusicEventPlayStart);
  m.AddInt32(music_id);
  m.AddInt32(err_code);
  m.Post(port);
}

void TRTCEventOnMusicPlayProgress(tx_audio_effect_manager instance,
                                  int music_id,
                                  int64_t cur_pts_ms,
                                  int64_t duration_ms,
                                  const void* /*user_data*/) {
  AUDIO_EFFECT_GET_PORT_OR_RETURN(instance);
  audio_effect::Message m(kMusicEventPlayProgress);
  m.AddInt32(music_id);
  m.AddInt64(cur_pts_ms);
  m.AddInt64(duration_ms);
  m.Post(port);
}

void TRTCEventOnMusicPlayComplete(tx_audio_effect_manager instance,
                                  int music_id,
                                  int err_code,
                                  const void* /*user_data*/) {
  AUDIO_EFFECT_GET_PORT_OR_RETURN(instance);
  audio_effect::Message m(kMusicEventPlayComplete);
  m.AddInt32(music_id);
  m.AddInt32(err_code);
  m.Post(port);
}

void TRTCEventOnMusicPreloadProgress(tx_audio_effect_manager instance,
                                     int music_id,
                                     int progress,
                                     const void* /*user_data*/) {
  AUDIO_EFFECT_GET_PORT_OR_RETURN(instance);
  audio_effect::Message m(kMusicEventPreloadProgress);
  m.AddInt32(music_id);
  m.AddInt32(progress);
  m.Post(port);
}

void TRTCEventOnMusicPreloadError(tx_audio_effect_manager instance,
                                  int music_id,
                                  int error_code,
                                  const void* /*user_data*/) {
  AUDIO_EFFECT_GET_PORT_OR_RETURN(instance);
  audio_effect::Message m(kMusicEventPreloadError);
  m.AddInt32(music_id);
  m.AddInt32(error_code);
  m.Post(port);
}

tx_music_play_observer TRTCCreateMusicPlayObserver(tx_audio_effect_manager instance) {
  if (instance == nullptr)
    return nullptr;
  auto create_fn = TRTC_SDK_FN(tx_audio_effect_manager_create_music_play_observer);
  if (create_fn == nullptr)
    return nullptr;
  return create_fn(instance, TRTCEventOnMusicPlayStart, TRTCEventOnMusicPlayProgress,
                   TRTCEventOnMusicPlayComplete, nullptr);
}

void TRTCDestroyMusicPlayObserver(tx_music_play_observer observer) {
  if (observer == nullptr)
    return;
  auto destroy_fn = TRTC_SDK_FN(tx_audio_effect_manager_destroy_music_play_observer);
  if (destroy_fn)
    destroy_fn(observer);
}

tx_music_preload_observer TRTCCreateMusicPreloadObserver(tx_audio_effect_manager instance) {
  if (instance == nullptr)
    return nullptr;
  auto create_fn = TRTC_SDK_FN(tx_audio_effect_manager_create_music_preload_observer);
  if (create_fn == nullptr)
    return nullptr;
  return create_fn(instance, TRTCEventOnMusicPreloadProgress, TRTCEventOnMusicPreloadError,
                   nullptr);
}

void TRTCDestroyMusicPreloadObserver(tx_music_preload_observer observer) {
  if (observer == nullptr)
    return;
  auto destroy_fn = TRTC_SDK_FN(tx_audio_effect_manager_destroy_music_preload_observer);
  if (destroy_fn)
    destroy_fn(observer);
}
