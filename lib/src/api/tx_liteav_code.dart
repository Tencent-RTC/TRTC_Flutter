/// Used to notify customers of warnings and errors that occur during the use of TRTC
enum TXLiteAVError {

  // ---------------------------------------------------------------------------
  //       Basic error codes
  // ---------------------------------------------------------------------------

  /// No error.
  errNull(0),

  /// Unclassified error.
  errFailed(-1),

  /// An invalid parameter was passed in when the API was called.
  errInvalidParameter(-2),

  /// The API call was rejected.
  errRefused(-3),

  /// The current API cannot be called.
  errNotSupported(-4),

  /// Failed to call the API because the license is invalid.
  errInvalidLicense(-5),

  /// The request timed out.
  errRequestServerTimeout(-6),

  /// The server cannot process your request.
  errServerProcessFailed(-7),

  /// Disconnected from the server.
  errDisconnected(-8),

  // ---------------------------------------------------------------------------
  //       Video error codes
  // ---------------------------------------------------------------------------

  /// Failed to turn the camera on. After authorization, calling the system interface to open the camera was abnormal on mobile. This may occur when there is a problem with the camera configuration program (driver) on Windows or macOS. Disable and
  /// reenable the camera, restart the camera, or update the configuration program.
  errCameraStartFail(-1301),

  /// No permission to access to the camera. This usually occurs on mobile devices and may be because the user denied access.
  errCameraNotAuthorized(-1314),

  /// Incorrect camera parameter settings (unsupported values or others).
  errCameraSetParamFail(-1315),

  /// The camera is being used. Try another camera.
  errCameraOccupy(-1316),

  /// Failed to start screen recording. It occurs on a mobile device, it may be because the user denied screen sharing permission, it occurs on Windows or macOS, check whether the parameters of the screen recording API are set as required.
  errScreenCaptureStartFail(-1308),

  /// Screen recording failed. Screen recording is only supported on Android versions later than 5.0 and iOS versions later than 11.0.
  errScreenCaptureUnsurport(-1309),

  /// Screen recording was stopped by the system.
  errScreenCaptureStopped(-7001),

  /// No permission to publish the substream.
  errScreenShareNotAuthorized(-102015),

  /// Another user is publishing the substream.
  errScreenShraeOccupiedByOther(-102016),

  /// Failed to encode video frames. Encoder exception caused encoding failure.
  errVideoEncodeFail(-1303),

  /// Unsupported video resolution.
  errUnsupportedResolution(-1305),

  /// Custom video capturing: Unsupported pixel format.
  errPixelFormatUnsupported(-1327),

  /// Custom video capturing: Unsupported buffer type.
  errBufferTypeUnsupported(-1328),

  /// No available HEVC decoder found.
  errNoAvailableHevcDecoders(-2304),

  // ---------------------------------------------------------------------------
  //       Audio error codes
  // ---------------------------------------------------------------------------

  /// Failed to turn the mic on. This may occur when there is a problem with the mic configuration program (driver) on Windows or macOS. Disable and reenable the mic, restart the mic, or update the configuration program.
  errMicStartFail(-1302),

  /// No permission to access to the mic. This usually occurs on mobile devices and may be because the user denied access.
  errMicNotAuthorized(-1317),

  /// The mic is being used. The mic cannot be turned on when, for example, the user is having a call on the mobile device.
  errMicOccupy(-1319),

  /// Failed to turn the mic off.
  errMicStopFail(-1320),

  /// Failed to turn the speaker on. This may occur when there is a problem with the speaker configuration program (driver) on Windows or macOS. Disable and reenable the speaker, restart the speaker, or update the configuration program.
  errSpeakerStartFail(-1321),

  /// Failed to set speaker parameters.
  errSpeakerSetParamFail(-1322),

  /// Failed to turn the speaker off.
  errSpeakerStopFail(-1323),

  /// Failed to record computer audio, which may be because the audio driver is unavailable.
  errAudioPluginStartFail(-1330),

  /// No permission to install the audio driver.
  errAudioPluginInstallNotAuthorized(-1331),

  /// Failed to install the audio driver.
  errAudioPluginInstallFailed(-1332),

