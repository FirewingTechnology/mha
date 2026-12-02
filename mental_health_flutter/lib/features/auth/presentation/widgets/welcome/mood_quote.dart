import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'welcome_theme.dart';

class MoodQuote extends StatefulWidget {
  const MoodQuote({super.key});

  @override
  State<MoodQuote> createState() => _MoodQuoteState();
}

class _MoodQuoteState extends State<MoodQuote> {
  final List<String> _quotes = [
    '"Healing doesn\'t happen overnight."',
    '"Your feelings matter."',
    '"You deserve peace."',
    '"Every sunrise is another beginning."',
    '"Take it one step at a time."',
  ];

  late String _currentQuote;

  @override
  void initState() {
    super.initState();
    // Rotate quote (simulated as randomly picking one for now, but could be daily based on DateTime)
    final dayIndex = DateTime.now().day % _quotes.length;
    _currentQuote = _quotes[dayIndex];
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeIn,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              _currentQuote,
              textAlign: TextAlign.center,
              style: GoogleFonts.lora(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: WelcomeTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        );
      },
    );
  }
}
