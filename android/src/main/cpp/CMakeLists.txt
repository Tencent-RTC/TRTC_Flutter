cmake_minimum_required(VERSION 3.18)
project(trtc_flutter_sdk LANGUAGES CXX)

add_library(tencent_rtc_sdk_plugin SHARED
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/dart_api_dl/dart_api_dl.cc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher/trtc/trtc_event_dispatcher.cc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher/trtc/chorus_music_player_event_dispatcher.cc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher/trtc/ai_transcriber_manager_event_dispatcher.cc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher/trtc/audio_effect_manager_event_dispatcher.cc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/renderer/trtc_video_renderer.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/renderer/trtc_video_stream.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/renderer/trtc_video_stream_manager.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/renderer/trtc_video_renderer_manager.cpp
  trtc_video_renderer_android.cpp
  trtc_android_jni.cpp
)

target_include_directories(tencent_rtc_sdk_plugin PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/sdk
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/dart_api_dl
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/event_dispatcher/trtc
  ${CMAKE_CURRENT_SOURCE_DIR}/../../../../lib/native/renderer
)

set_target_properties(tencent_rtc_sdk_plugin PROPERTIES
  CXX_VISIBILITY_PRESET default
)

find_library(log-lib log)
find_library(dl-lib dl)
target_link_libraries(tencent_rtc_sdk_plugin
  ${log-lib}
  ${dl-lib}
  android
  EGL
  GLESv2
)
