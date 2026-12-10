// Copyright (c) 2026 Tencent. All rights reserved.
// Author: felixyyan

#include "ai_transcriber_manager_event_dispatcher.h"
#include <type_traits>
#include <vector>
#include "../event_dispatcher_common.h"

static_assert(std::is_same<decltype(&TRTCEventOnAITranscriberStarted),
                           tx_ai_transcriber_listener_on_started_handler>::value,
              "TRTCEventOnAITranscriberStarted signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnAITranscriberMessage),
                           tx_ai_transcriber_listener_on_message_received_handler>::value,
              "TRTCEventOnAITranscriberMessage signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnAITranscriberStopped),
                           tx_ai_transcriber_listener_on_stopped_handler>::value,
              "TRTCEventOnAITranscriberStopped signature mismatch");
static_assert(std::is_same<decltype(&TRTCEventOnAITranscriberError),
                           tx_ai_transcriber_listener_on_error_handler>::value,
              "TRTCEventOnAITranscriberError signature mismatch");

namespace ai_transcriber_manager_event_dispatcher {

using trtc_event_dispatcher_common::FindPort;
using trtc_event_dispatcher_common::Message;

Trtc_Dart_Port TranscriberPort(tx_ai_transcriber_manager instance) {
  return FindPort(kTRTCEventTypeAITranscriber, instance);
}

}  // namespace ai_transcriber_manager_event_dispatcher

namespace transcriber = ai_transcriber_manager_event_dispatcher;

void TRTCEventOnAITranscriberStarted(tx_ai_transcriber_manager instance,
                                     const char* room_id,
                                     const char* transcriber_robot_id) {
  Trtc_Dart_Port port = transcriber::TranscriberPort(instance);
  if (port == 0)
    return;
  transcriber::Message m(1);
  m.AddString(room_id);
  m.AddString(transcriber_robot_id);
  m.Post(port);
}

void TRTCEventOnAITranscriberMessage(tx_ai_transcriber_manager instance,
                                     const char* room_id,
                                     tx_ai_transcriber_message_t* message) {
  Trtc_Dart_Port port = transcriber::TranscriberPort(instance);
  if (port == 0)
    return;

  const char* segment_id = nullptr;
  const char* speaker_user_id = nullptr;
  const char* source_text = nullptr;
  std::vector<const char*> translations;
  int64_t timestamp = 0;
  bool is_completed = false;

  if (message != nullptr) {
    segment_id = message->segment_id;
    speaker_user_id = message->speaker_user_id;
    source_text = message->source_text;
    if (message->translation_texts_count > 0 && message->translation_texts_keys != nullptr &&
        message->translation_texts_values != nullptr) {
      translations.reserve(static_cast<size_t>(message->translation_texts_count) * 2);
      for (int i = 0; i < message->translation_texts_count; ++i) {
        translations.push_back(message->translation_texts_keys[i]);
        translations.push_back(message->translation_texts_values[i]);
      }
    }
    timestamp = message->timestamp;
    is_completed = message->is_completed != 0;
  }

  transcriber::Message m(2);
  m.AddString(room_id);
  m.AddString(segment_id);
  m.AddString(speaker_user_id);
  m.AddString(source_text);
  m.AddStringList(translations);
  m.AddInt64(timestamp);
  m.AddBool(is_completed);
  m.Post(port);
}

void TRTCEventOnAITranscriberStopped(tx_ai_transcriber_manager instance,
                                     const char* room_id,
                                     const char* transcriber_robot_id,
                                     int32_t reason) {
  Trtc_Dart_Port port = transcriber::TranscriberPort(instance);
  if (port == 0)
    return;
  transcriber::Message m(3);
  m.AddString(room_id);
  m.AddString(transcriber_robot_id);
  m.AddInt32(reason);
  m.Post(port);
}

void TRTCEventOnAITranscriberError(tx_ai_transcriber_manager instance,
                                   const char* room_id,
                                   const char* transcriber_robot_id,
                                   int32_t error,
                                   const char* error_info) {
  Trtc_Dart_Port port = transcriber::TranscriberPort(instance);
  if (port == 0)
    return;
  transcriber::Message m(4);
  m.AddString(room_id);
  m.AddString(transcriber_robot_id);
  m.AddInt32(error);
  m.AddString(error_info);
  m.Post(port);
}
