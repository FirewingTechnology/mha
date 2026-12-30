import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
import '../../../../core/router/app_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.height < 700;

    return Scaffold(
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_botanical_texture.jpg',
        textureOpacity: 0.09,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: isCompact ? 14 : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        decoration: BoxDecoration(
                          color: NivaraColors.surface.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(NivaraRadii.xl),
                          border: Border.all(color: NivaraColors.border),
                          boxShadow: NivaraShadows.card,
                        ),
                        child: const NivaraBrandLogo(height: 48),
                      ),
                    ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.08, end: 0),
                    SizedBox(height: isCompact ? 16 : 22),
                    NivaraPhotoCard(
                      imageAsset: 'assets/images/wellness/hero_peace.jpg',
                      badge: 'Trusted Mental Wellness',
                      title: 'Feel Heard. Find Peace.',
                      subtitle: 'Confidential 1-on-1 consultations with verified specialists.',
                      height: 185,
                    ).animate().fadeIn(delay: 120.ms, duration: 500.ms).scaleXY(begin: 0.96, end: 1.0),
                    const SizedBox(height: 14),
                    Row(
                      children: const [
                        _TrustPill(
                          icon: Icons.shield_outlined,
                          label: 'Private',
                          color: NivaraColors.primary,
                          bg: NivaraColors.primaryLight,
                        ),
                        SizedBox(width: 8),
                        _TrustPill(
                          icon: Icons.verified_user_outlined,
                          label: 'Verified',
                          color: NivaraColors.success,
                          bg: NivaraColors.successSoft,
                        ),
                        SizedBox(width: 8),
                        _TrustPill(
                          icon: Icons.bolt_rounded,
                          label: '24/7 Care',
                          color: NivaraColors.accentDark,
                          bg: NivaraColors.accentSoft,
                        ),
                      ],
                    ).animate().fadeIn(delay: 220.ms),
                    SizedBox(height: isCompact ? 18 : 24),
                    NivaraPrimaryButton(
                      label: 'Sign In to Account',
                      icon: Icons.login_rounded,
                      onPressed: () => Navigator.of(context).pushNamed(AppRouter.login),
                    ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 12),
                    NivaraSecondaryButton(
                      label: 'Create Patient Account',
                      icon: Icons.person_add_alt_1_outlined,
                      onPressed: () => Navigator.of(context).pushNamed(AppRouter.register),
                    ).animate().fadeIn(delay: 340.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed(AppRouter.registerProfessional),
                        icon: const Icon(Icons.medical_services_outlined, size: 17, color: NivaraColors.primary),
                        label: Text(
                          'Are you a specialist? Join as Provider',
                          style: NivaraTypography.label(color: NivaraColors.primary),
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;

  const _TrustPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(NivaraRadii.md),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: NivaraTypography.caption(color: NivaraColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
