import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
import 'package:mental_health_flutter/features/discover/presentation/controllers/discover_controller.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';
import 'package:mental_health_flutter/features/profile/presentation/controllers/profile_controller.dart';
import 'package:mental_health_flutter/features/session/presentation/controllers/consultation_controller.dart';
import 'package:mental_health_flutter/features/session/presentation/pages/active_consultation_screen.dart';
import 'package:mental_health_flutter/features/session/presentation/widgets/consultation_waiting_dialog.dart';
import 'package:mental_health_flutter/features/session/data/models/consultation_models.dart';
import 'package:mental_health_flutter/features/ai_companion/presentation/pages/ai_companion_screen.dart';
import '../../../../screens/patient/assessments_screen.dart';
import '../../../../screens/patient/problem_type_filter_screen.dart';
import '../../../../screens/patient/progress_chart_screen.dart';
import '../../../../screens/patient/self_healing_screen.dart';
import '../../../../widgets/crisis_safety_dialog.dart';
import '../../../../screens/patient/ai_journal_screen.dart';
import '../../../../screens/patient/recovery_journey_screen.dart';
import '../../../../screens/patient/self_healing_hub_screen.dart';
import '../../../../screens/patient/ai_expert_matcher_screen.dart';
import '../../../../screens/patient/anonymous_healing_community_screen.dart';
import '../../../../widgets/spirit_companion_widget.dart';
import '../../../../screens/patient/healing_space_screen.dart';
import '../../../../screens/patient/digital_twin_visualizer_screen.dart';
import '../../../../screens/patient/recovery_coach_screen.dart';
import '../../../../screens/patient/wellness_feed_screen.dart';
import '../../../../screens/patient/heatmap_analytics_screen.dart';
import '../../../../screens/patient/therapist_workspace_screen.dart';
import '../../../../screens/patient/family_mode_screen.dart';
import '../../../../screens/patient/emotion_music_player_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  static bool _shownWelcomePopup = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(walletControllerProvider.notifier).fetchBalance();
      ref.read(discoverControllerProvider.notifier).fetchExperts();
      ref.read(profileControllerProvider.notifier).fetchProfile();
    });
    if (!_shownWelcomePopup) {
      _shownWelcomePopup = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _showCalmWelcomePopup();
        });
      });
    }
  }

  void _showCalmWelcomePopup() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF9F6),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF2D6A7E), Color(0xFF4ECDC4)],
                  ),
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                'Take a gentle breath',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You are in a safe, calm space. Want to talk to someone who truly listens right now?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AICompanionScreen()),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: Text(
                    'Chat With Someone Who Listens',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Explore at my own pace',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NivaraColors.background,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const _AnimatedBackground(),
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TopGlassBar(),
                      const SizedBox(height: 18),
                      const _MoodSelector(),
                      const SizedBox(height: 22),
                      const _DailyAffirmation(),
                      const SizedBox(height: 22),
                      const _AIHero(),
                      const SizedBox(height: 26),
                      const _ProblemDetectionSection(),
                      const SizedBox(height: 26),
                      const _EmotionalV9BrainSection(),
                      const SizedBox(height: 26),
                      const _LiveExpertsCarousel(),
                      const SizedBox(height: 26),
                      const _WellnessExercises(),
                      const SizedBox(height: 26),
                      const _MentalHealthLibrary(),
                      const SizedBox(height: 26),
                      const _CommunityPreview(),
                      const SizedBox(height: 120), // Padding for bottom nav
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Background & Effects
// ---------------------------------------------------------
class _AnimatedBackground extends StatelessWidget {
  const _AnimatedBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient (Soft Aqua to Warm Ivory)
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                NivaraColors.secondarySoft,
                NivaraColors.background,
                NivaraColors.background,
              ],
              stops: [0.0, 0.38, 1.0],
            ),
          ),
        ),
        // Subtle natural botanical texture
        Positioned.fill(
          child: Opacity(
            opacity: 0.08,
            child: Image.asset(
              'assets/images/wellness/bg_botanical_texture.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
        // Soft glowing orbs
        Positioned(
          top: -100,
          right: -50,
          child: _GlowOrb(color: NivaraColors.primaryLight.withValues(alpha: 0.7), size: 300),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).move(duration: 4.seconds, begin: const Offset(0, 0), end: const Offset(-20, 20)),
        Positioned(
          top: 150,
          left: -100,
          child: _GlowOrb(color: NivaraColors.accentSoft.withValues(alpha: 0.5), size: 250),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).move(duration: 5.seconds, begin: const Offset(0, 0), end: const Offset(30, -10)),
        // Particles
        ...List.generate(15, (index) {
          final random = math.Random(index);
          return Positioned(
            top: random.nextDouble() * 500,
            left: random.nextDouble() * 400,
            child: Container(
              width: random.nextDouble() * 4 + 2,
              height: random.nextDouble() * 4 + 2,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.white, blurRadius: 4)],
              ),
            ).animate(onPlay: (c) => c.repeat())
             .fadeIn(duration: 2.seconds)
             .move(duration: (random.nextInt(3) + 3).seconds, begin: const Offset(0, 0), end: Offset(random.nextDouble() * 50 - 25, -100))
             .fadeOut(duration: 2.seconds),
          );
        }),
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowOrb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color, blurRadius: size / 2, spreadRadius: size / 4),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Top Glass Bar
// ---------------------------------------------------------
class _TopGlassBar extends ConsumerWidget {
  const _TopGlassBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final name = profileState.profile?.firstName ?? 'Beautiful';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning,', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              Text(name, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            ],
          ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1, end: 0),
          Row(
            children: [
              InkWell(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const CrisisSafetyDialog(),
                ),
                borderRadius: BorderRadius.circular(NivaraRadii.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: NivaraColors.errorSoft,
                    borderRadius: BorderRadius.circular(NivaraRadii.pill),
                    border: Border.all(color: NivaraColors.error.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shield_outlined, color: NivaraColors.error, size: 16),
                      const SizedBox(width: 4),
                      Text('SOS', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: NivaraColors.error)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: NivaraColors.surface,
                  borderRadius: BorderRadius.circular(NivaraRadii.pill),
                  border: Border.all(color: NivaraColors.border),
                  boxShadow: NivaraShadows.card,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, color: NivaraColors.primary, size: 16),
                    const SizedBox(width: 6),
                    Text('₹${walletState.balance.toStringAsFixed(0)}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: NivaraColors.textPrimary, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ).animate().fadeIn(duration: 600.ms).slideX(begin: 0.1, end: 0),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Mood Selector
// ---------------------------------------------------------
class _MoodSelector extends StatelessWidget {
  const _MoodSelector();

  static const moods = [
    {'emoji': '😊', 'label': 'Great'},
    {'emoji': '😌', 'label': 'Calm'},
    {'emoji': '😐', 'label': 'Okay'},
    {'emoji': '😔', 'label': 'Sad'},
    {'emoji': '😫', 'label': 'Stressed'},
  ];

  void _showMoodReliefBottomSheet(BuildContext context, String label, String emoji) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Feeling $label Today?',
                        style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      Text(
                        'Let\'s take care of your mental well-being',
                        style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.auto_awesome, color: AppTheme.primaryColor),
                title: Text('Talk with Nivara AI for Stress Relief', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                subtitle: const Text('AI asks questions to help you feel better instantly'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AICompanionScreen()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.psychology, color: Color(0xFF6A11CB)),
                title: Text('Detect Problem & Check Score', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                subtitle: const Text('Take PHQ-9, GAD-7 or DASS-21 score calculation'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AssessmentsScreen()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.person_search_rounded, color: Color(0xFFFF6B35)),
                title: Text('Filter Doctors for $label', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                subtitle: const Text('Find licensed professionals specializing in your mood'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProblemTypeFilterScreen(callType: 'video')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('How are you feeling today?', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 90,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: moods.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final mood = moods[index];
              return GestureDetector(
                onTap: () => _showMoodReliefBottomSheet(context, mood['label']!, mood['emoji']!),
                child: Column(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(mood['emoji']!, style: const TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(height: 8),
                    Text(mood['label']!, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                  ],
                ).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.2, end: 0),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// Mental Health Problem Detection & Score System Section
// ---------------------------------------------------------
class _ProblemDetectionSection extends StatelessWidget {
  const _ProblemDetectionSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.spa_rounded, color: Color(0xFFFF6B35), size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Find Your Calm',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SelfHealingScreen()),
                  );
                },
                child: Row(
                  children: [
                    Text('Explore', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B35))),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFFFF6B35)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Gentle check-ins & soothing activities to ease tension and feel lighter',
            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        // Grid Cards
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _buildFeatureCard(
                context,
                title: 'Gentle Check-In',
                subtitle: '2-min mood reflection',
                emoji: '🌿',
                gradient: const [Color(0xFF5C6BC0), Color(0xFF7986CB)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AssessmentsScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: 'Find a Listener',
                subtitle: 'Talk to caring experts',
                emoji: '💬',
                gradient: const [Color(0xFFFF7E5F), Color(0xFFFEB47B)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProblemTypeFilterScreen(callType: 'video')),
                ),
              ),
              _buildFeatureCard(
                context,
                title: 'Your Journey',
                subtitle: 'Calm progress over time',
                emoji: '✨',
                gradient: const [Color(0xFF26A69A), Color(0xFF66BB6A)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProgressChartScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: 'Breathe & Unwind',
                subtitle: 'Guided calm & relief',
                emoji: '🧘',
                gradient: const [Color(0xFFF6A623), Color(0xFFFFCA62)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SelfHealingScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String emoji,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTestCard(
    BuildContext context, {
    required String title,
    required String duration,
    required String emoji,
    required String badge,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AssessmentsScreen()),
        );
      },
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: GoogleFonts.inter(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  duration,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Daily Affirmation
// ---------------------------------------------------------
class _DailyAffirmation extends StatelessWidget {
  const _DailyAffirmation();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white.withValues(alpha: 0.6), Colors.white.withValues(alpha: 0.3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Affirmation', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor, letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      Text('"I am capable of achieving inner peace and embracing my journey."', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppTheme.textPrimary, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.self_improvement_rounded, size: 48, color: AppTheme.primaryColor),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
    );
  }
}

// ---------------------------------------------------------
// AI Hero
// ---------------------------------------------------------
class _AIHero extends StatelessWidget {
  const _AIHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Nivara3DTiltCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AICompanionScreen()),
        ),
        borderRadius: 28,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/wellness/ai_calm_aurora.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: NivaraColors.primaryDark),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        NivaraColors.primaryDark.withValues(alpha: 0.88),
                        NivaraColors.primary.withValues(alpha: 0.68),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NivaraStatusBadge(
                            label: 'Nivara AI Companion',
                            color: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Talk to someone who listens.',
                            style: NivaraTypography.h2(color: Colors.white),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: NivaraColors.accent,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: NivaraColors.accent.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              'Start Chat',
                              style: GoogleFonts.manrope(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const NivaraBreathing3DOrb(
                      size: 72,
                      primaryColor: Color(0xFF176B67),
                      secondaryColor: Color(0xFF64DFDF),
                      centerChild: Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 700.ms, delay: 150.ms).slideY(begin: 0.08, end: 0),
    );
  }
}

// ---------------------------------------------------------
// Live Experts Carousel
// ---------------------------------------------------------
class _LiveExpertsCarousel extends ConsumerWidget {
  const _LiveExpertsCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverControllerProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Live Experts', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 800.ms),
                    const SizedBox(width: 4),
                    Text('Live Now', style: GoogleFonts.inter(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: state.isLoading 
              ? _buildSkeletonList() 
              : (state.experts.isEmpty 
                  ? const Center(child: Text('No experts live currently.'))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.experts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final expert = state.experts[index];
                        return InkWell(
                          onTap: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => ConsultationWaitingDialog(
                                expertName: expert.fullName,
                                expertPhoto: expert.profilePhoto,
                                expertRole: expert.role,
                                mode: ConsultationMode.chat,
                                ratePerMinute: expert.chatRatePerMin > 0 ? expert.chatRatePerMin : 15.0,
                              ),
                            );
                            ref.read(consultationControllerProvider.notifier).requestConsultation(
                              expertId: expert.id,
                              expertRole: expert.role,
                              expertName: expert.fullName,
                              expertPhoto: expert.profilePhoto,
                              ratePerMinute: expert.chatRatePerMin > 0 ? expert.chatRatePerMin : 15.0,
                              mode: ConsultationMode.chat,
                            );
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 140,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 8))
                              ],
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 16),
                                    Container(
                                      height: 72, width: 72,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                        boxShadow: [
                                          BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4)),
                                        ],
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            (expert.profilePhoto != null && expert.profilePhoto!.isNotEmpty)
                                                ? expert.profilePhoto!
                                                : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(expert.fullName)}&background=random&color=fff&size=150',
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                        color: Colors.grey.shade100,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text(
                                        expert.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        expert.role.toUpperCase(),
                                        style: GoogleFonts.inter(fontSize: 9, color: AppTheme.primaryColor, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                                Positioned(
                                  top: 10, right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)],
                                    ),
                                    child: Container(
                                      width: 8, height: 8,
                                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 800.ms),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2, end: 0);
                      },
                    )),
        ),
      ],
    );
  }

  Widget _buildSkeletonList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(width: 16),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          width: 140,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Wellness Exercises
