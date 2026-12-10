// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.custombeauty;

import android.content.Context;

import androidx.annotation.Keep;

import com.tencent.live.beauty.custom.ITXCustomBeautyProcesser;
import com.tencent.live.beauty.custom.ITXCustomBeautyProcesserFactory;
import com.tencent.trtc.TRTCCloud;
import com.tencent.trtc.TRTCCloudDef;
import com.tencent.trtcplugin.TRTCPlugin;

@Keep
public final class CustomBeautyProcessor {
    private ITXCustomBeautyProcesser customBeautyProcesser;
    private VideoFrameProcessor listener;
    private int pixelFormat = TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_UNKNOWN;
    private int bufferType = TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_UNKNOWN;

    /**
     * Enables or disables custom beauty processing.
     *
     * @param context the context used to get the TRTCCloud instance
     * @param enable  true to enable custom beauty, false to disable and destroy the processor
     * @return the result of setLocalVideoProcessListener, or -1 on invalid arguments or creation
     *         failure
     */
    public synchronized int enableVideoProcess(Context context, boolean enable) {
        if (context == null) {
            return -1;
        }
        if (!enable) {
            int ret = TRTCCloud.sharedInstance(context.getApplicationContext())
                              .setLocalVideoProcessListener(pixelFormat, bufferType, null);
            if (ret != 0) {
                return ret;
            }
            listener = null;
            customBeautyProcesser = null;
            ITXCustomBeautyProcesserFactory processFactory = TRTCPlugin.getBeautyProcesserFactory();
            if (processFactory != null) {
                processFactory.destroyCustomBeautyProcesser();
            }
            return ret;
        }
        ITXCustomBeautyProcesserFactory processFactory = TRTCPlugin.getBeautyProcesserFactory();
        if (processFactory == null) {
            return -1;
        }
        if (customBeautyProcesser == null) {
            customBeautyProcesser = processFactory.createCustomBeautyProcesser();
        }
        if (customBeautyProcesser == null) {
            return -1;
        }
        pixelFormat = VideoFrameProcessor.convertTRTCPixelFormat(
                customBeautyProcesser.getSupportedPixelFormat());
        bufferType = VideoFrameProcessor.convertTRTCBufferType(
                customBeautyProcesser.getSupportedBufferType());
        listener = new VideoFrameProcessor(customBeautyProcesser);
        return TRTCCloud.sharedInstance(context.getApplicationContext())
                .setLocalVideoProcessListener(pixelFormat, bufferType, listener);
    }

    /**
     * Releases custom beauty resources, disabling processing if it is enabled.
     *
     * @param context the context
     */
    public synchronized void release(Context context) {
        if (listener != null && context != null) {
            enableVideoProcess(context, false);
        }
    }
}
