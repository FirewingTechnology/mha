import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import '../../config/app_config.dart';

enum CallPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

typedef CallPermissionRequester = Future<CallPermissionState> Function({required bool isVideo});
typedef CallSettingsOpener = Future<bool> Function();

/// Encapsulates ZegoCloud runtime permission checks and call widget construction
/// with session timeout and termination callbacks (no hardcoded production tokens).
class ZegoCallService {
  static Future<CallPermissionState>? _inFlightRequest;

  static Future<CallPermissionState> checkAndRequestCallPermissions({required bool isVideo}) {
    final existing = _inFlightRequest;
    if (existing != null) return existing;

    final future = _performPermissionRequest(isVideo: isVideo).whenComplete(() {
      _inFlightRequest = null;
    });
    _inFlightRequest = future;
    return future;
  }

  static Future<CallPermissionState> _performPermissionRequest({required bool isVideo}) async {
    final permissions = <Permission>[
      Permission.microphone,
      if (isVideo) Permission.camera,
    ];
    final statuses = await permissions.request();
    if (statuses.values.every((s) => s.isGranted)) {
      return CallPermissionState.granted;
    }
    if (statuses.values.any((s) => s.isPermanentlyDenied)) {
      return CallPermissionState.permanentlyDenied;
    }
    if (statuses.values.any((s) => s.isRestricted)) {
      return CallPermissionState.restricted;
    }
    return CallPermissionState.denied;
  }

  static Future<bool> requestCallPermissions({required bool isVideo}) async {
    return (await checkAndRequestCallPermissions(isVideo: isVideo)) == CallPermissionState.granted;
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

/// Guards ZegoCloud call initialization behind a single runtime permission check
/// with clear recovery actions for denied, permanently denied, and restricted states.
class ZegoPermissionCallGate extends StatefulWidget {
  final String callId;
  final String userId;
  final String userName;
  final bool isVideo;
  final String? zegoToken;
  final Duration? maxDuration;
  final VoidCallback onCallEnded;
  final CallPermissionRequester? permissionRequester;
  final CallSettingsOpener? settingsOpener;
  final WidgetBuilder? callWidgetBuilder;

  const ZegoPermissionCallGate({
    super.key,
    required this.callId,
    required this.userId,
    required this.userName,
    required this.isVideo,
    this.zegoToken,
    this.maxDuration,
    required this.onCallEnded,
    this.permissionRequester,
    this.settingsOpener,
    this.callWidgetBuilder,
  });

  @override
  State<ZegoPermissionCallGate> createState() => _ZegoPermissionCallGateState();
}

class _ZegoPermissionCallGateState extends State<ZegoPermissionCallGate> {
  CallPermissionState? _permissionState;
  bool _isChecking = false;
  Widget? _cachedCallWidget;

  @override
  void initState() {
    super.initState();
    _requestPermissionsOnce();
  }

  Future<void> _requestPermissionsOnce() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    try {
      final requester = widget.permissionRequester ?? ZegoCallService.checkAndRequestCallPermissions;
      final result = await requester(isVideo: widget.isVideo);
      if (!mounted) return;
      setState(() {
        _permissionState = result;
        _isChecking = false;
        if (result == CallPermissionState.granted && _cachedCallWidget == null) {
          _cachedCallWidget = widget.callWidgetBuilder != null
              ? widget.callWidgetBuilder!(context)
              : ZegoCallService.buildCallWidget(
                  callId: widget.callId,
                  userId: widget.userId,
                  userName: widget.userName,
                  isVideo: widget.isVideo,
                  zegoToken: widget.zegoToken,
                  maxDuration: widget.maxDuration,
                  onCallEnded: widget.onCallEnded,
                );
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _permissionState = CallPermissionState.denied;
        _isChecking = false;
      });
    }
  }

  @override
  void dispose() {
    _cachedCallWidget = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking || _permissionState == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              widget.isVideo
                  ? 'Checking microphone & camera permissions...'
                  : 'Checking microphone permission...',
            ),
          ],
        ),
      );
    }

    if (_permissionState == CallPermissionState.granted && _cachedCallWidget != null) {
      return _cachedCallWidget!;
    }

    final needsSettings = _permissionState == CallPermissionState.permanentlyDenied ||
        _permissionState == CallPermissionState.restricted;
    final mediaLabel = widget.isVideo ? 'Microphone and Camera' : 'Microphone';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isVideo ? Icons.videocam_off_rounded : Icons.mic_off_rounded,
              size: 56,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              '$mediaLabel Permission Required',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              needsSettings
                  ? 'Access is permanently denied or restricted. Please enable $mediaLabel access in system settings.'
                  : 'Please allow $mediaLabel access to join this live consultation.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (needsSettings)
              ElevatedButton(
                onPressed: () async {
                  final opener = widget.settingsOpener ?? openAppSettings;
                  await opener();
                },
                child: const Text('Open App Settings'),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _requestPermissionsOnce,
              child: const Text('Retry Permission Check'),
            ),
          ],
        ),
      ),
    );
  }
}
