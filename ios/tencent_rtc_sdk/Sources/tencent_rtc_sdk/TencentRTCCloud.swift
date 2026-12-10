import Foundation
#if canImport(TXLiteAVSDK_Professional)
import TXLiteAVSDK_Professional
#else
import TXLiteAVSDK_TRTC
#endif
import TXCustomBeautyProcesserPlugin

@objc(TencentRTCCloud) public class TencentRTCCloud: NSObject {
    private static let lock = NSRecursiveLock()
    private static var factory: ITXCustomBeautyProcesserFactory?
    private static var beautyProcesser: ITXCustomBeautyProcesser?
    private static var localVideoFrameProcessor: VideoFrameProcessor?
    private static var pixelFormat: TRTCVideoPixelFormat = ._Unknown
    private static var bufferType: TRTCVideoBufferType = .unknown

    @objc public static func getBeautyProcesserFactory() -> ITXCustomBeautyProcesserFactory? {
        lock.lock()
        defer { lock.unlock() }
        return factory
    }

    @objc public static func setBeautyProcesserFactory(factory: ITXCustomBeautyProcesserFactory?) {
        lock.lock()
        defer { lock.unlock() }
        self.factory = factory
    }

    @objc public static func enableVideoProcess(_ enable: Bool) -> Int32 {
        lock.lock()
        defer { lock.unlock() }
        if !enable {
            localVideoFrameProcessor = nil
            let code = TRTCCloud.sharedInstance().setLocalVideoProcessDelegete(
                nil, pixelFormat: pixelFormat, bufferType: bufferType)
            beautyProcesser = nil
            factory?.destroyCustomBeautyProcesser()
            return code
        }
        guard let customBeautyInstance = factory else {
            return -1
        }
        if beautyProcesser == nil {
            beautyProcesser = customBeautyInstance.createCustomBeautyProcesser()
        }
        guard let processer = beautyProcesser else {
            return -1
        }
        pixelFormat = VideoFrameProcessor.convertToTRTCPixelFormat(
            beautyPixelFormat: processer.getSupportedPixelFormat())
        bufferType = VideoFrameProcessor.convertToTRTCBufferType(
            beautyBufferType: processer.getSupportedBufferType())
        localVideoFrameProcessor = VideoFrameProcessor(processer)
        return TRTCCloud.sharedInstance().setLocalVideoProcessDelegete(
            localVideoFrameProcessor, pixelFormat: pixelFormat, bufferType: bufferType)
    }
}
