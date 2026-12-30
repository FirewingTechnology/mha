import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/design_tokens.dart';

/// Calm textured background combining warm ivory/aqua gradient, subtle image texture, and ambient orbs.
class NivaraTexturedBackground extends StatelessWidget {
  final Widget child;
  final String textureAsset;
  final double textureOpacity;
  final bool showOrbs;

  const NivaraTexturedBackground({
    super.key,
    required this.child,
    this.textureAsset = 'assets/images/wellness/bg_botanical_texture.jpg',
    this.textureOpacity = 0.08,
    this.showOrbs = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Luminous Aurora Wellness gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFD5F2EC),
                Color(0xFFF3FAF8),
                Color(0xFFFCF0EA),
              ],
              stops: [0.0, 0.52, 1.0],
            ),
          ),
        ),
        // Subtle natural texture layer
        Opacity(
          opacity: textureOpacity,
          child: Image.asset(
            textureAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
        // Gentle floating ambient orbs
        if (showOrbs) ...[
          Positioned(
            top: -70,
            right: -50,
            child: _AmbientOrb(
              size: 270,
              color: NivaraColors.primary.withValues(alpha: 0.16),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).move(
                  duration: 5.seconds,
                  begin: Offset.zero,
                  end: const Offset(-18, 22),
                  curve: Curves.easeInOut,
                ),
          ),
          Positioned(
            bottom: 70,
            left: -80,
            child: _AmbientOrb(
              size: 230,
              color: NivaraColors.accent.withValues(alpha: 0.13),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).move(
                  duration: 6.seconds,
                  begin: Offset.zero,
                  end: const Offset(22, -16),
                  curve: Curves.easeInOut,
                ),
          ),
        ],
        child,
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _AmbientOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// Interactive 3D perspective card that responds smoothly to touch with depth tilt.
class Nivara3DTiltCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;

  const Nivara3DTiltCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = NivaraRadii.xl,
    this.padding,
    this.backgroundColor,
    this.border,
    this.boxShadow,
  });

  @override
  State<Nivara3DTiltCard> createState() => _Nivara3DTiltCardState();
}

class _Nivara3DTiltCardState extends State<Nivara3DTiltCard> {
  double _rx = 0;
  double _ry = 0;
  bool _pressed = false;

  void _updateTilt(Offset localPos, Size size) {
    if (size.width == 0 || size.height == 0) return;
    final dx = (localPos.dx / size.width - 0.5) * 2; // -1..1
    final dy = (localPos.dy / size.height - 0.5) * 2;
    setState(() {
      _ry = dx * 0.08;
      _rx = -dy * 0.08;
      _pressed = true;
    });
  }

  void _resetTilt() {
    setState(() {
      _rx = 0;
      _ry = 0;
      _pressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: widget.onTap,
          onPanDown: (d) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) _updateTilt(d.localPosition, box.size);
          },
          onPanUpdate: (d) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) _updateTilt(d.localPosition, box.size);
          },
          onPanEnd: (_) => _resetTilt(),
          onPanCancel: _resetTilt,
          onTapUp: (_) => _resetTilt(),
          onTapCancel: _resetTilt,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1.0, end: _pressed ? 0.98 : 1.0),
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            builder: (context, scale, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(_rx)
                ..rotateY(_ry)
                ..scale(scale);
              return Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: child,
              );
            },
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                color: widget.backgroundColor ?? NivaraColors.surface,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: widget.border ?? Border.all(color: NivaraColors.border),
                boxShadow: widget.boxShadow ?? NivaraShadows.elevated,
              ),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// 3D layered breathing sphere with specular highlight and concentric aura rings.
class NivaraBreathing3DOrb extends StatefulWidget {
  final double size;
  final Widget? centerChild;
  final Color primaryColor;
  final Color secondaryColor;

  const NivaraBreathing3DOrb({
    super.key,
    this.size = 140,
    this.centerChild,
    this.primaryColor = NivaraColors.primary,
    this.secondaryColor = const Color(0xFF4ECDC4),
  });

  @override
  State<NivaraBreathing3DOrb> createState() => _NivaraBreathing3DOrbState();
}

class _NivaraBreathing3DOrbState extends State<NivaraBreathing3DOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeInOutSine.transform(_ctrl.value);
        final scale = 0.92 + (t * 0.14);
        final rotY = math.sin(t * math.pi) * 0.10;
        return SizedBox(
          width: widget.size * 1.25,
          height: widget.size * 1.25,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer aura ring
              Transform.scale(
                scale: 0.95 + (t * 0.22),
                child: Container(
                  width: widget.size * 1.12,
                  height: widget.size * 1.12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.secondaryColor.withValues(alpha: 0.12 * (1.2 - t * 0.4)),
                  ),
                ),
              ),
              // Mid aura ring
              Transform.scale(
                scale: 0.94 + (t * 0.14),
                child: Container(
                  width: widget.size * 0.98,
                  height: widget.size * 0.98,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.primaryColor.withValues(alpha: 0.14),
                  ),
                ),
              ),
              // 3D shaded core sphere
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..rotateY(rotY)
                  ..scale(scale),
                child: Container(
                  width: widget.size * 0.82,
                  height: widget.size * 0.82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.35),
                      radius: 0.95,
                      colors: [
                        Colors.white.withValues(alpha: 0.95),
                        widget.secondaryColor,
                        widget.primaryColor,
                      ],
                      stops: const [0.0, 0.42, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: widget.centerChild ??
                        Image.asset(
                          'assets/images/nivara_icon.png',
                          width: widget.size * 0.42,
                          height: widget.size * 0.42,
                          fit: BoxFit.contain,
                        ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Photography-backed hero/feature card with smooth teal/dark scrim and 3D tilt.
class NivaraPhotoCard extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback? onTap;
  final double height;
  final double? width;

  const NivaraPhotoCard({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    this.badge,
    this.onTap,
    this.height = 176,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Nivara3DTiltCard(
        onTap: onTap,
        borderRadius: NivaraRadii.xl,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(NivaraRadii.xl),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: NivaraColors.primaryDark),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF104F4C).withValues(alpha: 0.20),
                      const Color(0xFF0E2B2A).withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(NivaraRadii.pill),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          badge!,
                          style: NivaraTypography.caption(color: Colors.white).copyWith(fontWeight: FontWeight.w700),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: NivaraTypography.h2(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: NivaraTypography.bodySmall(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: 10),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
