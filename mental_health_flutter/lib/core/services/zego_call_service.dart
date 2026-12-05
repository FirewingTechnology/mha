import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import '../../config/app_config.dart';

/// Encapsulates ZegoCloud runtime permission checks and call widget construction
/// with session timeout and termination callbacks (no hardcoded production tokens).
class ZegoCallService {
  static Future<bool> requestCallPermissions({required bool isVideo}) async {
    final permissions = <Permission>[
      Permission.microphone,
      if (isVideo) Permission.camera,
    ];
    final statuses = await permissions.request();
    return statuses.values.every((status) => status.isGranted);
  }

  static Widget buildCallWidget({
    required String callId,
    required String userId,
    required String userName,
    required bool isVideo,
    String? zegoToken,
    Duration? maxDuration,
    required VoidCallback onCallEnded,
  }) {
    final config = isVideo
        ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
        : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall();

    if (maxDuration != null) {
      config.duration = ZegoCallDurationConfig(
        isVisible: true,
        onDurationUpdate: (Duration duration) {
          if (duration >= maxDuration) {
            onCallEnded();
          }
        },
      );
    }

    return ZegoUIKitPrebuiltCall(
      appID: AppConfig.zegoAppId,
      appSign: '',
      token: zegoToken ?? '',
      userID: userId,
      userName: userName,
      callID: callId,
      config: config,
      events: ZegoUIKitPrebuiltCallEvents(
        onCallEnd: (ZegoCallEndEvent event, VoidCallback defaultAction) {
          onCallEnded();
          defaultAction.call();
        },
      ),
    );
  }
}
