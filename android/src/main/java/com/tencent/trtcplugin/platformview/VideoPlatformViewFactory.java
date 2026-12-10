// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.platformview;

import android.content.Context;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.tencent.trtcplugin.BasePlugin;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.plugin.common.StandardMessageCodec;
import io.flutter.plugin.platform.PlatformView;
import io.flutter.plugin.platform.PlatformViewFactory;

public class VideoPlatformViewFactory extends BasePlugin {
    private static final String NAMESPACE = "platformView";

    private static final String PLATFORM_VIEW_TYPE = "trtc_flutter_sdk/platform_view";

    private final Map<Integer, TRTCPlatformView> views = new HashMap<>();

    private final ViewFactory viewFactory = new ViewFactory();

    @Override
    public void onAttachedToEngine(@NonNull FlutterPlugin.FlutterPluginBinding binding) {
        binding.getPlatformViewRegistry().registerViewFactory(PLATFORM_VIEW_TYPE, viewFactory);
    }

    @Override
    public String getPluginName() {
        return NAMESPACE;
    }

    @Override
    public void handleMethod(@NonNull MethodCall call, @NonNull Result result) {
        switch (call.method) {
            case "platformView.getPlatformViewHandle": {
                Object rawViewId = call.argument("viewId");
                if (!(rawViewId instanceof Number)) {
                    result.error("INVALID_ARGUMENT", "viewId is null or not a number", null);
                    break;
                }
                Integer safeViewId = toIntViewId((Number) rawViewId);
                if (safeViewId == null) {
                    result.error("INVALID_ARGUMENT", "viewId is out of int range", null);
                    break;
                }
                result.success(getViewHandle(safeViewId));
                break;
            }

            case "platformView.releasePlatformViewHandle": {
                Object rawHandle = call.argument("handle");
                if (!(rawHandle instanceof Number)) {
                    result.error("INVALID_ARGUMENT", "handle is null or not a number", null);
                    break;
                }
                releaseViewHandle(((Number) rawHandle).longValue());
                result.success(null);
                break;
            }

            default:
                result.notImplemented();
                break;
        }
    }

    @Nullable
    private Integer toIntViewId(@NonNull Number viewId) {
        long value = viewId.longValue();
        if (value != viewId.doubleValue() || value < Integer.MIN_VALUE
                || value > Integer.MAX_VALUE) {
            return null;
        }
        return (int) value;
    }

    private long getViewHandle(int viewId) {
        TRTCPlatformView view = views.get(viewId);
        return view == null ? 0L : view.getViewHandle();
    }

    private void releaseViewHandle(long handle) {
        for (TRTCPlatformView view : views.values()) {
            if (view.getViewHandle() == handle) {
                view.releaseHandle();
                return;
            }
        }
    }

    void onViewDisposed(int viewId) {
        views.remove(viewId);
    }

    private class ViewFactory extends PlatformViewFactory {
        ViewFactory() {
            super(StandardMessageCodec.INSTANCE);
        }

        @NonNull
        @Override
        public PlatformView create(@NonNull Context context, int viewId, @Nullable Object args) {
            TRTCPlatformView view =
                    new TRTCPlatformView(context, viewId, VideoPlatformViewFactory.this);
            views.put(viewId, view);
            return view;
        }
    }
}
