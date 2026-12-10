// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.texture;

import android.app.Activity;
import android.app.Application;
import android.content.Context;
import android.os.Bundle;
import android.view.Surface;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

import io.flutter.view.TextureRegistry;

public class TextureManager {
    public interface OnSurfaceResetListener {
        void onSurfaceReset(long textureId, @NonNull Surface surface);
    }

    private static final int DEFAULT_TEXTURE_SIZE = 16;

    private final TextureRegistry textureRegistry;
    private final Map<Long, TextureEntryCompat> entries = new HashMap<>();

    private Application application;
    private OnSurfaceResetListener surfaceResetListener;
    private boolean surfacesInvalidated = false;

    private final Application.ActivityLifecycleCallbacks lifecycleCallbacks =
            new Application.ActivityLifecycleCallbacks() {
                @Override
                public void onActivityCreated(
                        @NonNull Activity activity, Bundle savedInstanceState) {}

                @Override
                public void onActivityStarted(@NonNull Activity activity) {}

                @Override
                public void onActivityResumed(@NonNull Activity activity) {
                    if (surfacesInvalidated) {
                        surfacesInvalidated = false;
                        refreshSurfaces();
                    }
                }

                @Override
                public void onActivityPaused(@NonNull Activity activity) {}

                @Override
                public void onActivityStopped(@NonNull Activity activity) {
                    surfacesInvalidated = true;
                }

                @Override
                public void onActivitySaveInstanceState(
                        @NonNull Activity activity, @NonNull Bundle outState) {}

                @Override
                public void onActivityDestroyed(@NonNull Activity activity) {}
            };

    public TextureManager(@NonNull TextureRegistry textureRegistry, Context context) {
        this.textureRegistry = textureRegistry;
        if (context != null && context.getApplicationContext() instanceof Application) {
            application = (Application) context.getApplicationContext();
            application.registerActivityLifecycleCallbacks(lifecycleCallbacks);
        }
    }

    public void setOnSurfaceResetListener(OnSurfaceResetListener listener) {
        this.surfaceResetListener = listener;
    }

    public long createTexture() {
        TextureEntryCompat entry = createReadyEntry();
        if (entry == null) {
            return -1L;
        }
        entries.put(entry.id(), entry);
        return entry.id();
    }

    public TextureEntryCompat getEntry(long textureId) {
        return entries.get(textureId);
    }

    @NonNull
    public Set<Long> getTextureIds() {
        return new HashSet<>(entries.keySet());
    }

    public void destroyTexture(long textureId) {
        TextureEntryCompat entry = entries.remove(textureId);
        if (entry != null) {
            entry.release();
        }
    }

    public void release() {
        if (application != null) {
            application.unregisterActivityLifecycleCallbacks(lifecycleCallbacks);
            application = null;
        }
        surfaceResetListener = null;
        for (TextureEntryCompat entry : entries.values()) {
            entry.release();
        }
        entries.clear();
    }

    private void refreshSurfaces() {
        if (surfaceResetListener == null) {
            return;
        }
        for (TextureEntryCompat entry : entries.values()) {
            Surface surface = entry.getSurface();
            if (surface != null) {
                surfaceResetListener.onSurfaceReset(entry.id(), surface);
            }
        }
    }

    private TextureEntryCompat createReadyEntry() {
        TextureEntryCompat entry = TextureEntryCompat.create(textureRegistry);
        if (entry == null) {
            return null;
        }
        boolean ready = false;
        try {
            Surface surface = entry.getSurface();
            if (surface == null) {
                entry.setSize(DEFAULT_TEXTURE_SIZE, DEFAULT_TEXTURE_SIZE);
                surface = entry.getSurface();
            }
            ready = surface != null;
            return ready ? entry : null;
        } finally {
            if (!ready) {
                entry.release();
            }
        }
    }
}
