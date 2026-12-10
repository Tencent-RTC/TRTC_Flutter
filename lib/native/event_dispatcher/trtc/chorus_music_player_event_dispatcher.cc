// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#include "chorus_music_player_event_dispatcher.h"
#include <type_traits>
#include "../event_dispatcher_common.h"

static_assert(
    std::is_same<decltype(&TRTCEventOnChorusError), tx_chorus_callback_on_error_handler>::value,
    "TRTCEventOnChorusError signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnChorusRequireLoadMusic),
                           tx_chorus_callback_on_require_load_music_handler>::value,
              "TRTCEventOnChorusRequireLoadMusic signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnChorusMusicLoadProgress),
                           tx_chorus_callback_on_music_load_progress_handler>::value,
              "TRTCEventOnChorusMusicLoadProgress signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnChorusMusicLoadSucceed),
                           tx_chorus_callback_on_music_load_succeed_handler>::value,
              "TRTCEventOnChorusMusicLoadSucceed signature mismatch");
static_assert(
    std::is_same<decltype(&TRTCEventOnChorusStarted), tx_chorus_callback_on_started_handler>::value,
    "TRTCEventOnChorusStarted signature mismatch");
static_assert(
    std::is_same<decltype(&TRTCEventOnChorusPaused), tx_chorus_callback_on_paused_handler>::value,
    "TRTCEventOnChorusPaused signature mismatch");
static_assert(
    std::is_same<decltype(&TRTCEventOnChorusResumed), tx_chorus_callback_on_resumed_handler>::value,
    "TRTCEventOnChorusResumed signature mismatch");
static_assert(
    std::is_same<decltype(&TRTCEventOnChorusStopped), tx_chorus_callback_on_stopped_handler>::value,
    "TRTCEventOnChorusStopped signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnChorusMusicProgressUpdated),
                           tx_chorus_callback_on_music_progress_updated_handler>::value,
              "TRTCEventOnChorusMusicProgressUpdated signature mismatch");

namespace chorus_music_player_event_dispatcher {

using trtc_event_dispatcher_common::FindPort;
using trtc_event_dispatcher_common::Message;

Trtc_Dart_Port ChorusPort(tx_chorus_music_player instance) {
  return FindPort(kTRTCEventTypeChorus, instance);
}
}  // namespace chorus_music_player_event_dispatcher

namespace chorus = chorus_music_player_event_dispatcher;

#define CHORUS_GET_PORT_OR_RETURN(instance)           \
  Trtc_Dart_Port port = chorus::ChorusPort(instance); \
  if (port == 0)                                      \
    return;

void TRTCEventOnChorusError(tx_chorus_music_player instance,
                            int err_code,
                            const char* err_msg,
                            const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventError);
  m.AddInt32(err_code);
  m.AddString(err_msg != nullptr ? err_msg : "");
  m.Post(port);
}

void TRTCEventOnChorusRequireLoadMusic(tx_chorus_music_player instance,
                                       const char* music_id,
                                       const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventRequireLoadMusic);
  m.AddString(music_id);
  m.Post(port);
}

void TRTCEventOnChorusMusicLoadProgress(tx_chorus_music_player instance,
                                        const char* music_id,
                                        float progress,
                                        const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventMusicLoadProgress);
  m.AddString(music_id);
  m.AddDouble(progress);
  m.Post(port);
}

void TRTCEventOnChorusMusicLoadSucceed(tx_chorus_music_player instance,
                                       const char* music_id,
                                       const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventMusicLoadSucceed);
  m.AddString(music_id);
  m.Post(port);
}

void TRTCEventOnChorusStarted(tx_chorus_music_player instance, const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message(kChorusEventStarted).Post(port);
}

void TRTCEventOnChorusPaused(tx_chorus_music_player instance, const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message(kChorusEventPaused).Post(port);
}

void TRTCEventOnChorusResumed(tx_chorus_music_player instance, const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message(kChorusEventResumed).Post(port);
}

void TRTCEventOnChorusStopped(tx_chorus_music_player instance,
                              int reason,
                              const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventStopped);
  m.AddInt32(reason);
  m.Post(port);
}

void TRTCEventOnChorusMusicProgressUpdated(tx_chorus_music_player instance,
                                           int64_t progress_ms,
                                           int64_t duration_ms,
                                           const void* /*user_data*/) {
  CHORUS_GET_PORT_OR_RETURN(instance);
  chorus::Message m(kChorusEventMusicProgressUpdated);
  m.AddInt64(progress_ms);
  m.AddInt64(duration_ms);
  m.Post(port);
}
