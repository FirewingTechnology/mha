import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import '../controllers/session_controller.dart';
import '../controllers/consultation_controller.dart';
import 'package:mental_health_flutter/features/session/data/models/session_model.dart';
import 'package:mental_health_flutter/features/chat/presentation/pages/chat_detail_screen.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  ConsumerState<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  int _waitingSecondsRemaining = 30;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startWaitingTimer();
  }

  void _startWaitingTimer() {
    _countdownTimer?.cancel();
    _waitingSecondsRemaining = 30;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final session = ref.read(sessionControllerProvider).currentSession;
      if (session?.status == 'active' || session?.status == 'ended') {
        timer.cancel();
        return;
      }
      if (_waitingSecondsRemaining > 0) {
        setState(() {
          _waitingSecondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _showEndSessionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "End Conversation?",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          "Your paid session will end and billing will be settled automatically based on actual duration.",
          style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text("Continue Chat", style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              final currentSid = ref.read(sessionControllerProvider).currentSession?.sessionId;
              ref.read(sessionControllerProvider.notifier).endSession();
              if (currentSid != null && currentSid.isNotEmpty) {
                ref.read(consultationControllerProvider.notifier).endConsultation(sessionId: currentSid);
              }
              Navigator.of(context).pop();
            },
            child: Text("End & Settle", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionControllerProvider);
    final session = state.currentSession;

    if (session == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 64, color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              Text("No active session", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Go Back", style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      );
    }

    final isWaiting = session.status == 'initiated' || session.status == 'waiting_for_expert' || session.status == 'queued';

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: isWaiting ? _buildWaitingView(session) : _buildActiveOrEndedView(state),
      ),
    );
  }

  Widget _buildWaitingView(SessionModel session) {
    final expertName = session.expertName ?? 'Consultation Expert';
    final rate = session.ratePerMinute.toStringAsFixed(0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // Pulsing Avatar Ring
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: _waitingSecondsRemaining / 30.0,
                  strokeWidth: 4,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                ),
              ),
              CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(
                  expertName.isNotEmpty ? expertName[0].toUpperCase() : 'E',
                  style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            "Connecting with $expertName",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF00D09E).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Paid Chat • ₹$rate/min • Wallet Reserved",
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF028A6B)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Expert has ${_waitingSecondsRemaining}s to accept your request...",
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ref.read(sessionControllerProvider.notifier).endSession();
                Navigator.of(context).pop();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.errorColor),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                "Cancel Request",
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.errorColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrEndedView(SessionState state) {
    final session = state.currentSession!;

    if (session.status == 'ended' || session.status == 'rejected' || session.status == 'expired') {
      final isRejected = session.status == 'rejected';
      final isExpired = session.status == 'expired';
      final title = isRejected
          ? "Expert Unavailable"
          : (isExpired ? "Request Timed Out" : "Session Completed");
      final desc = isRejected
          ? "The expert is currently unavailable. Your wallet reservation has been refunded."
          : (isExpired
              ? "The expert did not respond in time. Your wallet reservation has been refunded."
              : "Thank you for your consultation. Summary and settlement are complete.");

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isRejected || isExpired ? Icons.info_outline_rounded : Icons.check_circle_rounded,
                size: 72,
                color: isRejected || isExpired ? const Color(0xFFFF9F43) : AppTheme.primaryColor,
              ),
              const SizedBox(height: 20),
              Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(desc, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary)),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  ref.read(sessionControllerProvider.notifier).clearSession();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text("Done", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // Voice or Video Call Session
    if (session.sessionType == 'video' || session.sessionType == 'voice') {
      return Scaffold(
        appBar: AppBar(
          title: Text(session.sessionType.toUpperCase(), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.close, color: AppTheme.errorColor),
              onPressed: () => _showEndSessionDialog(context),
            )
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.videocam, size: 64, color: AppTheme.primaryColor),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => ref.read(sessionControllerProvider.notifier).joinVideoCall(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Join Call", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    final currentUser = ref.watch(authControllerProvider).user;
    final isDoctor = currentUser?.role != 'user' && currentUser?.role != 'patient';
    final otherUserId = isDoctor ? session.userId : (session.expertId ?? 'expert');
    final otherUserName = isDoctor ? (session.userName ?? 'Client') : (session.expertName ?? 'Consultation Expert');

    // Live Paid Chat Session
    return Scaffold(
      body: SafeArea(
        child: ChatDetailScreen(
          roomId: session.sessionId,
          otherUserId: otherUserId,
          otherUserName: otherUserName,
          isOnline: true,
          embeddedInSession: true,
          sessionId: session.sessionId,
          ratePerMinute: session.ratePerMinute,
          sessionType: session.sessionType,
          onBalanceDepleted: () {
            ref.read(sessionControllerProvider.notifier).endSession();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Session ended due to insufficient balance.")),
            );
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