// ---------------------------------------------------------
class _WellnessExercises extends StatelessWidget {
  const _WellnessExercises();

  static const exercises = [
    {'title': 'Breathing', 'icon': Icons.air_rounded, 'color': Color(0xFF8ECAE6)},
    {'title': 'Meditation', 'icon': Icons.spa_rounded, 'color': Color(0xFFB5E2FA)},
    {'title': 'Focus', 'icon': Icons.center_focus_strong_rounded, 'color': Color(0xFFF9A03F)},
    {'title': 'Sleep', 'icon': Icons.nightlight_round, 'color': Color(0xFF5A189A)},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Wellness Exercises', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: exercises.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final e = exercises[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SelfHealingScreen()),
                ),
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(
                    color: (e['color'] as Color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: (e['color'] as Color).withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(e['icon'] as IconData, color: e['color'] as Color, size: 32),
                      const SizedBox(height: 8),
                      Text(e['title'] as String, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    ],
                  ),
                ).animate().fadeIn(delay: (100 * index).ms).scaleXY(begin: 0.8, end: 1.0),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// Upcoming Sessions
// ---------------------------------------------------------
class _UpcomingSessions extends ConsumerWidget {
  const _UpcomingSessions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(consultationControllerProvider);
    final session = state.session;
    final isActive = state.status == ConsultationStatus.active || state.status == ConsultationStatus.connecting;

