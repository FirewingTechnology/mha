import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../services/call_service.dart';
import 'package:logger/logger.dart';

class AudioCallScreen extends StatefulWidget {
  final String recipientId;
  final String recipientName;
  final String? recipientImage;
  final String? appointmentId;

  const AudioCallScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
    this.recipientImage,
    this.appointmentId,
  });

  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen> {
  final CallService _callService = CallService();
  final Logger _logger = Logger();

  bool _isMicEnabled = true;
  bool _isSpeakerEnabled = true;
  int _callDurationSeconds = 0;
  late DateTime _callStartTime;
  bool _isConnecting = true;

  @override
  void initState() {
    super.initState();
    _initiateCall();
    _startCallTimer();
  }

  void _startCallTimer() {
    _callStartTime = DateTime.now();
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    });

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
        callType: 'audio',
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ThemeConfig.primary, ThemeConfig.secondary],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Status text
              Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text(
                  _isConnecting ? 'Connecting...' : 'Connected',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Center: Avatar and name
              Column(
                children: [
                  // Avatar
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: widget.recipientImage != null
                        ? CircleAvatar(
                            backgroundImage:
                                NetworkImage(widget.recipientImage!),
                          )
                        : CircleAvatar(
                            backgroundColor: Colors.white24,
                            child: Icon(
                              Icons.person,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  SizedBox(height: 24),

                  // Name
                  Text(
                    widget.recipientName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Call duration
                  Text(
                    _formatDuration(_callDurationSeconds),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),

              // Controls at bottom
              Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    // Mute/Speaker row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Microphone toggle
                        GestureDetector(
                          onTap: () {
                            setState(() => _isMicEnabled = !_isMicEnabled);
                          },
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: _isMicEnabled
                                  ? Colors.white24
                                  : Colors.red.withOpacity(0.7),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white30,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              _isMicEnabled ? Icons.mic : Icons.mic_off,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        SizedBox(width: 40),

                        // Speaker toggle
                        GestureDetector(
                          onTap: () {
                            setState(
                                () => _isSpeakerEnabled = !_isSpeakerEnabled);
                          },
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: _isSpeakerEnabled
                                  ? Colors.white24
                                  : Colors.red.withOpacity(0.7),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white30,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              _isSpeakerEnabled
                                  ? Icons.speaker_phone
                                  : Icons.speaker_off,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40),

                    // End call button
                    GestureDetector(
                      onTap: _endCall,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.call_end,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
