import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mental_health_flutter/core/widgets/glass_container.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';

class AnimatedStatistics extends StatelessWidget {
  const AnimatedStatistics({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GlassContainer(
        blur: 15,
        opacity: 0.5,
        borderRadius: BorderRadius.circular(30),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const _StatItem(
              icon: Icons.people_outline_rounded,
              target: 10,
              suffix: ',000+',
              label: 'Lives Supported',
            ),
            Container(width: 1, height: 30, color: Colors.black12),
            const _StatItem(
              icon: Icons.person_outline_rounded,
              target: 500,
              suffix: '+',
              label: 'Experts',
            ),
            Container(width: 1, height: 30, color: Colors.black12),
            const _StatItem(
              icon: Icons.support_agent_rounded,
              target: 24,
              suffix: 'x7',
              label: 'Support',
            ),
          ],
        ),
      ).animate().fadeIn(duration: 800.ms, delay: 600.ms).slideY(begin: 0.2, end: 0),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final int target;
  final String suffix;
  final String label;

  const _StatItem({
    required this.icon,
    required this.target,
    required this.suffix,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: NivaraTheme.healingOrange, size: 28),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: target),
              duration: const Duration(seconds: 2),
              curve: Curves.easeOutQuart,
              builder: (context, value, child) {
                return Text(
                  '$value$suffix',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: NivaraTheme.healingOrange,
                  ),
                );
              },
            ),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: NivaraTheme.textDarkCharcoal,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

