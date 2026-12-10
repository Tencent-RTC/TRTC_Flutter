// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin.custombeauty;

import static com.tencent.live.beauty.custom.TXCustomBeautyDef.TXCustomBeautyBufferType;
import static com.tencent.live.beauty.custom.TXCustomBeautyDef.TXCustomBeautyPixelFormat;
import static com.tencent.live.beauty.custom.TXCustomBeautyDef.TXCustomBeautyVideoFrame;

import androidx.annotation.Keep;

import com.tencent.live.beauty.custom.ITXCustomBeautyProcesser;
import com.tencent.live.beauty.custom.ITXCustomBeautyProcesserFactory;
import com.tencent.live.beauty.custom.TXCustomBeautyDef;
import com.tencent.trtc.TRTCCloudDef;
import com.tencent.trtc.TRTCCloudListener;
import com.tencent.trtcplugin.TRTCPlugin;

@Keep
public class VideoFrameProcessor implements TRTCCloudListener.TRTCVideoFrameListener {
    private ITXCustomBeautyProcesser mCustomBeautyProcesser;

    /**
     * Creates a frame adapter backed by the given custom beauty processor.
     *
     * @param processer the custom beauty processor
     */
    public VideoFrameProcessor(ITXCustomBeautyProcesser processer) {
        mCustomBeautyProcesser = processer;
    }

    /**
     * Converts a custom beauty pixel format to the TRTC pixel format constant.
     *
     * @param format the custom beauty pixel format
     * @return the TRTC pixel format constant
     */
    public static int convertTRTCPixelFormat(TXCustomBeautyDef.TXCustomBeautyPixelFormat format) {
        switch (format) {
            case TXCustomBeautyPixelFormatUnknown:
                return TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_UNKNOWN;
            case TXCustomBeautyPixelFormatI420:
                return TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_I420;
            case TXCustomBeautyPixelFormatTexture2D:
                return TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_Texture_2D;
            default:
                return TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_UNKNOWN;
        }
    }

    /**
     * Converts a custom beauty buffer type to the TRTC buffer type constant.
     *
     * @param type the custom beauty buffer type
     * @return the TRTC buffer type constant
     */
    public static int convertTRTCBufferType(TXCustomBeautyDef.TXCustomBeautyBufferType type) {
        switch (type) {
            case TXCustomBeautyBufferTypeUnknown:
                return TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_UNKNOWN;
            case TXCustomBeautyBufferTypeByteBuffer:
                return TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_BYTE_BUFFER;
            case TXCustomBeautyBufferTypeByteArray:
                return TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_BYTE_ARRAY;
            case TXCustomBeautyBufferTypeTexture:
                return TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_TEXTURE;
            default:
                return TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_UNKNOWN;
        }
    }

    private static TXCustomBeautyPixelFormat convertToBeautyPixelFormat(int pixelFormat) {
        if (pixelFormat == TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_I420) {
            return TXCustomBeautyPixelFormat.TXCustomBeautyPixelFormatI420;
        }
        if (pixelFormat == TRTCCloudDef.TRTC_VIDEO_PIXEL_FORMAT_Texture_2D) {
            return TXCustomBeautyPixelFormat.TXCustomBeautyPixelFormatTexture2D;
        }
        return TXCustomBeautyPixelFormat.TXCustomBeautyPixelFormatUnknown;
    }

    private static TXCustomBeautyBufferType convertToBeautyBufferType(int bufferType) {
        if (bufferType == TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_BYTE_ARRAY) {
            return TXCustomBeautyBufferType.TXCustomBeautyBufferTypeByteArray;
        }
        if (bufferType == TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_BYTE_BUFFER) {
            return TXCustomBeautyBufferType.TXCustomBeautyBufferTypeByteBuffer;
        }
        if (bufferType == TRTCCloudDef.TRTC_VIDEO_BUFFER_TYPE_TEXTURE) {
            return TXCustomBeautyBufferType.TXCustomBeautyBufferTypeTexture;
        }
        return TXCustomBeautyBufferType.TXCustomBeautyBufferTypeUnknown;
    }

    private static TXCustomBeautyVideoFrame createCustomBeautyVideoFrame(
            TRTCCloudDef.TRTCVideoFrame frame) {
        if (frame == null) {
            return null;
        }
        TXCustomBeautyVideoFrame videoFrame = new TXCustomBeautyVideoFrame();
        videoFrame.pixelFormat = convertToBeautyPixelFormat(frame.pixelFormat);
        videoFrame.bufferType = convertToBeautyBufferType(frame.bufferType);

        if (null != frame.texture) {
            videoFrame.texture = new TXCustomBeautyDef.TXThirdTexture();
            videoFrame.texture.textureId = frame.texture.textureId;
            videoFrame.texture.eglContext10 = frame.texture.eglContext10;
            videoFrame.texture.eglContext14 = frame.texture.eglContext14;
        }

        videoFrame.data = frame.data;
        videoFrame.buffer = frame.buffer;
        videoFrame.width = frame.width;
        videoFrame.height = frame.height;
        videoFrame.rotation = frame.rotation;
        videoFrame.timestamp = frame.timestamp;
        return videoFrame;
    }

    /**
     * Converts the source frame, runs custom beauty processing, and writes the result into the
     * destination frame.
     *
     * @param srcFrame the source video frame
     * @param dstFrame the destination video frame
     * @return always 0
     */
    public int onProcessVideoFrame(
            TRTCCloudDef.TRTCVideoFrame srcFrame, TRTCCloudDef.TRTCVideoFrame dstFrame) {
        if (srcFrame == null || dstFrame == null) {
            return 0;
        }
        TXCustomBeautyVideoFrame srcThirdFrame = createCustomBeautyVideoFrame(srcFrame);
        TXCustomBeautyVideoFrame dstThirdFrame = createCustomBeautyVideoFrame(dstFrame);
        if (mCustomBeautyProcesser != null) {
            mCustomBeautyProcesser.onProcessVideoFrame(srcThirdFrame, dstThirdFrame);
        }
        if (dstThirdFrame.texture != null && dstFrame.texture != null) {
            dstFrame.texture.textureId = dstThirdFrame.texture.textureId;
        }
        dstFrame.data = dstThirdFrame.data;
        dstFrame.buffer = dstThirdFrame.buffer;
        dstFrame.width = dstThirdFrame.width;
        dstFrame.height = dstThirdFrame.height;
        dstFrame.rotation = dstThirdFrame.rotation;
        return 0;
    }

    /**
     * Called when the GL context is created.
     */
    public void onGLContextCreated() {}

    /**
     * Called when the GL context is destroyed; releases the custom beauty processor.
     */
    public void onGLContextDestory() {
        ITXCustomBeautyProcesserFactory processerFactory = TRTCPlugin.getBeautyProcesserFactory();
        if (processerFactory != null) {
            processerFactory.destroyCustomBeautyProcesser();
        }
        mCustomBeautyProcesser = null;
    }
}
