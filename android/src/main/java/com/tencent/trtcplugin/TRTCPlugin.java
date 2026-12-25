// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin;

import android.content.Context;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.view.Surface;

import androidx.annotation.Keep;
import androidx.annotation.NonNull;

import com.tencent.live.beauty.custom.ITXCustomBeautyProcesserFactory;
import com.tencent.trtcplugin.custombeauty.CustomBeautyProcessor;
import com.tencent.trtcplugin.texture.TextureEntryCompat;
import com.tencent.trtcplugin.texture.TextureManager;

import java.io.File;
import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel.Result;

@Keep
public class TRTCPlugin extends BasePlugin {
    private static final String NAMESPACE = "trtcPlugin";

    private static volatile ITXCustomBeautyProcesserFactory sProcessFactory;

    private TextureManager textureManager;

    private final FlutterEventBus eventBus;

    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    private final CustomBeautyProcessor customBeautyProcessor = new CustomBeautyProcessor();

    private Context context;

    public TRTCPlugin(@NonNull FlutterEventBus eventBus) {
        this.eventBus = eventBus;
    }

    public static void setBeautyProcesserFactory(ITXCustomBeautyProcesserFactory factory) {
        sProcessFactory = factory;
    }

    public static ITXCustomBeautyProcesserFactory getBeautyProcesserFactory() {
        return sProcessFactory;
    }

    @Override
    public String getPluginName() {
        return NAMESPACE;
    }

    @Override
    public void onAttachedToEngine(@NonNull FlutterPlugin.FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        textureManager =
                new TextureManager(binding.getTextureRegistry(), binding.getApplicationContext());
        textureManager.setOnSurfaceResetListener(this::nativeUpdateSurface);
    }

    @Override
    public void handleMethod(@NonNull MethodCall call, @NonNull Result result) {
        switch (call.method) {
            case "trtcPlugin.createTexture": {
                long textureId = textureManager.createTexture();
                if (textureId < 0) {
                    result.error("CREATE_TEXTURE_FAILED", "create texture entry failed", null);
                } else {
                    Map<String, Object> resultMap = new HashMap<>();
                    resultMap.put("textureId", textureId);
                    result.success(resultMap);
                }
                break;
            }

            case "trtcPlugin.createVideoRenderer": {
                Number textureId = call.argument("textureId");
                long textureIdValue = textureId == null ? -1L : textureId.longValue();
                TextureEntryCompat entry = textureManager.getEntry(textureIdValue);
                Surface surface = entry == null ? null : entry.getSurface();
                boolean ok = surface != null && nativeCreateVideoRenderer(surface, textureIdValue);
                result.success(ok);
                break;
            }

            case "trtcPlugin.destroyTexture": {
                Number textureId = call.argument("textureId");
                long textureIdValue = textureId == null ? -1L : textureId.longValue();
                if (textureManager.getEntry(textureIdValue) == null) {
                    result.error("TEXTURE_NOT_FOUND",
                            "texture entry not found for id " + textureIdValue, null);
                    break;
                }
                textureManager.destroyTexture(textureIdValue);
                result.success(null);
                break;
            }

            case "trtcPlugin.destroyVideoRenderer": {
                Number textureId = call.argument("textureId");
                long textureIdValue = textureId == null ? -1L : textureId.longValue();
                nativeRemoveVideoRenderer(textureIdValue);
                result.success(null);
                break;
            }

            case "trtcPlugin.enableVideoProcessByNative": {
                Boolean enable = call.argument("enable");
                int ret =
                        customBeautyProcessor.enableVideoProcess(context, enable != null && enable);
                result.success(ret);
                break;
            }

            case "trtcPlugin.handleSnapshotPath": {
                String path = call.argument("path");
                if (path == null || path.isEmpty()) {
                    result.success(getSnapshotDefaultDirectory());
                } else {
                    result.success(path);
                }
                break;
            }

            default:
                result.notImplemented();
                break;
        }
    }

    @Override
    public void onDetachedFromEngine() {
        customBeautyProcessor.release(context);
        mainHandler.removeCallbacksAndMessages(null);
        context = null;
        if (textureManager != null) {
            for (Long textureId : textureManager.getTextureIds()) {
                nativeRemoveVideoRenderer(textureId);
            }
            textureManager.release();
            textureManager = null;
        }
    }

    @SuppressWarnings("unused")
    public static void onNativeRenderEvent(
            TRTCPlugin plugin, long textureId, int width, int height, int fillMode) {
        if (plugin == null) {
            return;
        }
        plugin.updateTexture(textureId, width, height, fillMode);

        Map<String, Object> event = new HashMap<>();
        event.put("type", "trtcPlugin");
        event.put("viewId", textureId);
        event.put("width", width);
        event.put("height", height);
        event.put("fillMode", fillMode);
        plugin.eventBus.post(event);
    }

    private void updateTexture(long textureId, int width, int height, int fillMode) {
        mainHandler.post(() -> {
            TextureEntryCompat entry = textureManager.getEntry(textureId);
            if (entry != null && width > 0 && height > 0) {
                boolean surfaceChanged = entry.setSize(width, height);
                if (surfaceChanged) {
                    nativeUpdateSurface(textureId, entry.getSurface());
                }
            }
        });
    }

    private String getSnapshotDefaultDirectory() {
        final Context appContext = context;
        if (appContext == null) {
            return null;
        }
        File dir = appContext.getExternalFilesDir(Environment.DIRECTORY_PICTURES);
        if (dir != null && !dir.exists()) {
            dir.mkdirs();
        }
        if (dir == null || !dir.exists()) {
            dir = appContext.getCacheDir();
        }
        return dir == null ? null : dir.getAbsolutePath();
    }

    public static native void nativeWriteLog(String message);

    private native boolean nativeCreateVideoRenderer(Surface surface, long textureId);

    private native void nativeRemoveVideoRenderer(long textureId);

    private native void nativeUpdateSurface(long textureId, Surface surface);
}