    if (!isActive || session == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Active Consultation', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActiveConsultationScreen()),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.green.shade200, width: 1.5),
                boxShadow: [BoxShadow(color: Colors.green.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(16)),
                    child: Icon(Icons.wifi_tethering_rounded, color: Colors.green.shade700, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(session.expertName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(6)),
                              child: Text("LIVE", style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('Tap to resume live consultation', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
                ],
              ),
            ),
          ).animate().fadeIn().slideX(begin: 0.1, end: 0),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Trending Experts
// ---------------------------------------------------------
class _TrendingExperts extends ConsumerWidget {
  const _TrendingExperts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverControllerProvider);
    if (state.isLoading) return const SizedBox.shrink();
    if (state.experts.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recommended For You', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          ...state.experts.take(3).map((e) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 4))],
                border: Border.all(color: Colors.grey.shade50, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    height: 56, width: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade100,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
                      image: DecorationImage(
                        image: NetworkImage(
                          (e.profilePhoto != null && e.profilePhoto!.isNotEmpty)
                              ? e.profilePhoto!
                              : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(e.fullName)}&background=random&color=fff&size=150',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.role.toUpperCase(),
                          style: GoogleFonts.inter(fontSize: 10, color: AppTheme.primaryColor, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                            const SizedBox(width: 4),
                            Text(e.rating.toStringAsFixed(1), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => ConsultationWaitingDialog(
                          expertName: e.fullName,
                          expertPhoto: e.profilePhoto,
                          expertRole: e.role,
                          mode: ConsultationMode.chat,
                          ratePerMinute: e.chatRatePerMin > 0 ? e.chatRatePerMin : 15.0,
                        ),
                      );
                      ref.read(consultationControllerProvider.notifier).requestConsultation(
                        expertId: e.id,
                        expertRole: e.role,
                        expertName: e.fullName,
                        expertPhoto: e.profilePhoto,
                        ratePerMinute: e.chatRatePerMin > 0 ? e.chatRatePerMin : 15.0,
                        mode: ConsultationMode.chat,
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.primaryColor, Color(0xFFFF9A8B)]),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: Text('Connect', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Mental Health Library
// ---------------------------------------------------------
class _MentalHealthLibrary extends StatelessWidget {
  const _MentalHealthLibrary();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Calm Reads & Reflections', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WellnessFeedScreen()),
                ),
                child: Text('See All', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 168,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final titles = [
                'Letting Go of Overthinking',
                'Deep Rest & Better Sleep',
                'Gentle Self-Compassion',
              ];
              final subtitles = [
                'Quiet racing thoughts in 3 minutes',
                'Wind down peacefully before bed',
                'Be kind to yourself on heavy days',
              ];
              final images = [
                'assets/images/wellness/bg_misty_forest.jpg',
                'assets/images/wellness/sleep_night.jpg',
                'assets/images/wellness/mindful_journal.jpg',
              ];
              return NivaraPhotoCard(
                width: 248,
                height: 168,
                imageAsset: images[index],
                badge: '3 min read',
                title: titles[index],
                subtitle: subtitles[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WellnessFeedScreen()),
                ),
              ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.06, end: 0);
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// Community Preview
// ---------------------------------------------------------
class _CommunityPreview extends StatelessWidget {
  const _CommunityPreview();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Community', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const Icon(Icons.arrow_forward, color: AppTheme.primaryColor),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 40,
                  child: Stack(
                    children: List.generate(3, (i) => Positioned(
                      left: i * 20.0,
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          image: DecorationImage(image: NetworkImage('https://picsum.photos/seed/$i/100'), fit: BoxFit.cover),
                        ),
                      ),
                    )),
                  ),
                ),
                Expanded(
                  child: Text('Join 10,000+ others sharing their healing journey.', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
                )
              ],
            )
          ],
        ),
      ).animate().fadeIn().slideY(begin: 0.1, end: 0),
    );
  }
}

