// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "FlutterEventBus.mm"
#include "LiteAVPlugin.mm"
#include "platformview/TRTCPlatformView.mm"
#include "platformview/VideoPlatformViewFactory.mm"
#include "texture/TextureManager.mm"
#include "trtc/TRTCNativeBridge.mm"
#include "trtc/TRTCPlugin.mm"
#include "trtc/TRTCReplayKitPlugin.mm"
#include "trtc/trtc_video_renderer_apple.mm"

#include "../lib/native/dart_api_dl/dart_api_dl.cc"
#include "../lib/native/event_dispatcher/trtc/ai_transcriber_manager_event_dispatcher.cc"
#include "../lib/native/event_dispatcher/trtc/audio_effect_manager_event_dispatcher.cc"
#include "../lib/native/event_dispatcher/trtc/chorus_music_player_event_dispatcher.cc"
#include "../lib/native/event_dispatcher/trtc/trtc_event_dispatcher.cc"
#include "../lib/native/renderer/trtc_video_renderer.cpp"
#include "../lib/native/renderer/trtc_video_renderer_manager.cpp"
#include "../lib/native/renderer/trtc_video_stream.cpp"
#include "../lib/native/renderer/trtc_video_stream_manager.cpp"
