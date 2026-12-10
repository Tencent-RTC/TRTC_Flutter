// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include <flutter/method_call.h>
#include <flutter/method_result_functions.h>
#include <flutter/standard_method_codec.h>
#include <gtest/gtest.h>
#include <windows.h>

#include <memory>
#include <string>
#include <variant>

#include "tencent_rtc_sdk/liteav_plugin.h"

namespace liteav {
namespace trtc {
namespace test {

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;
using flutter::MethodCall;
using flutter::MethodResultFunctions;

}  // namespace

TEST(LiteAVPlugin, GetPlatformVersion) {
  LiteAVPlugin plugin(nullptr);
  std::string result_string;
  plugin.HandleMethodCall(MethodCall("getPlatformVersion", std::make_unique<EncodableValue>()),
                          std::make_unique<MethodResultFunctions<>>(
                              [&result_string](const EncodableValue* result) {
                                result_string = std::get<std::string>(*result);
                              },
                              nullptr, nullptr));

  EXPECT_TRUE(result_string.rfind("Windows ", 0) == 0);
}

}  // namespace test
}  // namespace trtc
}  // namespace liteav