// ---------------------------------------------------------
// Animated Charts (Static Premium UI)
// ---------------------------------------------------------
class _AnimatedCharts extends StatelessWidget {
  const _AnimatedCharts();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Wellness Tracking', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          Container(
            height: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                final heights = [40.0, 70.0, 50.0, 90.0, 60.0, 110.0, 80.0];
                final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 16,
                      height: heights[index],
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.primaryColor, AppTheme.primaryColor.withValues(alpha: 0.4)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ).animate().scaleY(begin: 0, end: 1.0, duration: 800.ms, delay: (100 * index).ms, alignment: Alignment.bottomCenter),
                    const SizedBox(height: 8),
                    Text(days[index], style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                  ],
                );
              }),
            ),
          ).animate().fadeIn(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// NIVARA V8 Emotional OS Hub Section
// ---------------------------------------------------------
class _EmotionalV8HubSection extends StatelessWidget {
  const _EmotionalV8HubSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6A11CB).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_motion_rounded, color: Color(0xFF6A11CB), size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                'Emotional Intelligence OS',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Long-term emotional memory, recovery timelines, 50+ healing activities & peer communities',
            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildHubCard(
                context,
                title: 'AI Journal',
                subtitle: 'Voice & text notes with AI emotional summary',
                emoji: '📖',
                gradient: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AIJournalScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildHubCard(
                context,
                title: 'Recovery Roadmap',
                subtitle: 'Day 1 to 365 healing timeline & score %',
                emoji: '🛣️',
                gradient: const [Color(0xFF27AE60), Color(0xFF11998E)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RecoveryJourneyScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildHubCard(
                context,
                title: '50+ Healing Hub',
                subtitle: 'Breathing, Grounding, Sleep & Pomodoro',
                emoji: '🧘',
                gradient: const [Color(0xFFFF6B35), Color(0xFFFF8E53)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SelfHealingHubScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildHubCard(
                context,
                title: 'AI Doctor Matcher',
                subtitle: 'Pre-session intake brief & care plan',
                emoji: '🩺',
                gradient: const [Color(0xFFE67E22), Color(0xFFF39C12)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AIExpertMatcherScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildHubCard(
                context,
                title: 'Peer Community',
                subtitle: 'Safe anonymous peer support channels',
                emoji: '🤝',
                gradient: const [Color(0xFF9B59B6), Color(0xFF8E44AD)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AnonymousHealingCommunityScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String emoji,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// NIVARA V9 Digital Healing Brain Hub Section
// ---------------------------------------------------------
class _EmotionalV9BrainSection extends StatelessWidget {
  const _EmotionalV9BrainSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.psychology_rounded, color: Color(0xFFFF6B35), size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                'Your Peaceful Space',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Calming environments, daily gentle guidance & personal reflection',
            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildBrainCard(
                context,
                title: 'Healing Space',
                subtitle: '12 nature environments with rain & particles',
                emoji: '🌅',
                gradient: const [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
                textColor: const Color(0xFF1A2340),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HealingSpaceScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Emotional Twin',
                subtitle: 'Healing Tree, Hope Garden & Stress Cloud',
                emoji: '🧬',
                gradient: const [Color(0xFFa1c4fd), Color(0xFFc2e9fb)],
                textColor: const Color(0xFF1A2340),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DigitalTwinVisualizerScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Recovery Coach',
                subtitle: 'Morning, Afternoon & Night healing plan',
                emoji: '🎯',
                gradient: const [Color(0xFFFF6B35), Color(0xFFFF8E53)],
                textColor: Colors.white,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RecoveryCoachScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Wellness Feed',
                subtitle: 'Daily AI articles, videos & quotes',
                emoji: '📰',
                gradient: const [Color(0xFF84fab0), Color(0xFF8fd3f4)],
                textColor: const Color(0xFF1A2340),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WellnessFeedScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: '365-Day Heatmaps',
                subtitle: 'Animated Mood, Sleep & Stress calendars',
                emoji: '📅',
                gradient: const [Color(0xFFfccb90), Color(0xFFd782d9)],
                textColor: const Color(0xFF1A2340),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HeatmapAnalyticsScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Emotion Music',
                subtitle: 'Adaptive nature audio & 528Hz healing tones',
                emoji: '🎵',
                gradient: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
                textColor: Colors.white,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EmotionMusicPlayerScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Therapist Briefing',
                subtitle: 'Clinical summary & session preparation',
                emoji: '👨‍⚕️',
                gradient: const [Color(0xFF27AE60), Color(0xFF11998E)],
                textColor: Colors.white,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TherapistWorkspaceScreen()),
                ),
              ),
              const SizedBox(width: 12),
              _buildBrainCard(
                context,
                title: 'Family Support',
                subtitle: 'Consent-based wellness updates & notes',
                emoji: '👨‍👩‍👧',
                gradient: const [Color(0xFF9B59B6), Color(0xFF8E44AD)],
                textColor: Colors.white,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FamilyModeScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBrainCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String emoji,
    required List<Color> gradient,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                Icon(Icons.arrow_forward_rounded, color: textColor.withValues(alpha: 0.7), size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: textColor.withValues(alpha: 0.85),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
