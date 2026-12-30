import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';

class WorkspaceSelectorScreen extends StatelessWidget {
  const WorkspaceSelectorScreen({super.key});

  Future<void> _selectWorkspace(BuildContext context, String workspaceId) async {
    final storage = SecureStorage();
    await storage.setHasSelectedWorkspace(true);
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_botanical_texture.jpg',
        textureOpacity: 0.10,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const NivaraBrandLogo(height: 40)
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: -0.06, end: 0),
                    const SizedBox(height: 24),
                    Text(
                      'Choose your\nworkspace',
                      style: NivaraTypography.display(context),
                    ).animate().fadeIn(delay: 100.ms, duration: 450.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 8),
                    Text(
                      'Select how you would like to experience NIVARA today.',
                      style: NivaraTypography.body(color: NivaraColors.textSecondary),
                    ).animate().fadeIn(delay: 160.ms),
                    const SizedBox(height: 24),
                    NivaraPhotoCard(
                      imageAsset: 'assets/images/wellness/hero_peace.jpg',
                      badge: 'For Clients & Patients',
                      title: 'Personal Wellness',
                      subtitle: 'Book confidential sessions, track your mood & find daily calm.',
                      height: 174,
                      onTap: () => _selectWorkspace(context, 'patient'),
                    ).animate().fadeIn(delay: 220.ms, duration: 500.ms).slideY(begin: 0.08, end: 0),
                    const SizedBox(height: 16),
                    NivaraPhotoCard(
                      imageAsset: 'assets/images/wellness/provider_care.jpg',
                      badge: 'For Therapists & Doctors',
                      title: 'Expert / Provider',
                      subtitle: 'Manage client care, appointments, live consultations & earnings.',
                      height: 174,
                      onTap: () => _selectWorkspace(context, 'provider'),
                    ).animate().fadeIn(delay: 320.ms, duration: 500.ms).slideY(begin: 0.08, end: 0),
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
