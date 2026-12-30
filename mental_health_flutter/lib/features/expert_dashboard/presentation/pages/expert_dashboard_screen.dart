import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_motion.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/expert_dashboard_controller.dart';
import 'package:mental_health_flutter/features/chat/presentation/pages/chat_detail_screen.dart';

class ExpertDashboardScreen extends ConsumerWidget {
  final Function(int)? onTabSwitch;

  const ExpertDashboardScreen({super.key, this.onTabSwitch});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning,';
    } else if (hour < 17) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final dashState = ref.watch(expertDashboardControllerProvider);
    final dashController = ref.read(expertDashboardControllerProvider.notifier);

    final user = authState.user;
    final fullName = (user?.fullName != null && user!.fullName!.isNotEmpty)
        ? user.fullName!
        : 'Expert';
    final firstName = fullName.split(' ').first;
    final userRole = (user?.role ?? 'counselor').toUpperCase();

    final isOnline = dashState.status == 'online';

    return Scaffold(
      backgroundColor: NivaraColors.background,
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_soft_waves.jpg',
        textureOpacity: 0.07,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, firstName, userRole, user?.profilePicture, dashState.status),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await dashController.fetchDashboardStats();
                  },
                  color: const Color(0xFF00D09E),
                  child: ListView(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      // AstroTalk-Style Incoming Paid Chat Request Banner
                      if (dashState.incomingRequest != null) ...[
                        _buildIncomingRequestBanner(context, ref, dashState.incomingRequest!, dashController),
                        const SizedBox(height: 20),
                      ],

                      // Astrotalk Style Online/Offline Toggle Banner
                      _buildOnlineStatusBanner(context, ref, dashState, dashController),
                      const SizedBox(height: 20),

                      // Quick Rate Summary Bar
                      _buildRatesBar(context, ref, dashState, dashController),
                      const SizedBox(height: 24),

                      // Performance Statistics Grid
                      _buildStatGrid(dashState).animate().fadeIn(duration: 450.ms).slideY(begin: 0.06, end: 0),
                      const SizedBox(height: 22),

                      // Clinical Care 3D Photo Banner
                      NivaraPhotoCard(
                        imageAsset: 'assets/images/wellness/provider_care.jpg',
                        badge: 'Verified Specialist',
                        title: 'Care & Consultations',
                        subtitle: 'Review your schedule, client roster & go live seamlessly.',
                        height: 148,
                        onTap: () {
                          if (onTabSwitch != null) onTabSwitch!(2);
                        },
                      ).animate().fadeIn(delay: 120.ms).scaleXY(begin: 0.97, end: 1.0),
                      const SizedBox(height: 24),

                      // Quick Actions Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quick Actions',
                            style: GoogleFonts.outfit(
                              color: const Color(0xFF1E293B),
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            'Live Care Portal',
                            style: GoogleFonts.outfit(
                              color: const Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 1. Go Live Now Action
                      _buildGlassActionCard(
                        title: 'Go Live Now',
                        subtitle: isOnline
                            ? 'Start instant video/voice session'
                            : 'Turn ON status first to go live',
                        icon: Icons.videocam_rounded,
                        color: const Color(0xFFFF4B4B),
                        badgeText: isOnline ? 'LIVE READY' : 'OFFLINE',
                        badgeColor: isOnline ? const Color(0xFF00D09E) : const Color(0xFF94A3B8),
                        onTap: () => _handleGoLive(context, ref, isOnline),
                      ),
                      const SizedBox(height: 14),

                      // 2. Session History
                      _buildGlassActionCard(
                        title: 'Session History & Schedule',
                        subtitle: 'Review appointment records & timeline',
                        icon: Icons.history_rounded,
                        color: const Color(0xFF4B7BFF),
                        onTap: () {
                          if (onTabSwitch != null) {
                            onTabSwitch!(2); // Navigate to Schedule/Sessions tab
                          } else {
                            _showToast(context, 'Navigating to Session History');
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // 3. Earnings & Wallet
                      _buildGlassActionCard(
                        title: 'Earnings & Wallet',
                        subtitle: 'Track revenues, withdrawals & payouts',
                        icon: Icons.account_balance_wallet_rounded,
                        color: const Color(0xFF00D09E),
                        badgeText: '₹${dashState.walletBalance.toStringAsFixed(0)}',
                        badgeColor: const Color(0xFF00D09E),
                        onTap: () {
                          if (onTabSwitch != null) {
                            onTabSwitch!(3); // Navigate to Earnings tab
                          } else {
                            _showToast(context, 'Navigating to Wallet');
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // 4. My Clients / Patients
                      _buildGlassActionCard(
                        title: 'My Clients & Consultations',
                        subtitle: 'Manage client roster and clinical notes',
                        icon: Icons.group_rounded,
                        color: const Color(0xFF9D4BFF),
                        onTap: () {
                          if (onTabSwitch != null) {
                            onTabSwitch!(1); // Navigate to Patients/Clients tab
                          } else {
                            _showToast(context, 'Navigating to Client Roster');
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // 5. Rate & Availability Settings
                      _buildGlassActionCard(
                        title: 'Rate & Availability Settings',
                        subtitle: 'Manage per-minute rates & working hours',
                        icon: Icons.tune_rounded,
                        color: const Color(0xFFFF9F43),
                        onTap: () => _showRateManagerSheet(context, ref, dashState, dashController),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HEADER WIDGET ---
  Widget _buildHeader(
    BuildContext context,
    String firstName,
    String userRole,
    String? profilePicture,
    String status,
  ) {
    final isOnline = status == 'online';
    final statusColor = isOnline ? const Color(0xFF00D09E) : const Color(0xFF94A3B8);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _getGreeting(),
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF64748B),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        userRole,
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4F46E5),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$firstName ✨',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF0F172A),
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // User Avatar with Animated Status Indicator Ring
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: statusColor,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withValues(alpha: 0.25),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE2E8F0),
                  backgroundImage: profilePicture != null && profilePicture.isNotEmpty
                      ? NetworkImage(profilePicture)
                      : null,
                  child: profilePicture == null || profilePicture.isEmpty
                      ? Text(
                          firstName.isNotEmpty ? firstName[0].toUpperCase() : 'E',
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF475569),
                          ),
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- ASTROTALK PROMINENT INCOMING REQUEST BANNER ---
  Widget _buildIncomingRequestBanner(
    BuildContext context,
    WidgetRef ref,
    IncomingSessionRequest req,
    ExpertDashboardController dashController,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF5E36), Color(0xFFFF2A6D)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF2A6D).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'NEW CHAT REQUEST',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '₹${req.ratePerMinute.toStringAsFixed(0)}/min',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                child: Text(
                  req.userDisplayName.isNotEmpty ? req.userDisplayName[0].toUpperCase() : 'U',
                  style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req.userDisplayName,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Wants to start an instant paid live chat',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    dashController.declineRequest(req.sessionId);
                    dashController.clearIncomingRequest();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.25),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    'Decline',
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () async {
                    final liveSessionId = await dashController.acceptRequest(req.sessionId);
                    // Clear incoming request now that we've read liveSessionId
                    dashController.clearIncomingRequest();
                    if (!context.mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatDetailScreen(
                          roomId: liveSessionId,
                          otherUserId: req.userId,
                          otherUserName: req.userDisplayName,
                          isOnline: true,
                          embeddedInSession: true,
                          sessionId: liveSessionId,
                          ratePerMinute: req.ratePerMinute,
                          sessionType: req.sessionType,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 4,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_rounded, color: Color(0xFFFF2A6D), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Accept & Chat',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFFFF2A6D)),
                      ),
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

  // --- ASTROTALK PROMINENT ONLINE / OFFLINE TOGGLE BANNER ---
  Widget _buildOnlineStatusBanner(
    BuildContext context,
    WidgetRef ref,
    ExpertDashboardState dashState,
    ExpertDashboardController dashController,
  ) {
    final isOnline = dashState.status == 'online';
    final isBusy = dashState.status == 'busy';
    final isUpdating = dashState.isUpdatingStatus;

    final bannerBgColor = isOnline
        ? const Color(0xFF00D09E)
        : (isBusy ? const Color(0xFFFF9F43) : const Color(0xFF334155));

    final badgeTitle = isOnline
        ? 'ONLINE & AVAILABLE'
        : (isBusy ? 'IN LIVE SESSION' : 'OFFLINE');

    final badgeSubtitle = isOnline
        ? 'Clients can call or chat with you instantly'
        : (isBusy ? 'Busy in a consultation session' : 'Turn ON to accept incoming client requests');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOnline
              ? [const Color(0xFF00D09E), const Color(0xFF028A6B)]
              : (isBusy
                  ? [const Color(0xFFFF9F43), const Color(0xFFE67E22)]
                  : [const Color(0xFF334155), const Color(0xFF1E293B)]),
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: bannerBgColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    // Pulse Dot
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isOnline
                            ? const Color(0xFF55FFC9)
                            : (isBusy ? const Color(0xFFFFD200) : const Color(0xFF94A3B8)),
                        shape: BoxShape.circle,
                        boxShadow: isOnline
                            ? [
                                const BoxShadow(
                                  color: Color(0xFF55FFC9),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        badgeTitle,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Interactive Astrotalk Online/Offline Switch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10, right: 6),
                      child: Text(
                        isOnline ? 'ON' : 'OFF',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    isUpdating
                        ? const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                          )
                        : Switch.adaptive(
                            value: isOnline,
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF00B386),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Colors.white.withValues(alpha: 0.3),
                            onChanged: (val) async {
                              final newStatus = val ? 'online' : 'offline';
                              final success = await dashController.toggleOnlineStatus(newStatus);
                              if (success && context.mounted) {
                                _showToast(
                                  context,
                                  val ? 'You are now ONLINE for clients!' : 'You are now OFFLINE',
                                );
                              }
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              badgeSubtitle,
              style: GoogleFonts.outfit(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // Status Mode Quick Toggle Selector Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusChip('Online', 'online', dashState.status, dashController),
              _buildStatusChip('In Call', 'busy', dashState.status, dashController),
              _buildStatusChip('Break', 'break', dashState.status, dashController),
              _buildStatusChip('Offline', 'offline', dashState.status, dashController),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(
    String label,
    String statusKey,
    String currentStatus,
    ExpertDashboardController controller,
  ) {
    final selected = currentStatus == statusKey;
    return GestureDetector(
      onTap: () => controller.toggleOnlineStatus(statusKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.w600,
            color: selected ? const Color(0xFF0F172A) : Colors.white,
          ),
        ),
      ),
    );
  }

  // --- RATES & PRICING BAR ---
  Widget _buildRatesBar(
    BuildContext context,
    WidgetRef ref,
    ExpertDashboardState dashState,
    ExpertDashboardController dashController,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF94A3B8).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFFF9F43), size: 20),
              const SizedBox(width: 8),
              Text(
                'Rates: ',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                '₹${dashState.callRatePerMin.toStringAsFixed(0)}/min Call  •  ₹${dashState.chatRatePerMin.toStringAsFixed(0)}/min Chat',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _showRateManagerSheet(context, ref, dashState, dashController),
            child: Text(
              'Edit',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: const Color(0xFF4F46E5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- STATS GRID ---
  Widget _buildStatGrid(ExpertDashboardState dashState) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGradientStatCard(
                'Today\'s Earnings',
                '₹${dashState.todayEarnings.toStringAsFixed(0)}',
                Icons.currency_rupee_rounded,
                const Color(0xFF00D09E),
                const Color(0xFF039B78),
                subtitle: 'Payout Ready',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildGradientStatCard(
                'Client Rating',
                '${dashState.rating.toStringAsFixed(1)} ★',
                Icons.star_rounded,
                const Color(0xFFFFB800),
                const Color(0xFFE67E22),
                subtitle: '142 Reviews',
              ),
            ),
          ],
        ),
        const SizedBox(width: 14, height: 14),
        Row(
          children: [
            Expanded(
              child: _buildGradientStatCard(
                'Today\'s Sessions',
                '${dashState.totalSessionsToday} Done',
                Icons.check_circle_rounded,
                const Color(0xFF4B7BFF),
                const Color(0xFF2557D6),
                subtitle: '120 Mins Live',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildGradientStatCard(
                'Wallet Balance',
                '₹${dashState.walletBalance.toStringAsFixed(0)}',
                Icons.account_balance_wallet_rounded,
                const Color(0xFF9D4BFF),
                const Color(0xFF6B21A8),
                subtitle: 'Available',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGradientStatCard(
    String label,
    String value,
    IconData icon,
    Color colorStart,
    Color colorEnd, {
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorStart, colorEnd],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colorEnd.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              Text(
                subtitle,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  // --- ACTION CARD WIDGET ---
  Widget _buildGlassActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? badgeText,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF94A3B8).withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.06)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: const Color(0xFF1E2B33),
                          ),
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (badgeColor ?? color).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badgeText,
                            style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badgeColor ?? color,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF94A3B8), size: 14),
            ),
          ],
        ),
      ),
    );
  }

  // --- GO LIVE MODAL ---
  void _handleGoLive(BuildContext context, WidgetRef ref, bool isOnline) {
    if (!isOnline) {
      _showToast(context, 'Please turn ON your Online status at the top first!');
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEAEA),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.videocam_rounded, color: Color(0xFFFF4B4B), size: 28),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Astrotalk Live Room',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Ready to broadcast & receive consultation calls',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Select Live Consultation Type:',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 12),
            _buildLiveTypeOption(
              icon: Icons.video_call_rounded,
              title: 'Video Consultation',
              desc: 'High-definition 1-on-1 video call session',
              rate: '₹25/min',
              onTap: () {
                Navigator.pop(ctx);
                _showToast(context, 'Video Live Room active! Waiting for incoming calls...');
              },
            ),
            const SizedBox(height: 10),
            _buildLiveTypeOption(
              icon: Icons.phone_in_talk_rounded,
              title: 'Audio Call Consultation',
              desc: 'Voice call session with instant billing',
              rate: '₹20/min',
              onTap: () {
                Navigator.pop(ctx);
                _showToast(context, 'Audio Live Room active! Ready for callers.');
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTypeOption({
    required IconData icon,
    required String title,
    required String desc,
    required String rate,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF4F46E5), size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(desc, style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF00D09E).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(rate, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF00D09E))),
            ),
          ],
        ),
      ),
    );
  }

  // --- EDIT RATES SHEET ---
  void _showRateManagerSheet(
    BuildContext context,
    WidgetRef ref,
    ExpertDashboardState dashState,
    ExpertDashboardController dashController,
  ) {
    double callRate = dashState.callRatePerMin;
    double chatRate = dashState.chatRatePerMin;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Set Consultation Rates',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Adjust your per-minute consultation charges for clients',
                  style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Text(
                  'Call Rate: ₹${callRate.toStringAsFixed(0)} / min',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Slider(
                  value: callRate,
                  min: 5,
                  max: 100,
                  divisions: 19,
                  activeColor: const Color(0xFF00D09E),
                  onChanged: (val) => setState(() => callRate = val),
                ),
                const SizedBox(height: 12),
                Text(
                  'Chat Rate: ₹${chatRate.toStringAsFixed(0)} / min',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Slider(
                  value: chatRate,
                  min: 5,
                  max: 100,
                  divisions: 19,
                  activeColor: const Color(0xFF4F46E5),
                  onChanged: (val) => setState(() => chatRate = val),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D09E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      dashController.updateRates(callRate, chatRate);
                      Navigator.pop(ctx);
                      _showToast(context, 'Consultation rates updated successfully!');
                    },
                    child: Text(
                      'Save & Update Rates',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
