// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_COMMON_LOG_H
#define LIB_NATIVE_COMMON_LOG_H

#include <string>

#include "../sdk/trtc_cloud.h"
#include "sdk_symbol.h"

constexpr const char* kLogModuleName = "tencent_rtc_sdk";

inline void TRTCLog(const std::string& tag, const std::string& body, int level = 0) {
  auto write_fn = TRTC_SDK_FN(trtc_cloud_write_log);
  if (write_fn == nullptr)
    return;
  write_fn(static_cast<trtc_log_write_level>(level), kLogModuleName, tag.c_str(), body.c_str());
}

#endif  // LIB_NATIVE_COMMON_LOG_H