  /// The virtual sound card is installed successfully, but due to the restrictions of macOS, you cannot use it right after installation. Ask users to restart the app upon receiving this error code.
  errAudioPluginInstalledButNeedRestart(-1333),

  /// Failed to encode audio frames. This may occur if the SDK could not process the custom audio data passed in.
  errAudioEncodeFail(-1304),

  /// Unsupported audio sample rate.
  errUnsupportedSamplerate(-1306),

  /// System audio loopback startup encountered an error. Common error reasons and solutions are: 1. The current system version does not support the include or excluded specified process loopback function, which requires Windows system
  /// version 10.0.19042 (20H2) or higher. For x64 specified path loopback function, it also requires Windows system version 10.0.19042 (20H2) or higher. Please check the current system version. 2. Invalid input parameters (including empty
  /// parameters, non-existent input paths, non-existent process IDs, and non-existent device names). Please check whether the input parameters are legal. 3. No available speaker device, please check whether it is available.
  errSystemLoopbackStartFailed(-1307),

  /// The third party app loopback capture encountered an error. This error occurred after the third party app loopback was successfully started. During the sound collection process, the specified process or application unexpectedly exited. Please
  /// check the status of the specified process or application and try again by re-entering the process number
  errSystemLoopbackThirdPartyAppExit(-1324),

  // ---------------------------------------------------------------------------
  //       Network error codes
  // ---------------------------------------------------------------------------

  /// Failed to enter the room. For the reason, refer to the error message for -3301 in `onError`.
  errTrtcEnterRoomFailed(-3301),

  /// IP and signature request timed out. Check your network connection and whether your firewall allows UDP.
  /// Try visiting the IP address 162.14.22.165:8000 or 162.14.6.105:8000 and the domain default-query.trtc.tencent-cloud.com:8000.
  errTrtcRequestIpTimeout(-3307),

  /// Room entry request timed out. Check your network connection and whether VPN is used. You can also switch to 4G to run a test.
  errTrtcConnectServerTimeout(-3308),

  /// Empty room entry parameters. Please check whether valid parameters were passed in to the `enterRoom:appScene:` API.
  errTrtcRoomParamNull(-3316),

  /// Incorrect room entry parameter. Check whether `TRTCParams.sdkAppId` is empty.
  errTrtcInvalidSdkAppId(-3317),

  /// Incorrect room entry parameter. Check whether `TRTCParams.roomId` or `TRTCParams.strRoomId` is empty. Note that you cannot set both parameters.
  errTrtcInvalidRoomId(-3318),

  /// Incorrect room entry parameter. Check whether `TRTCParams.userId` is empty.
  errTrtcInvalidUserId(-3319),

  /// Incorrect room entry parameter. Check whether `TRTCParams.userSig` is empty.
  errTrtcInvalidUserSig(-3320),

  /// Request to enter room denied. Check whether you called `enterRoom` twice to enter the same room.
  errTrtcEnterRoomRefused(-3340),

  /// Advanced permission control is enabled but failed to verify `TRTCParams.privateMapKey`.
  /// For details, see [Enabling Advanced Permission Control](https://intl.cloud.tencent.com/document/product/647/35157).
  errTrtcInvalidPrivateMapkey(-100006),

  /// The service is unavailable. Check if you have used up your package or whether your Tencent Cloud account has overdue payments.
  errTrtcServiceSuspended(-100013),

  /// Failed to verify `UserSig`. Check whether `TRTCParams.userSig` is correct or valid.
  /// For details, see [UserSig Generation and Verification](https://intl.cloud.tencent.com/document/product/647/39074).
  errTrtcUserSigCheckFailed(-100018),

  /// The relay to CDN request timed out
  errTrtcPushThirdPartyCloudTimeout(-3321),

  /// The On-Cloud MixTranscoding request timed out.
  errTrtcMixTranscodingTimeout(-3322),

  /// Abnormal response packets for relay.
  errTrtcPushThirdPartyCloudFailed(-3323),

  /// Abnormal response packet for On-Cloud MixTranscoding.
  errTrtcMixTranscodingFailed(-3324),

  /// Signaling for publishing to the Tencent Cloud CDN timed out.
  errTrtcStartPublishingTimeout(-3333),

