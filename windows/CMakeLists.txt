cmake_minimum_required(VERSION 3.14)

set(PROJECT_NAME "trtc_flutter_sdk")
project(${PROJECT_NAME} LANGUAGES CXX)

cmake_policy(VERSION 3.14...3.25)

set(PLUGIN_NAME "tencent_rtc_sdk_plugin")

list(APPEND PLUGIN_SOURCES
  "liteav_plugin.cpp"
  "base_plugin.h"
  "flutter_event_bus.cpp"
  "flutter_event_bus.h"
  "trtc/trtc_plugin.cpp"
  "trtc/trtc_plugin.h"
)

list(APPEND PLUGIN_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/dart_api_dl/dart_api_dl.cc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc/trtc_event_dispatcher.cc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc/chorus_music_player_event_dispatcher.cc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc/ai_transcriber_manager_event_dispatcher.cc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc/audio_effect_manager_event_dispatcher.cc"
)

list(APPEND PLUGIN_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer/trtc_video_renderer.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer/trtc_video_stream.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer/trtc_video_stream_manager.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer/trtc_video_renderer_manager.cpp"
  "trtc/trtc_video_renderer_windows.cpp"
)

list(APPEND PLUGIN_SOURCES
  "texture/texture_manager.cpp"
  "texture/texture_manager.h"
)

add_library(${PLUGIN_NAME} SHARED
  "include/tencent_rtc_sdk/liteav_plugin.h"
  ${PLUGIN_SOURCES}
)

apply_standard_settings(${PLUGIN_NAME})

if(MSVC)
  target_compile_options(${PLUGIN_NAME} PRIVATE /utf-8)
  target_compile_options(${PLUGIN_NAME} PRIVATE /Zi)
  target_link_options(${PLUGIN_NAME} PRIVATE /DEBUG /OPT:REF /OPT:ICF)
endif()

set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)

target_include_directories(${PLUGIN_NAME} PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/sdk"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/dart_api_dl"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer")
target_link_libraries(${PLUGIN_NAME} PRIVATE
  flutter
  flutter_wrapper_plugin
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/liteav.lib"
  d3d11
  dxgi
  user32
)

set(tencent_rtc_sdk_bundled_libraries
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/txsoundtouch.dll"
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/txffmpeg.dll"
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/liteav.dll"
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/liteav_screen.dll"
  PARENT_SCOPE
)

if (${include_${PROJECT_NAME}_tests})
set(TEST_RUNNER "${PROJECT_NAME}_test")
enable_testing()

include(FetchContent)
FetchContent_Declare(
  googletest
  URL https://github.com/google/googletest/archive/release-1.11.0.zip
)
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
set(INSTALL_GTEST OFF CACHE BOOL "Disable installation of googletest" FORCE)
FetchContent_MakeAvailable(googletest)

add_executable(${TEST_RUNNER}
  test/trtc_flutter_sdk_plugin_test.cpp
  ${PLUGIN_SOURCES}
)
apply_standard_settings(${TEST_RUNNER})
if(MSVC)
  target_compile_options(${TEST_RUNNER} PRIVATE /utf-8)
endif()

target_compile_definitions(${TEST_RUNNER} PRIVATE FLUTTER_PLUGIN_IMPL)
target_include_directories(${TEST_RUNNER} PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/sdk"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/dart_api_dl"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/event_dispatcher/trtc"
  "${CMAKE_CURRENT_SOURCE_DIR}/../lib/native/renderer")
target_link_libraries(${TEST_RUNNER} PRIVATE flutter_wrapper_plugin)
target_link_libraries(${TEST_RUNNER} PRIVATE gtest_main gmock)
target_link_libraries(${TEST_RUNNER} PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/liteav.lib"
  d3d11
  dxgi
  user32
)
add_custom_command(TARGET ${TEST_RUNNER} POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
  "${FLUTTER_LIBRARY}" $<TARGET_FILE_DIR:${TEST_RUNNER}>
)
foreach(trtc_runtime_dll liteav.dll liteav_screen.dll txffmpeg.dll txsoundtouch.dll)
  add_custom_command(TARGET ${TEST_RUNNER} POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
    "${CMAKE_CURRENT_SOURCE_DIR}/lib/${trtc_runtime_dll}"
    $<TARGET_FILE_DIR:${TEST_RUNNER}>
  )
endforeach()

include(GoogleTest)
gtest_discover_tests(${TEST_RUNNER})
endif()
