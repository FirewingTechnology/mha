import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SecureInfoCard extends StatelessWidget {
  const SecureInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: NivaraTheme.healingOrange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: NivaraTheme.healingOrange.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: NivaraTheme.healingOrange.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: NivaraTheme.healingOrange,
              size: 24,
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scaleXY(begin: 0.95, end: 1.05, duration: 1500.ms),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Your information is encrypted and securely protected.',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: NivaraTheme.textDarkCharcoal.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
