import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';

class HeroHeader extends StatefulWidget {
  const HeroHeader({super.key});

  @override
  State<HeroHeader> createState() => _HeroHeaderState();
}

class _HeroHeaderState extends State<HeroHeader> {
  final List<String> _phrases = [
    'You are safe here.\nOne conversation\ncan change everything.',
    'Welcome Home.',
    'Take a Deep Breath.',
    'You\'re Not Alone.',
    'Healing Starts Today.',
    'Everything Will Be Okay.',
  ];

  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _phrases.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 1200),
      switchInCurve: Curves.easeInOutCubic,
      switchOutCurve: Curves.easeInOutCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        _phrases[_currentIndex],
        key: ValueKey<int>(_currentIndex),
        textAlign: TextAlign.center,
        style: GoogleFonts.outfit(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: NivaraTheme.textDarkCharcoal,
          height: 1.3,
          letterSpacing: -0.5,
        ),
      ).animate(key: ValueKey(_currentIndex))
       .fadeIn(duration: 800.ms)
       .slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic),
    );
  }
}

