import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({super.key, required this.password});

  bool get _hasMinLength => password.length >= 8;
  bool get _hasUppercase => password.contains(RegExp(r'[A-Z]'));
  bool get _hasNumber => password.contains(RegExp(r'[0-9]'));
  bool get _hasSymbol => password.contains(RegExp(r'[!@#\$&*~%]'));

  int get _strengthScore {
    int score = 0;
    if (_hasMinLength) score++;
    if (_hasUppercase) score++;
    if (_hasNumber) score++;
    if (_hasSymbol) score++;
    return score;
  }

  Color get _strengthColor {
    if (_strengthScore <= 1) return Colors.redAccent;
    if (_strengthScore <= 3) return Colors.orangeAccent;
    return Colors.green;
  }

  String get _strengthText {
    if (_strengthScore == 0) return 'Enter Password';
    if (_strengthScore <= 1) return 'Weak';
    if (_strengthScore <= 3) return 'Medium';
    return 'Strong';
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Password Strength',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: NivaraTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _strengthText,
                  key: ValueKey(_strengthText),
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: _strengthColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (index) {
              bool isFilled = index < _strengthScore;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isFilled ? _strengthColor : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _RequirementChip(label: '8+ Characters', isMet: _hasMinLength),
              _RequirementChip(label: 'Uppercase', isMet: _hasUppercase),
              _RequirementChip(label: 'Number', isMet: _hasNumber),
              _RequirementChip(label: 'Symbol', isMet: _hasSymbol),
            ],
          ),
        ],
      ).animate().fadeIn().slideY(begin: -0.1, end: 0),
    );
  }
}

class _RequirementChip extends StatelessWidget {
  final String label;
  final bool isMet;

  const _RequirementChip({required this.label, required this.isMet});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMet ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMet ? Colors.green.withOpacity(0.3) : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              key: ValueKey(isMet),
              size: 14,
              color: isMet ? Colors.green : NivaraTheme.textSecondary.withOpacity(0.5),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: isMet ? Colors.green.shade700 : NivaraTheme.textSecondary,
              fontWeight: isMet ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
