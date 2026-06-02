import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../services/call_service.dart';
import 'package:logger/logger.dart';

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
  final Logger _logger = Logger();

  bool _isMicEnabled = true;
  bool _isCameraEnabled = true;
  bool _isSpeakerEnabled = true;
  int _callDurationSeconds = 0;
  late DateTime _callStartTime;

  @override
  void initState() {
    super.initState();
    _initiateCall();
    _startCallTimer();
  }

  void _startCallTimer() {
    _callStartTime = DateTime.now();
    Future.doWhile(() async {
      if (!mounted) return false;
      await Future.delayed(Duration(seconds: 1));
      setState(() {
        _callDurationSeconds =
            DateTime.now().difference(_callStartTime).inSeconds;
      });
      return mounted;
    });
  }

  Future<void> _initiateCall() async {
    try {
      final result = await _callService.initiateCall(
        receiverId: widget.recipientId,
        appointmentId: widget.appointmentId,
        callType: 'video',
      );

      if (result == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initiate call')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _logger.e('Error initiating call: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Call error: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _endCall() async {
    try {
      // In a real app, you'd have a callId from the initiated call
      final result = await _callService.endCall('temp-call-id', _callDurationSeconds);
      if (result && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Call ended')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _logger.e('Error ending call: $e');
    }
  }

  String _formatDuration(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background - Remote video
          Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.recipientImage != null)
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(widget.recipientImage!),
                    )
                  else
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: ThemeConfig.primary.withOpacity(0.3),
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                  SizedBox(height: 20),
                  Text(
                    widget.recipientName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Video Call',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Local video (small corner)
          Positioned(
            top: 40,
            right: 16,
            child: Container(
              width: 100,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Icon(Icons.videocam, color: Colors.white54, size: 40),
              ),
            ),
          ),

          // Call duration
          Positioned(
            top: 60,
            left: 16,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _formatDuration(_callDurationSeconds),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Call controls at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Microphone toggle
                  GestureDetector(
                    onTap: () {
                      setState(() => _isMicEnabled = !_isMicEnabled);
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _isMicEnabled
                            ? Colors.grey[600]
                            : Colors.red.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isMicEnabled ? Icons.mic : Icons.mic_off,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  // Camera toggle
                  GestureDetector(
                    onTap: () {
                      setState(() => _isCameraEnabled = !_isCameraEnabled);
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _isCameraEnabled
                            ? Colors.grey[600]
                            : Colors.red.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isCameraEnabled ? Icons.videocam : Icons.videocam_off,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  // Speaker toggle
                  GestureDetector(
                    onTap: () {
                      setState(() => _isSpeakerEnabled = !_isSpeakerEnabled);
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _isSpeakerEnabled
                            ? Colors.grey[600]
                            : Colors.red.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isSpeakerEnabled
                            ? Icons.speaker_phone
                            : Icons.speaker_off,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  // End call button
                  GestureDetector(
                    onTap: _endCall,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
