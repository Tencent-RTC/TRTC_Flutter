// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin;

import android.os.Handler;
import android.os.Looper;

import androidx.annotation.NonNull;

import java.util.Map;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;

public class FlutterEventBus {
    private final String channelName;

    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    private EventChannel eventChannel;
    private volatile EventChannel.EventSink eventSink;

    public FlutterEventBus(@NonNull String channelName) {
        this.channelName = channelName;
    }

    public void init(@NonNull BinaryMessenger messenger) {
        dispose();
        eventChannel = new EventChannel(messenger, channelName);
        eventChannel.setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object arguments, EventChannel.EventSink events) {
                eventSink = events;
            }

            @Override
            public void onCancel(Object arguments) {
                eventSink = null;
            }
        });
    }

    public void dispose() {
        mainHandler.removeCallbacksAndMessages(null);
        if (eventChannel != null) {
            eventChannel.setStreamHandler(null);
            eventChannel = null;
        }
        eventSink = null;
    }

    public void post(@NonNull Map<String, Object> event) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            deliver(event);
        } else {
            mainHandler.post(() -> deliver(event));
        }
    }

    private void deliver(@NonNull Map<String, Object> event) {
        EventChannel.EventSink sink = eventSink;
        if (sink != null) {
            sink.success(event);
        }
    }
}
