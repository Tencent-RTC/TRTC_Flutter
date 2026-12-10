// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.platformview;

import android.content.Context;
import android.util.Log;
import android.view.View;

import com.tencent.rtmp.ui.TXCloudVideoView;

import java.util.concurrent.atomic.AtomicBoolean;

import io.flutter.plugin.platform.PlatformView;

class TRTCPlatformView implements PlatformView {
    private static final String TAG = "TRTCPlatformView";
    private final TXCloudVideoView videoView;
    private final int viewId;
    private final VideoPlatformViewFactory owner;
    private long viewHandle;
    private final AtomicBoolean disposed = new AtomicBoolean(false);
    private final AtomicBoolean released = new AtomicBoolean(false);

    TRTCPlatformView(Context context, int viewId, VideoPlatformViewFactory owner) {
        this.viewId = viewId;
        this.owner = owner;
        videoView = new TXCloudVideoView(context);
        viewHandle = nativeAcquireViewHandle(videoView);
    }

    long getViewHandle() {
        return viewHandle;
    }

    @Override
    public View getView() {
        return videoView;
    }

    @Override
    public void dispose() {
        if (!disposed.compareAndSet(false, true)) {
            return;
        }
        try {
            owner.onViewDisposed(viewId);
        } finally {
            releaseHandle();
        }
    }

    void releaseHandle() {
        if (!released.compareAndSet(false, true)) {
            return;
        }
        long handle = viewHandle;
        viewHandle = 0;
        if (handle != 0) {
            try {
                nativeReleaseViewHandle(handle);
            } catch (RuntimeException e) {
                Log.e(TAG, "nativeReleaseViewHandle failed, handle=" + handle, e);
            }
        }
    }

    private static native long nativeAcquireViewHandle(Object view);

    private static native void nativeReleaseViewHandle(long viewHandle);
}
