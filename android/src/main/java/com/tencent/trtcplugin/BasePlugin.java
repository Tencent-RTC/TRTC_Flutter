// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel.Result;

public abstract class BasePlugin {
    public void onAttachedToEngine(@NonNull FlutterPlugin.FlutterPluginBinding binding) {}

    public void onDetachedFromEngine() {}

    public abstract void handleMethod(@NonNull MethodCall call, @NonNull Result result);

    @Nullable
    public String getPluginName() {
        return null;
    }
}