  /// Signaling for publishing to the Tencent Cloud CDN was abnormal.
  errTrtcStartPublishingFailed(-3334),

  /// Signaling for stopping publishing to the Tencent Cloud CDN timed out.
  errTrtcStopPublishingTimeout(-3335),

  /// Signaling for stopping publishing to the Tencent Cloud CDN was abnormal.
  errTrtcStopPublishingFailed(-3336),

  /// The co-anchoring request timed out.
  errTrtcConnectOtherRoomTimeout(-3326),

  /// The request to stop co-anchoring timed out.
  errTrtcDisconnectOtherRoomTimeout(-3327),

  /// Invalid parameter.
  errTrtcConnectOtherRoomInvalidParameter(-3328),

  /// The current user is an audience member and cannot request or stop cross-room communication. Please call `switchRole` to switch to an anchor first.
  errTrtcConnectOtherRoomAsAudience(-3330),

  // ---------------------------------------------------------------------------
  //       Background music error codes
  // ---------------------------------------------------------------------------

  /// Failed to open the file, such as invalid data found when processing input, ffmpeg protocol not found, etc.
  errBgmOpenFailed(-4001),

  /// Audio file decoding failed.
  errBgmDecodeFailed(-4002),

  /// The number exceeds the limit, such as preloading two background music at the same time.
  errBgmOverLimit(-4003),

  /// Invalid operation, such as calling a preload function after starting playback.
  errBgmInvalidOperation(-4004),

  /// Invalid path, Please check whether the path you passed points to a legal music file.
  errBgmInvalidPath(-4005),

  /// Invalid URL, Please use a browser to check whether the URL address you passed in can download the desired music file. If the operating system is iOS or MacOS, please ensure the use of HTTPS links.
  errBgmInvalidUrl(-4006),

  /// No audio stream, Please confirm whether the file you passed is a legal audio file and whether the file is damaged.
  errBgmNoAudioStream(-4007),

  /// Unsupported format, Please confirm whether the file format you passed is a supported file format. The mobile version supports \[mp3, aac, m4a, wav, ogg, mp4, mkv], and the desktop version supports \[mp3, aac, m4a, wav, mp4, mkv].
  errBgmFormatNotSupported(-4008),

  /// The number of concurrent BGM playbacks has exceeded the limit. This error occurs when more than 10 BGMs are playing simultaneously. Please check the number of concurrent BGM playbacks.
  errConcurrentBgmOverLimit(-4009),

  /// Failed to set the BGM music track. Please check whether the audio file contains the specified track index, or whether the track data is corrupted.
  errBgmSetMusicTrackFailed(-4010);

  const TXLiteAVError(this.value);

  final int value;

  static final Map<int, TXLiteAVError> _byValue = {
    for (final e in TXLiteAVError.values) e.value: e,
  };

  /// Returns the constant for [value], or `null` if [value] is unknown.
  static TXLiteAVError? fromValue(int value) => _byValue[value];
}

/// Warning codes.
enum TXLiteAVWarning {

  // ---------------------------------------------------------------------------
  //       Video warning codes
  // ---------------------------------------------------------------------------

  /// Failed to start the hardware encoder. Switched to software encoding.
  warningHwEncoderStartFail(1103),

  /// The codec changed.
  /// The additional field `type` in `onWarning` indicates the codec currently in use. `0` indicates H.264, and `1` indicates H.265.
  /// The additional field `hardware` in `onWarning` indicates the encoder type currently in use. `0` indicates software encoder, and `1` indicates hardware encoder.
  /// The additional field `stream` in `onWarning` indicates the stream type currently in use. `0` indicates big stream, and `1` indicates small stream, and `2` indicates sub stream.
  warningCurrentEncodeTypeChanged(1104),

  /// Insufficient CPU for software encoding. Switched to hardware encoding.
  warningVideoEncoderSwToHw(1107),

  /// The capturing frame rate of the camera is insufficient. This error occurs on some Android phones with built-in beauty filters.
  warningInsufficientCaptureFps(1108),

  /// Failed to start the software encoder.
  warningSwEncoderStartFail(1109),

