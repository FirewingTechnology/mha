import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/discover_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import 'package:mental_health_flutter/features/discover/data/models/expert_model.dart';
import 'package:mental_health_flutter/features/session/data/models/consultation_models.dart';
import 'package:mental_health_flutter/features/session/presentation/controllers/consultation_controller.dart';
import 'package:mental_health_flutter/features/session/presentation/widgets/consultation_waiting_dialog.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';
import 'package:mental_health_flutter/features/wallet/presentation/pages/wallet_screen.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  const DiscoverScreen({super.key, this.initialCategory});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      ref.read(walletControllerProvider.notifier).fetchBalance();
      if (widget.initialCategory != null) {
        ref.read(discoverControllerProvider.notifier).setFilters(role: widget.initialCategory);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(discoverControllerProvider.notifier).fetchExperts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoverControllerProvider);
    final notifier = ref.read(discoverControllerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6), // Warm off-white
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            // Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip('All', state.selectedRole == null, () => notifier.setFilters(role: null)),
                  _buildFilterChip('Psychiatrist', state.selectedRole == 'psychiatrist', () => notifier.setFilters(role: 'psychiatrist')),
                  _buildFilterChip('Counselor', state.selectedRole == 'counselor', () => notifier.setFilters(role: 'counselor')),
                  _buildFilterChip('Mentor', state.selectedRole == 'mentor', () => notifier.setFilters(role: 'mentor')),
                  _buildFilterChip('Buddy', state.selectedRole == 'buddy', () => notifier.setFilters(role: 'buddy')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Promotional Banner
            _buildPromoBanner(),
            const SizedBox(height: 16),
            // List of Experts
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => notifier.fetchExperts(refresh: true),
                color: AppTheme.primaryColor,
                child: state.experts.isEmpty && state.isLoading
                    ? _buildLoadingList()
                    : state.experts.isEmpty
                        ? const Center(child: Text('No experts found.'))
                        : ListView.separated(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                            itemCount: state.experts.length + (state.hasMore ? 1 : 0),
                            separatorBuilder: (context, index) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              if (index >= state.experts.length) {
                                return const ShimmerLoading(width: double.infinity, height: 140);
                              }
                              return _buildExpertCard(context, state.experts[index]).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.1, end: 0);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.explore_rounded, color: AppTheme.primaryColor),
              ),
              const SizedBox(width: 12),
              Text(
                'Experts',
                style: GoogleFonts.inter(
                  color: AppTheme.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.search, color: AppTheme.textPrimary),
                onPressed: () {},
              ),
              Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textPrimary),
                    onPressed: () {},
                  ),
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                    ),
                  )
                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9A8B), Color(0xFFFF6A88), Color(0xFFFF99AC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: const Color(0xFFFF6A88).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.stars_rounded, size: 120, color: Colors.white.withValues(alpha: 0.2)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('First Chat is FREE!', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Connect with top experts instantly.', style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    ).then((_) => ref.read(walletControllerProvider.notifier).fetchBalance());
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Recharge Now', style: GoogleFonts.inter(color: const Color(0xFFFF6A88), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            if (!isSelected) BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))
          ],
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildExpertCard(BuildContext context, ExpertModel expert) {
    final String status = expert.liveStatus.toLowerCase();
    final bool isOnline = status == 'online' || status == 'available';
    final bool isBusy = status == 'busy' || status == 'in_session' || status == 'in-session';
    final String experience = expert.experienceYears > 0 ? '${expert.experienceYears} Years' : '5+ Years';
    final String languages = expert.languages.isNotEmpty ? expert.languages.join(', ') : 'English, Hindi';
    final int reviews = expert.totalReviews > 0 ? expert.totalReviews : (expert.id.hashCode.abs() % 400) + 50;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 5)),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Photo & Status
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isOnline ? Colors.green : (isBusy ? Colors.orange : Colors.grey.shade300),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.grey.shade100,
                      backgroundImage: expert.profilePhoto != null && expert.profilePhoto!.isNotEmpty 
                          ? NetworkImage(expert.profilePhoto!) 
                          : NetworkImage('https://ui-avatars.com/api/?name=${Uri.encodeComponent(expert.fullName)}&background=random&color=fff&size=150'),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOnline ? Colors.green : (isBusy ? Colors.orange : Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Colors.white, size: 6),
                          const SizedBox(width: 4),
                          Text(
                            isOnline ? 'Online' : (isBusy ? 'Busy' : 'Offline'),
                            style: GoogleFonts.inter(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(width: 16),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            expert.fullName,
                            style: GoogleFonts.inter(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.verified_rounded, color: Colors.blue, size: 18),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expert.role.toUpperCase(),
                      style: GoogleFonts.inter(color: AppTheme.primaryColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.language_rounded, size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(languages, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.work_history_rounded, size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text('Exp: $experience', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFEEEEEE)),
          ),
          // Action Buttons & Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(expert.rating.toStringAsFixed(1), style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                      Text(' ($reviews)', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('₹${(expert.chatRatePerMin * 1.5).toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 6),
                      Text('₹${expert.chatRatePerMin}/min', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.errorColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  _buildActionButton(Icons.chat_bubble_rounded, 'Chat', Colors.green.shade600, () => _startSession(context, expert, 'chat')),
                  const SizedBox(width: 10),
                  _buildActionButton(Icons.call_rounded, 'Call', AppTheme.primaryColor, () => _startSession(context, expert, 'video')),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.inter(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Future<void> _startSession(BuildContext context, ExpertModel expert, String type) async {
    final String status = expert.liveStatus.toLowerCase();
    final bool isOnline = status == 'online' || status == 'available';
    final bool isBusy = status == 'busy' || status == 'in_session' || status == 'in-session';

    if (!isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBusy
                ? '${expert.fullName} is currently busy in a live consultation.'
                : '${expert.fullName} is currently offline. Please choose an online expert.',
          ),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final ConsultationMode mode = type == 'chat'
        ? ConsultationMode.chat
        : (type == 'voice' ? ConsultationMode.voice : ConsultationMode.video);

    final double rate = mode == ConsultationMode.chat
        ? expert.chatRatePerMin.toDouble()
        : (mode == ConsultationMode.voice ? expert.callRatePerMin.toDouble() : expert.videoRatePerMin.toDouble());

    // Authoritative balance pre-check: only block if confirmed loaded
    final wallet = ref.read(walletControllerProvider);
    if (wallet.isLoaded && wallet.balance < rate) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFFFF6A88), size: 24),
              const SizedBox(width: 8),
              Text(
                "Low Wallet Balance",
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Your wallet balance is ₹${wallet.balance.toStringAsFixed(2)}. At least ₹${rate.toStringAsFixed(0)} is required for 1 minute with ${expert.fullName}.",
                style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text("Cancel", style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WalletScreen()),
                ).then((_) => ref.read(walletControllerProvider.notifier).fetchBalance());
              },
              child: Text("Add Money", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }

    final consultationNotifier = ref.read(consultationControllerProvider.notifier);

    // Show Waiting Dialog (handles transition to ActiveConsultationScreen or error via ref.listen)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ConsultationWaitingDialog(
        expertName: expert.fullName,
        expertPhoto: expert.profilePhoto,
        expertRole: expert.role,
        mode: mode,
        ratePerMinute: rate,
      ),
    );

    // Request consultation without pre-deducting funds
    await consultationNotifier.requestConsultation(
      expertId: expert.id,
      expertRole: expert.role.toLowerCase(),
      mode: mode,
      expertName: expert.fullName,
      expertPhoto: expert.profilePhoto,
      ratePerMinute: rate,
    );
  }

  Widget _buildLoadingList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 5,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return const ShimmerLoading(width: double.infinity, height: 160);
      },
    );
  }
}

