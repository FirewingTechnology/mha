import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _pages = const [
    {
      'title': 'Confidential Care, Anytime',
      'subtitle': 'Connect 1-on-1 with verified psychiatrists, therapists, and counselors in a safe, private space.',
      'image': 'assets/images/wellness/therapy_connect.jpg',
      'badge': 'Trusted Specialists',
    },
    {
      'title': 'Daily Calm & Reflections',
      'subtitle': 'Check in with your emotions, practice guided breathing, and build steady mental resilience.',
      'image': 'assets/images/wellness/hero_peace.jpg',
      'badge': 'Mindful Habits',
    },
    {
      'title': 'Someone Who Listens 24/7',
      'subtitle': 'Start a supportive conversation with your NIVARA AI Companion whenever your mind feels heavy.',
      'image': 'assets/images/wellness/ai_calm_aurora.jpg',
      'badge': 'Always Here',
    },
  ];

  Future<void> _completeOnboarding() async {
    final storage = SecureStorage();
    await storage.setHasCompletedOnboarding(true);
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_soft_waves.jpg',
        textureOpacity: 0.09,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 14, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const NivaraBrandLogo(height: 34),
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: Text(
                        'Skip',
                        style: NivaraTypography.label(color: NivaraColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) => _buildPage(_pages[index]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index ? NivaraColors.primary : NivaraColors.border,
                            borderRadius: BorderRadius.circular(NivaraRadii.pill),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    NivaraPrimaryButton(
                      label: _currentPage == _pages.length - 1 ? 'Get Started' : 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          _completeOnboarding();
                        }
                      },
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

  Widget _buildPage(Map<String, dynamic> page) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          Nivara3DTiltCard(
            borderRadius: NivaraRadii.xl,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NivaraRadii.xl),
              child: Stack(
                children: [
                  SizedBox(
                    height: 250,
                    width: double.infinity,
                    child: Image.asset(
                      page['image'] as String,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: NivaraStatusBadge.teal(page['badge'] as String),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 450.ms).scaleXY(begin: 0.95, end: 1.0),
          const SizedBox(height: 26),
          Text(
            page['title'] as String,
            textAlign: TextAlign.center,
            style: NivaraTypography.h1(),
          ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 10),
          Text(
            page['subtitle'] as String,
            textAlign: TextAlign.center,
            style: NivaraTypography.body(color: NivaraColors.textSecondary),
          ).animate().fadeIn(delay: 200.ms),
        ],
      ),
    );
  }
}
