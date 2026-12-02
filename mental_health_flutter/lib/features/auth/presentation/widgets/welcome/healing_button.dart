import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';
import 'dart:math';

class HealingButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? leftIcon;

  const HealingButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.leftIcon,
  });

  @override
  State<HealingButton> createState() => _HealingButtonState();
}

class _HealingButtonState extends State<HealingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _controller.forward();
  void _onTapUp(TapUpDetails details) => _controller.reverse();
  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isPrimary ? Colors.white : NivaraTheme.healingOrange;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.onPressed,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _isHovered && !widget.isPrimary ? 1.02 : _scaleAnimation.value,
              child: Container(
                width: double.infinity,
                height: 56,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: widget.isPrimary
                      ? const LinearGradient(
                          colors: [NivaraTheme.healingOrangeLight, NivaraTheme.healingOrange],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                      : null,
                  color: widget.isPrimary ? null : Colors.white.withOpacity(0.4),
                  border: widget.isPrimary
                      ? null
                      : Border.all(color: NivaraTheme.healingOrangeLight.withOpacity(0.6), width: 1.5),
                  boxShadow: widget.isPrimary
                      ? [
                          BoxShadow(
                            color: NivaraTheme.healingOrange.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          )
                        ]
                      : [],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Shine effect for primary button
                    if (widget.isPrimary)
                      Positioned(
                        left: -50,
                        top: -50,
                        bottom: -50,
                        width: 40,
                        child: Transform.rotate(
                          angle: pi / 4,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(0.4),
                                  Colors.white.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ).animate(onPlay: (controller) => controller.repeat(reverse: false)).moveX(
                        begin: -100,
                        end: 400,
                        duration: const Duration(seconds: 3),
                        curve: Curves.easeInOutSine,
                      ),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.leftIcon != null)
                            Icon(widget.leftIcon, color: textColor, size: 24)
                          else if (!widget.isPrimary)
                            Icon(Icons.person_add_alt_1_rounded, color: textColor, size: 24)
                          else
                            const SizedBox(width: 24), // Spacer for balance
                            
                          Text(
                            widget.text,
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              letterSpacing: 0.2,
                            ),
                          ),
                          
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.isPrimary ? Colors.white.withOpacity(0.2) : Colors.transparent,
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded, 
                              color: textColor, 
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

