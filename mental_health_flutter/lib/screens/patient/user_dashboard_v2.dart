import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../auth/login_screen.dart';
import '../patient/progress_chart_screen.dart';
import '../patient/assessments_screen.dart';
import '../patient/wellness_tracking_screen.dart';
import '../patient/chat_with_psychiatrist_screen.dart';
import '../patient/appointments_screen.dart';
import '../patient/find_professional_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

// ─── Dummy Data Models ───────────────────────────────────────────────────────

class _Helper {
  final String name;
  final String role;
  final String specialty;
  final double rating;
  final int sessions;
  final bool isOnline;
  final Color avatarColor;
  final IconData avatarIcon;
  final String? profileImage;
  _Helper({
    required this.name,
    required this.role,
    required this.specialty,
    required this.rating,
    required this.sessions,
    required this.isOnline,
    required this.avatarColor,
    required this.avatarIcon,
    this.profileImage,
  });
}

class _Session {
  final String helperName;
  final String role;
  final String date;
  final String time;
  final String type; // 'video' | 'audio' | 'chat'
  final String status; // 'upcoming' | 'completed'
  _Session({
    required this.helperName,
    required this.role,
    required this.date,
    required this.time,
    required this.type,
    required this.status,
  });
}

// ─── Main Widget ─────────────────────────────────────────────────────────────

class UserDashboardV2 extends StatefulWidget {
  const UserDashboardV2({super.key});

  @override
  State<UserDashboardV2> createState() => _UserDashboardV2State();
}

class _UserDashboardV2State extends State<UserDashboardV2> {
  int _selectedMood = -1;
  String _selectedHelperTab = 'Psychiatrist';
  bool _isLoading = true;
  String _walletBalance = '0';
  String _patientName = '';

  List<_Helper> _psychiatrists = [];
  List<_Helper> _counsellors = [];
  List<_Helper> _buddies = [];
  List<_Session> _upcomingSessions = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final token = auth.token ?? '';
      final headers = {'Authorization': 'Bearer $token'};
      _patientName = auth.currentUser?.fullName?.split(' ').first ?? 'User';

