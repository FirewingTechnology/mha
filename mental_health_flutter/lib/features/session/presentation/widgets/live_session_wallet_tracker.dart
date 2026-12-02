import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/consultation_controller.dart';
import '../../data/models/consultation_models.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';

class LiveSessionWalletTracker extends ConsumerStatefulWidget {
  final VoidCallback onBalanceDepleted;

  const LiveSessionWalletTracker({
    super.key,
    required this.onBalanceDepleted,
  });

  @override
  ConsumerState<LiveSessionWalletTracker> createState() => _LiveSessionWalletTrackerState();
}

class _LiveSessionWalletTrackerState extends ConsumerState<LiveSessionWalletTracker>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color _getBalanceColor(double balance, double rate) {
    if (balance < rate) return AppTheme.errorColor;
    if (balance < rate * 3) return Colors.orange;
    return AppTheme.successColor;
  }

  IconData _getSessionIcon(ConsultationMode mode) {
    switch (mode) {
      case ConsultationMode.voice:
        return Icons.phone_in_talk_rounded;
      case ConsultationMode.video:
        return Icons.videocam_rounded;
      default:
        return Icons.chat_bubble_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final consultationState = ref.watch(consultationControllerProvider);
    final walletState = ref.watch(walletControllerProvider);
    final session = consultationState.session;

    if (session == null || consultationState.status != ConsultationStatus.active) {
      return const SizedBox.shrink();
    }

    final balance = walletState.balance;
    final balanceColor = _getBalanceColor(balance, session.ratePerMinute);
    final accruedCost = consultationState.tick?.accruedCost ?? 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.backgroundDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: balanceColor.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: balanceColor.withValues(alpha: 0.15),
              blurRadius: 16,
              spreadRadius: 2),
        ],
      ),
      child: Row(
        children: [
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: balanceColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Icon(_getSessionIcon(session.mode), color: Colors.white70, size: 18),
          const SizedBox(width: 6),
          Text(
            session.mode.name.toUpperCase(),
            style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _formatDuration(consultationState.uiElapsedSeconds),
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2),
              ),
              Text(
                '₹${session.ratePerMinute.toStringAsFixed(0)}/min',
                style: GoogleFonts.inter(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${balance.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                    color: balanceColor,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-₹${accruedCost.toStringAsFixed(2)}',
              style: GoogleFonts.inter(
                  color: AppTheme.errorColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
