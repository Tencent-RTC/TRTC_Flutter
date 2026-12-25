// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin;

import androidx.annotation.NonNull;

import com.tencent.trtcplugin.platformview.VideoPlatformViewFactory;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

public class LiteAVPlugin implements FlutterPlugin, MethodCallHandler {
    private static final String MAIN_METHOD_CHANNEL_NAME = "trtc_flutter_sdk/main_method_channel";

    private static final String MAIN_EVENT_CHANNEL_NAME = "trtc_flutter_sdk/main_event_channel";

    private static final String METHOD_GET_PLATFORM_VERSION = "getPlatformVersion";

    private static final String METHOD_ON_DETACHED_FROM_ENGINE = "onDetachedFromEngine";

    private static final String METHOD_INITIALIZE = "initialize";

    private static final char NAMESPACE_SEPARATOR = '.';

    static {
        System.loadLibrary("liteavsdk");
        System.loadLibrary("tencent_rtc_sdk_plugin");
    }

    private final Map<String, BasePlugin> subPlugins = new LinkedHashMap<>();

    private MethodChannel mainMethodChannel;
    private FlutterEventBus mainEventBus;

    private boolean isSharedInstanceUsed;

    private static final AtomicInteger sSharedInstanceUsedCount = new AtomicInteger(0);

    @Override
    public void onAttachedToEngine(@NonNull FlutterPlugin.FlutterPluginBinding binding) {
        detachAndCleanup();

        BinaryMessenger messenger = binding.getBinaryMessenger();
        mainMethodChannel = new MethodChannel(messenger, MAIN_METHOD_CHANNEL_NAME);
        mainEventBus = new FlutterEventBus(MAIN_EVENT_CHANNEL_NAME);
        mainEventBus.init(messenger);

        registerSubPlugin(new TRTCPlugin(mainEventBus));
        registerSubPlugin(new VideoPlatformViewFactory());

        for (BasePlugin subPlugin : subPlugins.values()) {
            subPlugin.onAttachedToEngine(binding);
        }

        mainMethodChannel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        String method = call.method;

        if (method == null) {
            result.notImplemented();
            return;
        }

        if (METHOD_GET_PLATFORM_VERSION.equals(method)) {
            result.success("Android " + android.os.Build.VERSION.RELEASE);
            return;
        }

        if (METHOD_INITIALIZE.equals(method)) {
            if (!isSharedInstanceUsed) {
                isSharedInstanceUsed = true;
                sSharedInstanceUsedCount.incrementAndGet();
            }
            result.success(null);
            return;
        }

        int sep = method.indexOf(NAMESPACE_SEPARATOR);
        if (sep > 0) {
            BasePlugin subPlugin = subPlugins.get(method.substring(0, sep));
            if (subPlugin != null) {
                subPlugin.handleMethod(call, result);
                return;
            }
        }

        result.notImplemented();
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPlugin.FlutterPluginBinding binding) {
        detachAndCleanup();
        if (isSharedInstanceUsed) {
            isSharedInstanceUsed = false;
            if (sSharedInstanceUsedCount.decrementAndGet() <= 0) {
                notifyEngineDetached();
            }
        }
    }

    private void notifyEngineDetached() {
        if (mainMethodChannel == null) {
            return;
        }
        mainMethodChannel.invokeMethod(METHOD_ON_DETACHED_FROM_ENGINE, null);
        mainMethodChannel = null;
    }

    private void registerSubPlugin(@NonNull BasePlugin subPlugin) {
        String pluginName = subPlugin.getPluginName();
        String key = pluginName != null ? pluginName : subPlugin.getClass().getName();
        subPlugins.put(key, subPlugin);
    }

    private void detachAndCleanup() {
        if (mainMethodChannel != null) {
            mainMethodChannel.setMethodCallHandler(null);
        }
        if (mainEventBus != null) {
            mainEventBus.dispose();
            mainEventBus = null;
        }
        for (BasePlugin subPlugin : subPlugins.values()) {
            subPlugin.onDetachedFromEngine();
        }
        subPlugins.clear();
    }
}
