import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/consultation_controller.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';
import '../../data/models/consultation_models.dart';
import '../pages/active_consultation_screen.dart';

class ConsultationWaitingDialog extends ConsumerWidget {
  final String expertName;
  final String? expertPhoto;
  final String expertRole;
  final ConsultationMode mode;
  final double ratePerMinute;

  const ConsultationWaitingDialog({
    super.key,
    required this.expertName,
    this.expertPhoto,
    required this.expertRole,
    required this.mode,
    required this.ratePerMinute,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<ConsultationState>(consultationControllerProvider, (prev, next) {
      if (next.status == ConsultationStatus.active || next.status == ConsultationStatus.connecting) {
        Navigator.of(context, rootNavigator: true).pop();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const ActiveConsultationScreen(),
          ),
        );
      } else if (next.status == ConsultationStatus.rejected ||
          next.status == ConsultationStatus.expired ||
          next.status == ConsultationStatus.failed) {
        Navigator.of(context, rootNavigator: true).pop();
        if (next.errorMessage != null && next.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    });

    final state = ref.watch(consultationControllerProvider);
    final wallet = ref.watch(walletControllerProvider);
    final notifier = ref.read(consultationControllerProvider.notifier);

    final modeLabel = mode == ConsultationMode.voice
        ? 'Voice Call'
        : (mode == ConsultationMode.video ? 'Video Call' : 'Live Chat');

    final modeIcon = mode == ConsultationMode.voice
        ? Icons.call_rounded
        : (mode == ConsultationMode.video ? Icons.videocam_rounded : Icons.chat_bubble_rounded);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Breathing Pulsing Avatar with Ring
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  ),
                )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.2, 1.2), duration: 1800.ms),
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryColor, width: 2.5),
                  ),
                  child: ClipOval(
                    child: expertPhoto != null && expertPhoto!.isNotEmpty
                        ? Image.network(expertPhoto!, fit: BoxFit.cover)
                        : CircleAvatar(
                            backgroundColor: const Color(0xFFF1F5F9),
                            child: Text(
                              expertName.isNotEmpty ? expertName[0].toUpperCase() : 'P',
                              style: GoogleFonts.inter(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(modeIcon, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              "Waiting for $expertName...",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              expertRole.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 16),

            // Details card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        "Rate",
                        style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹${ratePerMinute.toStringAsFixed(0)}/min",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                  Column(
                    children: [
                      Text(
                        "Wallet Balance",
                        style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹${wallet.balance.toStringAsFixed(2)}",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                  Column(
                    children: [
                      Text(
                        "Mode",
                        style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        modeLabel,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Countdown indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    value: state.waitingSecondsRemaining / 30.0,
                    strokeWidth: 2.5,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    backgroundColor: const Color(0xFFE2E8F0),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Expires in ${state.waitingSecondsRemaining}s",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  notifier.cancelRequest();
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  "Cancel Request",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
