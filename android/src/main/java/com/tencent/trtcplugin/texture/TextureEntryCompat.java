// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.texture;

import android.view.Surface;

import androidx.annotation.NonNull;

import com.tencent.trtcplugin.TRTCPlugin;

import io.flutter.view.TextureRegistry;

public abstract class TextureEntryCompat {
    public abstract long id();

    public abstract Surface getSurface();

    public abstract boolean setSize(int width, int height);

    public abstract void release();

    @NonNull
    public static TextureEntryCompat create(@NonNull TextureRegistry registry) {
        if (isSurfaceProducerAvailable(registry)) {
            return createSurfaceProducerEntry(registry);
        }
        return createSurfaceTextureEntry(registry);
    }

    private static volatile Boolean sSurfaceProducerAvailable = null;

    private static boolean isSurfaceProducerAvailable(TextureRegistry registry) {
        if (sSurfaceProducerAvailable != null) {
            return sSurfaceProducerAvailable;
        }
        try {
            registry.getClass().getMethod("createSurfaceProducer");
            sSurfaceProducerAvailable = true;
        } catch (NoSuchMethodException e) {
            sSurfaceProducerAvailable = false;
        }
        return sSurfaceProducerAvailable;
    }

    private static TextureEntryCompat createSurfaceProducerEntry(TextureRegistry registry) {
        final TextureRegistry.SurfaceProducer producer = registry.createSurfaceProducer();
        return new TextureEntryCompat() {
            private final Object lock = new Object();
            private boolean released = false;

            @Override
            public long id() {
                return producer.id();
            }

            @Override
            public Surface getSurface() {
                synchronized (lock) {
                    return released ? null : producer.getSurface();
                }
            }

            @Override
            public boolean setSize(int width, int height) {
                if (width <= 0 || height <= 0) {
                    return false;
                }
                synchronized (lock) {
                    if (released) {
                        return false;
                    }
                    producer.setSize(width, height);
                    return true;
                }
            }

            @Override
            public void release() {
                synchronized (lock) {
                    if (released) {
                        return;
                    }
                    released = true;
                    TRTCPlugin.nativeWriteLog("SurfaceProducer.release, textureId: " + id());
                    producer.release();
                }
            }
        };
    }

    @SuppressWarnings("deprecation")
    private static TextureEntryCompat createSurfaceTextureEntry(TextureRegistry registry) {
        final TextureRegistry.SurfaceTextureEntry entry = registry.createSurfaceTexture();
        final Surface surface;
        try {
            surface = new Surface(entry.surfaceTexture());
        } catch (RuntimeException e) {
            entry.release();
            throw e;
        }
        return new TextureEntryCompat() {
            private final Object lock = new Object();
            private boolean released = false;

            @Override
            public long id() {
                return entry.id();
            }

            @Override
            public Surface getSurface() {
                synchronized (lock) {
                    return released ? null : surface;
                }
            }

            @Override
            public boolean setSize(int width, int height) {
                if (width <= 0 || height <= 0) {
                    return false;
                }
                synchronized (lock) {
                    if (released) {
                        return false;
                    }
                    entry.surfaceTexture().setDefaultBufferSize(width, height);
                    return true;
                }
            }

            @Override
            public void release() {
                synchronized (lock) {
                    if (released) {
                        return;
                    }
                    released = true;
                    TRTCPlugin.nativeWriteLog("Surface.release, textureId: " + id());
                    try {
                        surface.release();
                    } finally {
                        TRTCPlugin.nativeWriteLog(
                                "SurfaceTextureEntry.release, textureId: " + id());
                        entry.release();
                    }
                }
            }
        };
    }
}
