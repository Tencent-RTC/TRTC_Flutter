import 'package:flutter/widgets.dart';
import 'package:tencent_rtc_sdk/src/impl/trtc/trtc_cloud_video_view_impl.dart';

/// Video view widget for displaying local video, remote video, or sub-stream
///
/// **Parameters:**
///
/// `onViewCreated`: Callback after the view is created, returns the generated `viewId`
class TRTCCloudVideoView extends StatefulWidget {
  /// Callback after the view is created, returns a `viewId` that uniquely
  /// identifies a platform view in Flutter.
  final ValueChanged<int>? onViewCreated;

  const TRTCCloudVideoView({super.key, this.onViewCreated});
  
  static bool containsViewId(int viewId) {
    return TRTCCloudVideoViewState.containsViewId(viewId);
  }

  @override
  State<TRTCCloudVideoView> createState() => TRTCCloudVideoViewState();
}
