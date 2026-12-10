// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_COMMON_SDK_SYMBOL_H
#define LIB_NATIVE_COMMON_SDK_SYMBOL_H

#if defined(__ANDROID__) || defined(__OHOS__)
#include <dlfcn.h>

inline void* sdk_symbol(const char* name) {
  void* sym = dlsym(RTLD_DEFAULT, name);
  if (sym != nullptr)
    return sym;

  static void* sdk_handle = dlopen("libliteavsdk.so", RTLD_NOLOAD);
  if (sdk_handle == nullptr)
    return nullptr;
  return dlsym(sdk_handle, name);
}

#define TRTC_SDK_FN(name) reinterpret_cast<decltype(&name)>(sdk_symbol(#name))
#else
#define TRTC_SDK_FN(name) (&name)
#endif

#endif  // LIB_NATIVE_COMMON_SDK_SYMBOL_H
