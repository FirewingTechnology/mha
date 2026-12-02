import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Wraps any live session screen and shows a real-time wallet deduction ticker.
/// Place it as an overlay or header inside chat/call screens.
class LiveSessionWalletTracker extends StatefulWidget {
  final String sessionId;
  final String expertName;
  final String sessionType; // 'chat', 'voice', 'video'
  final double ratePerMin;
  final double initialBalance;
  final VoidCallback onBalanceDepleted;

  const LiveSessionWalletTracker({
    super.key,
    required this.sessionId,
    required this.expertName,
    required this.sessionType,
    required this.ratePerMin,
    required this.initialBalance,
    required this.onBalanceDepleted,
  });

  @override
  State<LiveSessionWalletTracker> createState() =>
      _LiveSessionWalletTrackerState();
}

class _LiveSessionWalletTrackerState extends State<LiveSessionWalletTracker>
    with SingleTickerProviderStateMixin {
  static const _danger = Color(0xFFEF4444);
  static const _warn = Color(0xFFF59E0B);
  static const _safe = Color(0xFF10B981);
  static const _bg = Color(0xFF0F172A);

  late Timer _pingTimer;
  late Timer _uiTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  double _balance = 0;
  int _elapsedSeconds = 0;
  double _sessionCost = 0;

  @override
  void initState() {
    super.initState();
    _balance = widget.initialBalance;

    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim =
        Tween<double>(begin: 0.7, end: 1.0).animate(_pulseController);

    // Tick UI every second
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        // Show visual cost accrual (actual deduction happens on backend via /ping)
        _sessionCost = ((_elapsedSeconds / 60) * widget.ratePerMin);
      });
    });

    // Ping backend every 30s (Reserve-and-Commit)
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) => _ping());
  }

  Future<void> _ping() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final res = await http.post(
        Uri.parse('${AppConfig.apiUrl}/live_sessions/ping'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'sessionId': widget.sessionId}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _balance = (data['remainingBalance'] ?? _balance).toDouble();
          });
          if ((data['status'] ?? '') == 'insufficient_balance') {
            widget.onBalanceDepleted();
          }
        }
      } else if (res.statusCode == 402) {
        widget.onBalanceDepleted();
      }
    } catch (_) {
      // Silent fail — session continues, will be reconciled on end
    }
  }

  @override
  void dispose() {
    _pingTimer.cancel();
    _uiTimer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String get _formattedDuration {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _balanceColor {
    if (_balance < widget.ratePerMin) return _danger;
    if (_balance < widget.ratePerMin * 3) return _warn;
    return _safe;
  }

  IconData get _sessionIcon {
    switch (widget.sessionType) {
      case 'voice':
        return Icons.phone_in_talk_rounded;
      case 'video':
        return Icons.videocam_rounded;
      default:
        return Icons.chat_bubble_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _balanceColor.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: _balanceColor.withValues(alpha: 0.15),
              blurRadius: 16,
              spreadRadius: 2),
        ],
      ),
      child: Row(
        children: [
          // Pulsing live indicator
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: _balanceColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Session icon + type
          Icon(_sessionIcon, color: Colors.white70, size: 18),
          const SizedBox(width: 6),
          Text(
            widget.sessionType.toUpperCase(),
            style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2),
          ),

          const Spacer(),

          // Timer
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _formattedDuration,
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2),
              ),
              Text(
                '₹${widget.ratePerMin.toStringAsFixed(0)}/min',
                style: GoogleFonts.inter(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),

          const Spacer(),

          // Balance display
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${_balance.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                    color: _balanceColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800),
              ),
              Text(
                'Balance',
                style: GoogleFonts.inter(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),

          const SizedBox(width: 10),

          // Cost accrued
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-₹${_sessionCost.toStringAsFixed(2)}',
              style: GoogleFonts.inter(
                  color: _danger,
                  fontSize: 11,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
