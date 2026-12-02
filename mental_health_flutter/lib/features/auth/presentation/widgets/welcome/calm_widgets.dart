import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mental_health_flutter/core/widgets/glass_container.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';

class CalmWidgets extends StatefulWidget {
  const CalmWidgets({super.key});

  @override
  State<CalmWidgets> createState() => _CalmWidgetsState();
}

class _CalmWidgetsState extends State<CalmWidgets> with TickerProviderStateMixin {
  bool _isAudioEnabled = true;

  final List<Map<String, dynamic>> _features = [
    {'icon': Icons.security_rounded, 'label': 'Secure'},
    {'icon': Icons.lock_outline_rounded, 'label': 'Private'},
    {'icon': Icons.verified_rounded, 'label': 'Verified Experts'},
    {'icon': Icons.auto_awesome_rounded, 'label': 'AI Assisted'},
    {'icon': Icons.mic_none_rounded, 'label': 'Voice & Video'},
  ];

  late AnimationController _eqController;

  @override
  void initState() {
    super.initState();
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _eqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Features Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: GlassContainer(
            blur: 10,
            opacity: 0.6,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            borderRadius: BorderRadius.circular(30),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 16.0,
              runSpacing: 10.0,
              children: List.generate(_features.length, (index) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_features[index]['icon'], size: 16, color: NivaraTheme.healingOrange),
                    const SizedBox(width: 6),
                    Text(
                      _features[index]['label'],
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: NivaraTheme.textDarkCharcoal,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: Duration(milliseconds: 800 + (index * 100))).scaleXY(begin: 0.8, end: 1.0);
              }),
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Ambient Sounds Toggle
        GestureDetector(
          onTap: () {
            setState(() {
              _isAudioEnabled = !_isAudioEnabled;
              if (_isAudioEnabled) {
                _eqController.repeat(reverse: true);
              } else {
                _eqController.stop();
              }
            });
          },
          child: GlassContainer(
            blur: 10,
            opacity: 0.5,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            borderRadius: BorderRadius.circular(30),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.eco_rounded,
                  color: NivaraTheme.healingOrange,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  _isAudioEnabled ? 'Nature Sounds: On' : 'Nature Sounds: Off',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: NivaraTheme.textDarkCharcoal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                // Equalizer Animation
                SizedBox(
                  height: 16,
                  width: 24,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(4, (index) {
                      return AnimatedBuilder(
                        animation: _eqController,
                        builder: (context, child) {
                          double heightMultiplier = _isAudioEnabled 
                            ? ((index % 2 == 0 ? 1 : -1) * 0.5 * _eqController.value) + 0.5 
                            : 0.2;
                          return Container(
                            width: 3,
                            height: 16 * heightMultiplier.abs().clamp(0.2, 1.0),
                            decoration: BoxDecoration(
                              color: NivaraTheme.healingOrange,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 1500.ms).slideY(begin: 0.5, end: 0),
        
        const SizedBox(height: 24),
        
        // Bottom Quote
        GlassContainer(
          blur: 10,
          opacity: 0.6,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          borderRadius: BorderRadius.circular(30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'You matter.',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: NivaraTheme.textDarkCharcoal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'We\'re always here.',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: NivaraTheme.healingOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 1800.ms),
      ],
    );
  }
}