  /// The capturing frame rate of the camera was reduced for balance between frame rate and performance.
  warningReduceCaptureResolution(1110),

  /// No available camera found.
  warningCameraDeviceEmpty(1111),

  /// The user didn't grant the application camera permission.
  warningCameraNotAuthorized(1112),

  /// Some functions may not work properly due to out of memory.
  warningOutOfMemory(1113),

  /// The camera is occupied.
  warningCameraIsOccupied(1114),

  /// The camera device is error.
  warningCameraDeviceError(1115),

  /// The camera is disconnected.
  warningCameraDisconnected(1116),

  /// The camera is started failed.
  warningCameraStartFailed(1117),

  /// The camera sever is died.
  warningCameraServerDied(1118),

  /// The user didn't grant the application screen recording permission.
  warningScreenCaptureNotAuthorized(1206),

  /// The codec changed. The additional field `type` in `onWarning` indicates the codec currently in use. `1` indicates H.265, and `0` indicates H.264. This field is not supported on Windows.
  warningCurrentDecodeTypeChanged(2008),

  /// Failed to decode the current video frame.
  warningVideoFrameDecodeFail(2101),

  /// Failed to start the hardware decoder. The software decoder is used instead.
  warningHwDecoderStartFail(2106),

  /// The hardware decoder failed to decode the first I-frame of the current stream. The SDK automatically switched to the software decoder.
  warningVideoDecoderHwToSw(2108),

  /// Failed to start the software decoder.
  warningSwDecoderStartFail(2109),

  /// Failed to render the video.
  warningVideoRenderFail(2110),

  /// The video driver version is too low.
  warningVideoDriverVersionTooLow(2111),

  /// The device does not support virtual background
  warningVirtualBackgroundDeviceUnsurported(8001),

  /// Virtual background not authorized
  warningVirtualBackgroundNotAuthorized(8002),

  /// Enable virtual background with invalid parameter
  warningVirtualBackgroundInvalidParameter(8003),

  /// Virtual background performance insufficient
  warningVirtualBackgroundPerformanceInsufficient(8004),

  /// Face distance callback notification.
  warningFaceDistanceCallback(8100),

  // ---------------------------------------------------------------------------
  //       Audio warning codes
  // ---------------------------------------------------------------------------

  /// No available mic found.
  warningMicrophoneDeviceEmpty(1201),

  /// No available speaker found.
  warningSpeakerDeviceEmpty(1202),

  /// The user didn't grant the application mic permission.
  warningMicrophoneNotAuthorized(1203),

  /// The audio capturing device is unavailable (which may be because the device is used by another application or is considered invalid by the system).
  warningMicrophoneDeviceAbnormal(1204),

  /// The audio playback device is unavailable (which may be because the device is used by another application or is considered invalid by the system).
  warningSpeakerDeviceAbnormal(1205),

  /// The bluetooth device failed to connect (which may be because another app is occupying the audio channel by setting communication mode).
  warningBluetoothDeviceConnectFail(1207),

  /// The audio capturing device is occupied.
  warningMicrophoneIsOccupied(1208),

  /// Failed to decode the current audio frame.
  warningAudioFrameDecodeFail(2102),

  /// Failed to write recorded audio into the file.
  warningAudioRecordingWriteFail(7001),

  /// Detect capture audio howling
  warningMicrophoneHowlingDetected(7002),

  // ---------------------------------------------------------------------------
  //       Network warning codes
  // ---------------------------------------------------------------------------

  /// The current user is an audience member and cannot publish audio or video. Please switch to an anchor first.
  warningIgnoreUpstreamForAudience(6001),

  /// The audio or video sending timestamps are abnormal, which may cause audio and video synchronization issues.
  warningUpstreamAudioAndVideoOutOfSync(6006),

  /// The server status is abnormal and reconnecting is in progress
  warningReconnectOnServerStatusAbnormal(6007);

  const TXLiteAVWarning(this.value);

  final int value;

  static final Map<int, TXLiteAVWarning> _byValue = {
    for (final e in TXLiteAVWarning.values) e.value: e,
  };

  /// Returns the constant for [value], or `null` if [value] is unknown.
  static TXLiteAVWarning? fromValue(int value) => _byValue[value];
}
