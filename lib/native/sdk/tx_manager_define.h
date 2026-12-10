// Copyright (c) 2025 Tencent. All rights reserved.
// Author: kleinjia

#ifndef SDK_COMMON_MANAGER_C_TX_MANAGER_DEFINE_H_
#define SDK_COMMON_MANAGER_C_TX_MANAGER_DEFINE_H_

#ifdef _WIN32
#include <windows.h>
#ifdef liteav_c_exports
#define liteav_c_api __declspec(dllexport)
#else
#define liteav_c_api __declspec(dllimport)
#endif
#elif __APPLE__
#include <TargetConditionals.h>
#define liteav_c_api __attribute__((visibility("default")))
#elif __ANDROID__ || __linux__
#define liteav_c_api __attribute__((visibility("default")))
#else
#define liteav_c_api
#endif

#endif  // SDK_COMMON_MANAGER_C_TX_MANAGER_DEFINE_H_
