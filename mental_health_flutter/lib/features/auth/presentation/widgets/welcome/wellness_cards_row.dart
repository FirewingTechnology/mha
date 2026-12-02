import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mental_health_flutter/core/widgets/glass_container.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';

class WellnessCardsRow extends StatelessWidget {
  const WellnessCardsRow({super.key});

  final List<Map<String, dynamic>> _cards = const [
    {
      'icon': Icons.eco_rounded, 
      'title': 'Feel Better',
      'subtitle': 'Nurture your mind\nevery day'
    },
    {
      'icon': Icons.favorite_rounded, 
      'title': 'Emotional Support',
      'subtitle': 'Talk, share, heal\ntogether'
    },
    {
      'icon': Icons.psychology_rounded, 
      'title': 'Mind Wellness',
      'subtitle': 'Stronger mind,\nbrighter you'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_cards.length, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? 0 : 6.0, 
                right: index == _cards.length - 1 ? 0 : 6.0
              ),
              child: _WellnessCard(
                icon: _cards[index]['icon'],
                title: _cards[index]['title'],
                subtitle: _cards[index]['subtitle'],
                delay: index * 200,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _WellnessCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int delay;

  const _WellnessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.delay,
  });

  @override
  State<_WellnessCard> createState() => _WellnessCardState();
}

class _WellnessCardState extends State<_WellnessCard> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _breathingController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, sin(_breathingController.value * pi) * 6),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: NivaraTheme.healingOrangeLight.withOpacity(0.08),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: GlassContainer(
              blur: 15,
              opacity: 0.65, // More white frosting
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          NivaraTheme.healingOrangeLight.withOpacity(0.2),
                          Colors.transparent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(
                      widget.icon,
                      color: NivaraTheme.healingOrange,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NivaraTheme.textDarkCharcoal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: NivaraTheme.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).animate().fadeIn(delay: Duration(milliseconds: widget.delay)).slideY(begin: 0.2, end: 0);
  }
}

