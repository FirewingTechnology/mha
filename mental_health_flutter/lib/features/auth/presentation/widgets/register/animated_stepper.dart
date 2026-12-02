import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedStepper extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const AnimatedStepper({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: NivaraTheme.healingOrange.withOpacity(0.1),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Step ${currentStep + 1} of $totalSteps',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: NivaraTheme.textDarkCharcoal,
            ),
          ),
          const SizedBox(width: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(totalSteps, (index) {
              bool isDone = index <= currentStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
                height: 6,
                width: isDone ? 24 : 12,
                decoration: BoxDecoration(
                  color: isDone ? NivaraTheme.healingOrange : Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isDone
                      ? [
                          BoxShadow(
                            color: NivaraTheme.healingOrange.withOpacity(0.6),
                            blurRadius: 6,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
              );
            }),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95));
  }
}