      // Load Wallet
      try {
        final walletRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getWalletEndpoint}'), headers: headers);
        if (walletRes.statusCode == 200) {
          final data = json.decode(walletRes.body);
          _walletBalance = (data['balance'] ?? 0).toString();
        }
      } catch (e) {
        print('Error loading wallet: $e');
      }

      // Load Upcoming Appointments
      try {
        final apptsRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getAppointmentsEndpoint}'), headers: headers);
        if (apptsRes.statusCode == 200) {
          final data = json.decode(apptsRes.body);
          final items = data['data'] ?? data['appointments'] ?? [];
          _upcomingSessions = (items as List).take(3).map((json) => _Session(
                helperName: json['professionalName'] ?? 'Professional',
                role: json['professionalRole'] ?? 'Specialist',
                date: json['date'] ?? 'Upcoming',
                time: json['time'] ?? '',
                type: 'video',
                status: 'upcoming',
              )).toList();
        }
      } catch (e) {
        print('Error loading appointments: $e');
      }

      // Load Psychiatrists
      try {
        final psychRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getPsychiatristsEndpoint}'), headers: headers);
        if (psychRes.statusCode == 200) {
          final data = json.decode(psychRes.body);
          final items = data['data'] ?? [];
          _psychiatrists = (items as List).take(4).map((json) => _Helper(
                name: 'Dr. ${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
                role: 'Psychiatrist',
                specialty: _parseSpecialization(json['specialization']),
                rating: 4.8,
                sessions: 120,
                isOnline: json['isAvailable'] ?? true,
                avatarColor: const Color(0xFFFF6B35),
                avatarIcon: Icons.psychology,
                profileImage: json['profileImage'],
              )).toList();
        }
      } catch (e) {
        print('Error loading psychiatrists: $e');
      }

      // Load Counselors
      try {
        final counsRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getCounselorsEndpoint}'), headers: headers);
        if (counsRes.statusCode == 200) {
          final data = json.decode(counsRes.body);
          final items = data['data'] ?? [];
          _counsellors = (items as List).take(4).map((json) => _Helper(
                name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
                role: 'Counsellor',
                specialty: _parseSpecialization(json['specialization']),
                rating: 4.7,
                sessions: 85,
                isOnline: json['isAvailable'] ?? true,
                avatarColor: const Color(0xFFE91E8C),
                avatarIcon: Icons.self_improvement,
                profileImage: json['profileImage'],
              )).toList();
        }
      } catch (e) {
        print('Error loading counselors: $e');
      }

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Dashboard data load error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _parseSpecialization(dynamic spec) {
    if (spec == null) return 'General';
    if (spec is List) return spec.join(', ');
    return spec.toString();
  }

  // ── Mood & concern state ─────────────────────────────────────────────────
  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😊', 'label': 'Happy'},
    {'emoji': '😌', 'label': 'Calm'},
    {'emoji': '😔', 'label': 'Sad'},
    {'emoji': '😰', 'label': 'Anxious'},
    {'emoji': '😤', 'label': 'Angry'},
  ];

  final List<String> _concerns = [
    'Anxiety', 'Depression', 'Stress', 'Relationship Issues',
    'Low Confidence', 'Grief', 'Sleep Issues', 'Trauma',
  ];
  final Set<String> _selectedConcerns = {};

  List<_Helper> get _activeHelpers {
    switch (_selectedHelperTab) {
      case 'Counsellor': return _counsellors;
      case 'Buddy': return _buddies;
      default: return _psychiatrists;
    }
  }

  // ── Theme constants ──────────────────────────────────────────────────────
  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);
  static const _cardWhite = Colors.white;

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                _buildQuickActions(),
                const SizedBox(height: 20),
                _buildSectionHeader('Find Your Helper', onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindProfessionalScreen()))),
                _buildHelperTabs(),
                _buildHelperCards(),
                const SizedBox(height: 20),
                _buildSectionHeader('Upcoming Sessions', onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentsScreen()))),
                _buildUpcomingSessions(),
                const SizedBox(height: 20),
                _buildMoodCheckCard(),
                const SizedBox(height: 20),
                _buildWellnessBanner(),
                const SizedBox(height: 8),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Sliver App Bar ──────────────────────────────────────────────────────

  SliverAppBar _buildSliverAppBar(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    return SliverAppBar(
      automaticallyImplyLeading: false,
      pinned: true,
      floating: false,
      // Collapsed height = standard toolbar (56)
      toolbarHeight: 56,
      // Expanded height = status bar + toolbar + greeting block + stat pills
      expandedHeight: statusBarHeight + 56 + 70,
      backgroundColor: _primary,
      elevation: 0,
      // ── Collapsed state: just title + icons ──────────────────────────────
      title: Text(
        'My Health App',
        style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
      ),
      centerTitle: false,
      actions: [
        _appBarIconBtn(Icons.notifications_outlined),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: Text('Log Out?', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                    content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: const Color(0xFF5A6B7A), height: 1.5)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF5A6B7A))),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B35),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ],
                  ),
                );
              }
            },
            offset: const Offset(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(children: [
                  const Icon(Icons.person_outline_rounded, size: 18, color: Color(0xFF1A2340)),
                  const SizedBox(width: 10),
                  Text('My Profile', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1A2340))),
                ]),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(children: [
                  const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFFF6B35)),
                  const SizedBox(width: 10),
                  Text('Log Out', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
                ]),
              ),
            ],
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
      // ── Expanded state: greeting + stat pills fade in below toolbar ──────
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Reserve space for the pinned toolbar row (56 px)
                const SizedBox(height: 56),
                // Greeting + stat pills
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning 👋',
                        style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _patientName,
                        style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statPill(Icons.account_balance_wallet_outlined, '₹$_walletBalance', 'Wallet'),
                          const SizedBox(width: 8),
                          _statPill(Icons.local_fire_department, '7 Days', 'Streak'),
                          const SizedBox(width: 8),
                          _statPill(Icons.bar_chart, '3 Done', 'Tests'),
                        ],
                      ),
                      
                    ],
                  ),
                  
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBarIconBtn(IconData icon) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: () {},
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: Color(0xFFFFD700), shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }

  Widget _statPill(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.bold, height: 1.1)),
              Text(label, style: GoogleFonts.inter(fontSize: 9, color: Colors.white70, fontWeight: FontWeight.w500, height: 1.1)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Quick Actions ───────────────────────────────────────────────────────

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.trending_up_rounded, 'label': 'My\nProgress', 'color': _primary, 'bg': const Color(0xFFFFEDE6)},
      {'icon': Icons.assignment_outlined, 'label': 'Assessment', 'color': _green, 'bg': const Color(0xFFE8F8F0)},
      {'icon': Icons.calendar_month_outlined, 'label': 'Book\nSession', 'color': const Color(0xFF2980B9), 'bg': const Color(0xFFE3F0FB)},
      {'icon': Icons.self_improvement, 'label': 'Wellness\nTrack', 'color': const Color(0xFF9B59B6), 'bg': const Color(0xFFF3EAF8)},
    ];

    final screens = [
      () => const ProgressChartScreen(),
      () => const AssessmentsScreen(),
      () => const FindProfessionalScreen(),
      () => const WellnessTrackingScreen(),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(actions.length, (i) {
            final a = actions[i];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screens[i]())),
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: a['bg'] as Color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(a['icon'] as IconData, color: a['color'] as Color, size: 26),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    a['label'] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w600, color: _textDark, height: 1.3),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // ─── Section Header ──────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text('See All', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _primary)),
            ),
        ],
      ),
    );
  }

  // ─── Helper Tabs ─────────────────────────────────────────────────────────

  Widget _buildHelperTabs() {
    final tabs = ['Psychiatrist', 'Counsellor', 'Buddy'];
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final selected = _selectedHelperTab == tab;
            final colors = {
              'Psychiatrist': _primary,
              'Counsellor': _green,
              'Buddy': const Color(0xFF9B59B6),
            };
            final color = colors[tab]!;
            return GestureDetector(
              onTap: () => setState(() => _selectedHelperTab = tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? color : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected ? color : const Color(0xFFDDE2ED)),
                  boxShadow: selected
                      ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3))]
                      : [],
                ),
                child: Text(
                  tab,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _textMid,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ─── Helper Cards ────────────────────────────────────────────────────────

  Widget _buildHelperCards() {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16, right: 8),
        itemCount: _activeHelpers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _buildHelperCard(_activeHelpers[i]),
      ),
    );
  }

  Widget _buildHelperCard(_Helper h) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatWithPsychiatristScreen(
        psychiatristName: h.name,
        specialty: h.role,
        psychiatristImage: h.profileImage ?? '',
      ))),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: h.avatarColor.withValues(alpha: 0.15),
                  backgroundImage: h.profileImage != null && h.profileImage!.isNotEmpty ? NetworkImage(h.profileImage!) : null,
                  child: h.profileImage == null || h.profileImage!.isEmpty ? Icon(h.avatarIcon, color: h.avatarColor, size: 26) : null,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: h.isOnline ? const Color(0xFFE8F8F0) : const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: h.isOnline ? _green : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        h.isOnline ? 'Online' : 'Offline',
                        style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: h.isOnline ? _green : Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(h.name, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: _textDark), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(h.specialty, style: GoogleFonts.inter(fontSize: 10.5, color: _textMid), maxLines: 1, overflow: TextOverflow.ellipsis),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFC107)),
                const SizedBox(width: 2),
                Text('${h.rating}', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)),
                const SizedBox(width: 6),
                Text('· ${h.sessions} sessions', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindProfessionalScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: h.avatarColor,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: Text('Book Now', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Upcoming Sessions ───────────────────────────────────────────────────

  Widget _buildUpcomingSessions() {
    if (_upcomingSessions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 100,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: _cardWhite, borderRadius: BorderRadius.circular(16)),
          child: Text('No upcoming sessions', style: GoogleFonts.inter(color: _textMid)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _upcomingSessions.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildSessionTile(s),
        )).toList(),
      ),
    );
  }

  Widget _buildSessionTile(_Session s) {
    final typeData = {
      'video': {'icon': Icons.videocam_rounded, 'label': 'Video Call', 'color': const Color(0xFF2980B9)},
      'audio': {'icon': Icons.call_rounded, 'label': 'Audio Call', 'color': _green},
      'chat':  {'icon': Icons.chat_bubble_rounded, 'label': 'Chat', 'color': const Color(0xFF9B59B6)},
    };
    final td = typeData[s.type]!;
    final roleColors = {'Psychiatrist': _primary, 'Counsellor': _green, 'Buddy': const Color(0xFF9B59B6)};
    final roleColor = roleColors[s.role] ?? _primary;

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentsScreen())),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: roleColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.person_rounded, color: roleColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.helperName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: roleColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s.role, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w600, color: roleColor)),
                      ),
                      const SizedBox(width: 6),
                      Icon(td['icon'] as IconData, size: 12, color: td['color'] as Color),
                      const SizedBox(width: 3),
                      Text(td['label'] as String, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(s.date, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _primary)),
                const SizedBox(height: 2),
                Text(s.time, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEDE6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Join', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: _primary)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Mood Check Card ─────────────────────────────────────────────────────

  Widget _buildMoodCheckCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite_rounded, color: _primary, size: 20),
                const SizedBox(width: 8),
                Text('Daily Wellness Check', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
              ],
            ),
            const SizedBox(height: 4),
            Text('How are you feeling today?', style: GoogleFonts.inter(fontSize: 12.5, color: _textMid)),
            const SizedBox(height: 16),
            // Mood Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_moods.length, (i) {
                final selected = _selectedMood == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selected ? _primary.withValues(alpha: 0.12) : const Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? _primary : Colors.transparent, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(_moods[i]['emoji']!, style: const TextStyle(fontSize: 26)),
                        const SizedBox(height: 4),
                        Text(_moods[i]['label']!, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w500, color: selected ? _primary : _textMid)),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            Text("What's on your mind?", style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _concerns.map((c) {
                final sel = _selectedConcerns.contains(c);
                return GestureDetector(
                  onTap: () => setState(() => sel ? _selectedConcerns.remove(c) : _selectedConcerns.add(c)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: sel ? _primary : const Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? _primary : const Color(0xFFDDE2ED)),
                    ),
                    child: Text(c, style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w500, color: sel ? Colors.white : _textMid)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WellnessTrackingScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text('Save & Continue', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Wellness Banner ─────────────────────────────────────────────────────

  Widget _buildWellnessBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Feeling Overwhelmed?', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Our experts are here for you — talk to a psychiatrist, counsellor, or a peer buddy today.',
                      style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.85), height: 1.5)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindProfessionalScreen())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: Text('Get Help Now', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _green)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.health_and_safety_rounded, size: 64, color: Colors.white24),
          ],
        ),
      ),
    );
  }

}
