// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include <android/native_window.h>
#include <android/native_window_jni.h>
#include <jni.h>

#include <cstdint>

#include "common/log.h"
#include "trtc_video_renderer.h"
#include "trtc_video_renderer_android.h"
#include "trtc_video_renderer_manager.h"

namespace {
JavaVM* g_vm = nullptr;
jclass g_trtc_plugin_class = nullptr;
jmethodID g_on_render_event_method = nullptr;

bool ClearPendingException(JNIEnv* env) {
  if (!env->ExceptionCheck())
    return false;
  env->ExceptionDescribe();
  env->ExceptionClear();
  return true;
}

void AndroidRenderEventCallback(void* plugin_ref,
                                int64_t view_id,
                                int width,
                                int height,
                                int fill_mode) {
  if (g_vm == nullptr || g_trtc_plugin_class == nullptr || g_on_render_event_method == nullptr) {
    return;
  }
  JNIEnv* env = nullptr;
  bool attached = false;
  if (g_vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
    if (g_vm->AttachCurrentThread(&env, nullptr) != JNI_OK)
      return;
    attached = true;
  }
  env->CallStaticVoidMethod(g_trtc_plugin_class, g_on_render_event_method, plugin_ref,
                            static_cast<jlong>(view_id), static_cast<jint>(width),
                            static_cast<jint>(height), static_cast<jint>(fill_mode));
  if (ClearPendingException(env)) {
    TRTCLog("VideoRenderer",
            "onNativeRenderEvent threw exception, viewId: " + std::to_string(view_id), log_error);
  }
  if (attached)
    g_vm->DetachCurrentThread();
}

void ReleasePluginRef(void* plugin_ref) {
  if (plugin_ref == nullptr)
    return;
  if (g_vm == nullptr) {
    TRTCLog("VideoRenderer", "ReleasePluginRef fail, g_vm is null", log_error);
    return;
  }
  JNIEnv* env = nullptr;
  bool attached = false;
  if (g_vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
    if (g_vm->AttachCurrentThread(&env, nullptr) != JNI_OK)
      return;
    attached = true;
  }
  env->DeleteGlobalRef(static_cast<jobject>(plugin_ref));
  if (attached)
    g_vm->DetachCurrentThread();
}

void InitVideoRenderer(JNIEnv* env) {
  jclass local = env->FindClass("com/tencent/trtcplugin/TRTCPlugin");
  if (local == nullptr) {
    ClearPendingException(env);
    TRTCLog("VideoRenderer", "JNI_OnLoad fail, VideoRenderer class not found", log_error);
    return;
  }
  jmethodID method = env->GetStaticMethodID(local, "onNativeRenderEvent",
                                            "(Lcom/tencent/trtcplugin/TRTCPlugin;JIII)V");
  if (method == nullptr) {
    ClearPendingException(env);
    env->DeleteLocalRef(local);
    TRTCLog("VideoRenderer", "JNI_OnLoad fail, onNativeRenderEvent method not found", log_error);
    return;
  }
  g_trtc_plugin_class = static_cast<jclass>(env->NewGlobalRef(local));
  g_on_render_event_method = method;
  env->DeleteLocalRef(local);
}

}  // namespace

extern "C" {

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void* /*reserved*/) {
  g_vm = vm;
  JNIEnv* env = nullptr;
  if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
    return JNI_VERSION_1_6;
  }
  InitVideoRenderer(env);
  return JNI_VERSION_1_6;
}

JNIEXPORT jlong JNICALL
Java_com_tencent_trtcplugin_platformview_TRTCPlatformView_nativeAcquireViewHandle(JNIEnv* env,
                                                                                  jclass /*clazz*/,
                                                                                  jobject view) {
  if (view == nullptr)
    return 0;
  return reinterpret_cast<jlong>(env->NewGlobalRef(view));
}

JNIEXPORT void JNICALL
Java_com_tencent_trtcplugin_platformview_TRTCPlatformView_nativeReleaseViewHandle(
    JNIEnv* env,
    jclass /*clazz*/,
    jlong viewHandle) {
  if (viewHandle == 0)
    return;
  env->DeleteGlobalRef(reinterpret_cast<jobject>(viewHandle));
}

JNIEXPORT jboolean JNICALL
Java_com_tencent_trtcplugin_TRTCPlugin_nativeCreateVideoRenderer(JNIEnv* env,
                                                                 jobject thiz,
                                                                 jobject surface,
                                                                 jlong viewId) {
  ANativeWindow* window = ANativeWindow_fromSurface(env, surface);
  if (!window) {
    TRTCLog("VideoRenderer",
            "createVideoRenderer fail, ANativeWindow_fromSurface failed, viewId: " +
                std::to_string(viewId),
            log_error);
    return JNI_FALSE;
  }

  auto video_renderer = TRTCVideoRendererAndroid::CreateVideoRenderer(static_cast<int64_t>(viewId));
  if (!video_renderer) {
    ANativeWindow_release(window);
    TRTCLog("VideoRenderer", "createVideoRenderer fail, viewId: " + std::to_string(viewId),
            log_error);
    return JNI_FALSE;
  }

  video_renderer->SetRenderWindow(window);
  video_renderer->SetRenderEventCallback(env->NewGlobalRef(thiz), &AndroidRenderEventCallback,
                                         &ReleasePluginRef);
  ANativeWindow_release(window);
  TRTCVideoRendererManager::GetInstance().RegisterVideoRenderer(static_cast<int64_t>(viewId),
                                                                video_renderer);
  return JNI_TRUE;
}

JNIEXPORT void JNICALL
Java_com_tencent_trtcplugin_TRTCPlugin_nativeRemoveVideoRenderer(JNIEnv* /*env*/,
                                                                 jobject /*thiz*/,
                                                                 jlong viewId) {
  TRTCVideoRendererManager::GetInstance().RemoveVideoRenderer(static_cast<int64_t>(viewId));
}

JNIEXPORT void JNICALL Java_com_tencent_trtcplugin_TRTCPlugin_nativeWriteLog(JNIEnv* env,
                                                                             jclass /*clazz*/,
                                                                             jstring message) {
  const char* text = message != nullptr ? env->GetStringUTFChars(message, nullptr) : nullptr;
  TRTCLog("TRTCVideoRenderer", text != nullptr ? text : "", log_info);
  if (text != nullptr)
    env->ReleaseStringUTFChars(message, text);
}

JNIEXPORT void JNICALL Java_com_tencent_trtcplugin_TRTCPlugin_nativeUpdateSurface(JNIEnv* env,
                                                                                  jobject /*thiz*/,
                                                                                  jlong viewId,
                                                                                  jobject surface) {
  auto video_renderer = TRTCVideoRendererManager::GetInstance().GetVideoRendererByViewId(
      static_cast<int64_t>(viewId));
  if (!video_renderer)
    return;

  // Same ownership contract as nativeBindVideoStream: SetRenderWindow acquires its
  // own reference, so we release the one returned by ANativeWindow_fromSurface.
  ANativeWindow* window = surface != nullptr ? ANativeWindow_fromSurface(env, surface) : nullptr;
  video_renderer->SetRenderWindow(window);
  if (window) {
    ANativeWindow_release(window);
  }
}
}
