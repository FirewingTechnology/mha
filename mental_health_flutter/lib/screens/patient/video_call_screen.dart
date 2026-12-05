import 'package:flutter/material.dart';
import '../../core/services/zego_call_service.dart';
import '../../core/storage/secure_storage.dart';
import '../../services/call_service.dart';

class VideoCallScreen extends StatefulWidget {
  final String recipientId;
  final String recipientName;
  final String? recipientImage;
  final String? appointmentId;

  const VideoCallScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
    this.recipientImage,
    this.appointmentId,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final CallService _callService = CallService();
  final SecureStorage _storage = SecureStorage();

  bool _isLoading = true;
  bool _permissionDenied = false;
  String? _errorMessage;
  String? _callId;
  String? _userId;
  String? _userName;
  String? _zegoToken;
  late DateTime _callStartTime;

  @override
  void initState() {
    super.initState();
    _callStartTime = DateTime.now();
    _setupCall();
  }

  Future<void> _setupCall() async {
    setState(() {
      _isLoading = true;
      _permissionDenied = false;
      _errorMessage = null;
    });

    final granted = await ZegoCallService.requestCallPermissions(isVideo: true);
    if (!granted) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _permissionDenied = true;
        });
      }
      return;
    }

    try {
      final user = await _storage.getUser();
      final currentUserId = user?['userId']?.toString() ?? user?['id']?.toString() ?? 'patient';
      final currentUserName = user?['name']?.toString() ?? 'NIVARA User';

      final result = await _callService.initiateCall(
        receiverId: widget.recipientId,
        appointmentId: widget.appointmentId,
        callType: 'video',
      );

      if (result == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Unable to start video consultation.';
          });
        }
        return;
      }

      final data = (result['data'] as Map<String, dynamic>?) ?? result;
      if (mounted) {
        setState(() {
          _userId = currentUserId;
          _userName = currentUserName;
          _callId = (data['roomId'] ?? data['sessionId'] ?? data['callId'] ?? widget.appointmentId ?? 'nivara_${widget.recipientId}').toString();
          _zegoToken = (data['zegoToken'] ?? data['callerToken'] ?? data['token'])?.toString();
          _callStartTime = DateTime.now();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Call connection error: $e';
        });
      }
    }
  }

  Future<void> _handleCallEnded() async {
    final duration = DateTime.now().difference(_callStartTime).inSeconds;
    if (_callId != null) {
      try {
        await _callService.endCall(_callId!, duration);
      } catch (_) {}
    }
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_permissionDenied) {
      return Scaffold(
        appBar: AppBar(title: const Text('Permissions Required')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.videocam_off, size: 56, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text(
                  'Camera and microphone permissions are required for video consultations.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _setupCall, child: const Text('Grant Permissions')),
              ],
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null || _callId == null || _userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Video Call')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_errorMessage ?? 'Unable to join call', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back')),
              ],
            ),
          ),
        ),
      );
    }

    return ZegoCallService.buildCallWidget(
      callId: _callId!,
      userId: _userId!,
      userName: _userName ?? 'NIVARA User',
      isVideo: true,
      zegoToken: _zegoToken,
      maxDuration: const Duration(minutes: 60),
      onCallEnded: _handleCallEnded,
    );
  }
}
